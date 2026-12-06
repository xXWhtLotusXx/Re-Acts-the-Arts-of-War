extends GutTest

## Requirements for starting a match (step 1.2). Each test builds plain Artists
## inside the test with EngineTestComposition; no card data is loaded.

const SEED: int = 81723

var _composition: EngineTestComposition = EngineTestComposition.new()
var _examples: StateExamples = StateExamples.new()


## Records which player's setup ran by placing a "setup" tile in (player, 2).
class MarkMySetup extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: this effect has no cost to pay.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Place a setup tile in column (controlling player), row 2.
		context.place_zone_tile(Vector2i(context.controlling_player(), 2), &"setup")


# Requirement: with a coin flip, the first player comes from the very first
# random draw, before any setup (rulings Q4, R14).
func test_coin_flip_uses_the_first_random_draw() -> void:
	# Given match setups with COIN_FLIP and two seeds whose first draws differ
	#   (the first seeds from 1 up that give heads and tails)
	var rules: RulesEngine = _composition.build_rules_engine(_catalog(30, 30))
	var seed_for_flip: Dictionary[int, int] = {}
	var candidate_seed: int = 1
	while seed_for_flip.size() < 2:
		seed_for_flip.get_or_add(SeededRandomNumberGenerator.from_seed(candidate_seed).next_integer_below(2), candidate_seed)
		candidate_seed += 1
	for expected_flip: int in [0, 1]:
		# When the match starts
		var setup: MatchSetup = MatchSetup.new(&"first_artist", &"second_artist", seed_for_flip[expected_flip],
				RuleSettings.new(RuleSettings.FirstPlayerSelection.COIN_FLIP))
		var started: StepResult = rules.start_match(setup)

		# Then the first player equals that seed's first next_integer_below(2)
		assert_eq(started.state.first_player, expected_flip,
				"Seed %d's first draw should make player index %d go first." % [seed_for_flip[expected_flip], expected_flip])
		assert_eq(_kinds(started.events).slice(0, 2), ["MATCH_STARTED", "FIRST_PLAYER_CHOSEN"],
				"The first player should be chosen before anything else happens.")


# Requirement: match setup can override the coin flip.
func test_first_player_override_is_respected() -> void:
	# Given a match setup with PLAYER_TWO
	var rules: RulesEngine = _composition.build_rules_engine(_catalog(30, 30))

	# When the match starts
	var started: StepResult = rules.start_match(_setup(RuleSettings.FirstPlayerSelection.PLAYER_TWO))

	# Then Player 2 is the first player and the Turn Player
	assert_eq(started.state.first_player, 1, "Player 2 should go first.")
	assert_eq(started.state.turn_player, 1, "Player 2 should be the Turn Player.")
	# And no random draw was used for it: Player 1's deck was shuffled with the
	#   generator's very first draws, so their opening hand is the top 4 of that shuffle
	var expected_deck: Array = SeededRandomNumberGenerator.from_seed(SEED).shuffled(_unshuffled_deck(0, 30))
	var expected_opening: Array[StringName] = []
	for draw_number: int in range(4):
		expected_opening.append(expected_deck[expected_deck.size() - 1 - draw_number])
	assert_eq(started.state.players[0].hand.slice(0, 4), expected_opening,
			"Player 1's deck should be shuffled by the first random draws, with none spent choosing who goes first.")


# Requirement: Artist setup runs after the first player is known (ruling R14),
# the first player's first.
func test_artist_setup_runs_after_the_first_player_is_chosen() -> void:
	# Given two Artists whose setup behaviours mark that they ran
	var catalog: InlineCardCatalog = _catalog(30, 30)
	catalog.artist(&"first_artist").setup_behaviour = MarkMySetup.new()
	catalog.artist(&"second_artist").setup_behaviour = MarkMySetup.new()

	# When the match starts with PLAYER_TWO
	var started: StepResult = _composition.build_rules_engine(catalog).start_match(_setup(RuleSettings.FirstPlayerSelection.PLAYER_TWO))

	# Then the first player is chosen first, then Player 2's setup runs, then Player 1's
	var order: Array = []
	for event: GameEvent in started.events:
		if event.kind == GameEvent.Kind.FIRST_PLAYER_CHOSEN:
			order.append("first player chosen")
		elif event.kind == GameEvent.Kind.ZONE_TILE_PLACED:
			order.append("setup of player index %d" % event.public_details["zone"].x)
	assert_eq(order, ["first player chosen", "setup of player index 1", "setup of player index 0"],
			"Setups should run after the first player is chosen, the first player's first.")


# Requirement: each Artist starts on their star.
func test_artists_start_on_their_star_zones() -> void:
	# Given two plain Artists
	var rules: RulesEngine = _composition.build_rules_engine(_catalog(30, 30))

	# When the match starts
	var started: StepResult = rules.start_match(_setup(RuleSettings.FirstPlayerSelection.PLAYER_ONE))

	# Then Player 1's Artist is at (2, 0) and Player 2's at (2, 5), refreshed
	var artists: Array = []
	for unit_id: int in KeyOrder.sorted_keys(started.state.units):
		var artist_unit: Unit = started.state.units[unit_id]
		artists.append([artist_unit.owner_player, artist_unit.kind, artist_unit.zone, artist_unit.is_exhausted])
	assert_eq(artists, [[0, Unit.Kind.ARTIST, Vector2i(2, 0), false], [1, Unit.Kind.ARTIST, Vector2i(2, 5), false]],
			"Each Artist should start refreshed on their star.")


# Requirement: players with a deck shuffle it and draw 4; players without one draw nothing.
func test_opening_hands_are_four_cards_for_players_with_a_deck() -> void:
	# Given Player 1 with a 30-card deck and Player 2 with no deck
	var rules: RulesEngine = _composition.build_rules_engine(_catalog(30, 0))

	# When the match starts (Player 1 first)
	var started: StepResult = rules.start_match(_setup(RuleSettings.FirstPlayerSelection.PLAYER_ONE))

	# Then Player 1 draws 4 before the first turn starts, and Player 2 none
	var opening_draws: Array = []
	for event: GameEvent in started.events:
		if event.kind == GameEvent.Kind.TURN_STARTED:
			break
		if event.kind == GameEvent.Kind.CARD_DRAWN:
			opening_draws.append(event.public_details["player"])
	assert_eq(opening_draws, [0, 0, 0, 0], "Only Player 1 should draw an opening hand, of 4.")
	# And after turn 1's Draw phase Player 1 holds 5 with 25 left, Player 2 none
	assert_eq([started.state.players[0].hand.size(), started.state.players[0].deck.size()], [5, 25],
			"Player 1 should hold 4 plus 1 drawn, with 25 left.")
	assert_eq(started.state.players[1].hand.size(), 0, "Player 2 has no deck and should hold nothing.")
	assert_eq(started.state.outcome, GameState.Outcome.IN_PROGRESS, "Having no deck should not lose the game.")


# --- Helpers ---

## Two plain Artists; a deck size of 0 means that Artist has no deck. Every card
## in a deck is a different card, so a shuffle's order can be checked.
func _catalog(first_deck_size: int, second_deck_size: int) -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Create an empty inline catalog.
	# 2. For each of the two Artists, build its unshuffled deck of the given size.
	# 3. Add a plain Artist that has a deck only when the deck is not empty.
	# 4. Add each deck card as a card that does nothing.
	# 5. Return the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	var deck_sizes: Array[int] = [first_deck_size, second_deck_size]
	var artist_ids: Array[StringName] = [&"first_artist", &"second_artist"]
	for artist_index: int in range(2):
		var deck: Array[StringName] = _unshuffled_deck(artist_index, deck_sizes[artist_index])
		var artist: ArtistDefinition = _composition.plain_artist(artist_ids[artist_index], &"unused")
		artist.has_deck = not deck.is_empty()
		artist.deck_card_ids.assign(deck)
		catalog.add_artist(artist)
		for card_id: StringName in deck:
			catalog.add_card(_examples.card_with_effect(card_id, DoNothingEffect.new()))
	return catalog


func _setup(selection: RuleSettings.FirstPlayerSelection) -> MatchSetup:
	# Plain-English implementation:
	# 1. Return a match setup of the two Artists with the fixed seed and the given
	#    way of choosing the first player.
	return MatchSetup.new(&"first_artist", &"second_artist", SEED, RuleSettings.new(selection))


## The deck in listed order: "player_<index>_card_<number>", one copy each.
func _unshuffled_deck(artist_index: int, size: int) -> Array[StringName]:
	# Plain-English implementation:
	# 1. Build one card id per number below `size`, named after the Artist and number.
	# 2. Return them in that order.
	var deck: Array[StringName] = []
	for card_number: int in range(size):
		deck.append(StringName("player_%d_card_%02d" % [artist_index, card_number]))
	return deck


func _kinds(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Map each event to its kind name and return the names in order.
	return events.map(func(event: GameEvent) -> String: return GameEvent.Kind.keys()[event.kind])
