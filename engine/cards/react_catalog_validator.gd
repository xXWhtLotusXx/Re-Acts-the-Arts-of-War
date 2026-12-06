class_name ReactCatalogValidator
extends CatalogValidator

## The card-data rules (vetting rule V14: a Resource default never stands in for
## a printed value) plus the rules the engine relies on.

const DECK_SIZE: int = 30


func problems_in(catalog: CardCatalog, artist_ids: Array[StringName]) -> Array[String]:
	# Plain-English implementation (each failed rule adds one sentence naming the
	# Artist or card; nothing stops at the first problem):
	# 1. Artist: name is not empty; a setup behaviour is set; no passive trigger
	#    is empty. (Its id always equals the id it was asked for: catalogs key
	#    Artists by their own id, so that check could never fail and was left
	#    out.)
	# 2. Deck: an Artist with a deck lists each deck card once, every listed card
	#    is an ACTION card with copies above 0, and the copies add up to
	#    DECK_SIZE; an Artist without a deck lists none.
	# 3. Every card (deck and Ability): id and name are not empty; it has at
	#    least one effect; ABILITY cards have copies 0.
	# 4. Every effect box: printed text is not empty; INTENTION and REACTION
	#    boxes have a behaviour; PASSIVE boxes have none, because a printed
	#    passive is carried out by one of the Artist's passive triggers (one
	#    place for each behaviour).
	# 5. Ability cards: every id in ability_card_ids is an ABILITY card; the
	#    artist_ability_card_id (Normal side) is one of them; the Ascended side,
	#    when set, is an ABILITY card that is not also in ability_card_ids; a
	#    card's unit_definition_id is empty, the Artist's own id, or a summon in
	#    the Artist's summon pool.
	# 6. Each summon in the pool has exactly one Ability card naming it (each
	#    summon, for example each Sealbrush Spirit's rope colour, is its own
	#    definition with its own Ability card), and every pool count is above 0.
	# 7. Token pools: every count is above 0, and no token name appears in two
	#    different Artists' pools (the effect context finds a token's owner by
	#    its name; carried from step 1.4).
	# 8. Card ids are unique across all the Artists checked, and no Artist lists
	#    a card twice; each card is checked once.
	var problems: Array[String] = []
	var card_owners: Dictionary[StringName, StringName] = {}
	var token_owners: Dictionary[StringName, StringName] = {}
	for artist_id: StringName in artist_ids:
		var artist_definition: ArtistDefinition = catalog.artist(artist_id)
		# 1. The Artist.
		_check_artist(artist_definition, problems)
		# 2. The deck.
		_check_deck(catalog, artist_definition, problems)
		# 5. Ability cards.
		_check_ability_cards(catalog, artist_definition, problems)
		# 6. Summons.
		_check_summons(catalog, artist_definition, problems)
		# 7. Token pools.
		_check_tokens(artist_definition, token_owners, problems)
		# 8. Card ids, then 3 and 4: each card and its effect boxes, once.
		for card_id: StringName in _all_card_ids(artist_definition):
			if card_owners.has(card_id):
				if card_owners[card_id] == artist_id:
					problems.append("Artist %s lists card %s more than once." % [artist_id, card_id])
				else:
					problems.append("Card id %s is used by both %s and %s." % [card_id, card_owners[card_id], artist_id])
				continue
			card_owners[card_id] = artist_id
			_check_card(catalog.card(card_id), problems)
	return problems


func _check_artist(artist_definition: ArtistDefinition, problems: Array[String]) -> void:
	var asked_id: StringName = artist_definition.id
	if artist_definition.name.is_empty():
		problems.append("Artist %s has no name." % asked_id)
	if artist_definition.setup_behaviour == null:
		problems.append("Artist %s has no setup behaviour." % asked_id)
	for passive: TriggerCondition in artist_definition.passive_triggers:
		if passive == null:
			problems.append("Artist %s has an empty passive trigger." % asked_id)


func _check_deck(catalog: CardCatalog, artist_definition: ArtistDefinition, problems: Array[String]) -> void:
	var artist_id: StringName = artist_definition.id
	if not artist_definition.has_deck:
		if not artist_definition.deck_card_ids.is_empty():
			problems.append("Artist %s has no deck but lists deck cards." % artist_id)
		return
	var total: int = 0
	var seen: Dictionary[StringName, bool] = {}
	for card_id: StringName in artist_definition.deck_card_ids:
		if seen.has(card_id):
			problems.append("Artist %s lists deck card %s twice." % [artist_id, card_id])
		seen[card_id] = true
		var deck_card: CardDefinition = catalog.card(card_id)
		if deck_card.kind != CardDefinition.Kind.ACTION:
			problems.append("Deck card %s of %s is not an Action card." % [card_id, artist_id])
		if deck_card.copies <= 0:
			problems.append("Deck card %s of %s has no copies set." % [card_id, artist_id])
		total += deck_card.copies
	if total != DECK_SIZE:
		problems.append("The deck of %s has %d cards, not %d." % [artist_id, total, DECK_SIZE])


func _check_card(card_definition: CardDefinition, problems: Array[String]) -> void:
	var card_id: StringName = card_definition.id
	if card_id == &"" or card_definition.name.is_empty():
		problems.append("Card %s has no id or no name." % card_id)
	if card_definition.effects.is_empty():
		problems.append("Card %s has no effects." % card_id)
	if card_definition.kind == CardDefinition.Kind.ABILITY and card_definition.copies != 0:
		problems.append("Ability card %s has copies set; Ability cards have none." % card_id)
	for effect_index: int in range(card_definition.effects.size()):
		var box: EffectDefinition = card_definition.effects[effect_index]
		var where: String = "Card %s effect %d" % [card_id, effect_index]
		if box == null:
			problems.append("%s is empty." % where)
			continue
		if box.printed_text.strip_edges().is_empty():
			problems.append("%s has no printed text." % where)
		# A printed passive is carried out by one of the Artist's passive
		# triggers, so each behaviour lives in exactly one place.
		if box.type == EffectDefinition.Type.PASSIVE:
			if box.behaviour != null:
				problems.append("%s is a printed passive with a behaviour; its behaviour belongs to the Artist's passive triggers." % where)
		elif box.behaviour == null:
			problems.append("%s has no behaviour." % where)


func _check_ability_cards(catalog: CardCatalog, artist_definition: ArtistDefinition, problems: Array[String]) -> void:
	var artist_id: StringName = artist_definition.id
	for card_id: StringName in artist_definition.ability_card_ids:
		if catalog.card(card_id).kind != CardDefinition.Kind.ABILITY:
			problems.append("Ability card %s of %s is not an Ability card." % [card_id, artist_id])
	if not artist_definition.ability_card_ids.has(artist_definition.artist_ability_card_id):
		problems.append("The Normal side %s of %s is not one of its Ability cards." % [artist_definition.artist_ability_card_id, artist_id])
	var ascended_id: StringName = artist_definition.ascended_ability_card_id
	if ascended_id != &"":
		if catalog.card(ascended_id).kind != CardDefinition.Kind.ABILITY:
			problems.append("The Ascended side %s of %s is not an Ability card." % [ascended_id, artist_id])
		if artist_definition.ability_card_ids.has(ascended_id):
			problems.append("The Ascended side %s of %s is also listed as an Ability card." % [ascended_id, artist_id])
	for card_id: StringName in _all_ability_card_ids(artist_definition):
		var unit_id: StringName = catalog.card(card_id).unit_definition_id
		if unit_id != &"" and unit_id != artist_id and not artist_definition.summon_pool.has(unit_id):
			problems.append("Ability card %s of %s names unit %s, which is neither the Artist nor one of its summons." % [card_id, artist_id, unit_id])


func _check_summons(catalog: CardCatalog, artist_definition: ArtistDefinition, problems: Array[String]) -> void:
	for summon_id: StringName in artist_definition.summon_pool:
		if artist_definition.summon_pool[summon_id] <= 0:
			problems.append("Summon %s of %s has a pool count of %d." % [summon_id, artist_definition.id, artist_definition.summon_pool[summon_id]])
		var naming_cards: int = 0
		for card_id: StringName in artist_definition.ability_card_ids:
			if catalog.card(card_id).unit_definition_id == summon_id:
				naming_cards += 1
		if naming_cards != 1:
			problems.append("Summon %s of %s has %d Ability cards naming it, not 1." % [summon_id, artist_definition.id, naming_cards])


## A token name may belong to one Artist only: the effect context works out a
## token's owner from its name (step 1.4).
func _check_tokens(artist_definition: ArtistDefinition, token_owners: Dictionary[StringName, StringName], problems: Array[String]) -> void:
	for token: StringName in artist_definition.token_pool:
		if artist_definition.token_pool[token] <= 0:
			problems.append("Token %s of %s has a pool count of %d." % [token, artist_definition.id, artist_definition.token_pool[token]])
		if token_owners.has(token) and token_owners[token] != artist_definition.id:
			problems.append("Token %s is in the pools of both %s and %s." % [token, token_owners[token], artist_definition.id])
		token_owners[token] = artist_definition.id


func _all_ability_card_ids(artist_definition: ArtistDefinition) -> Array[StringName]:
	var ids: Array[StringName] = artist_definition.ability_card_ids.duplicate()
	if artist_definition.ascended_ability_card_id != &"":
		ids.append(artist_definition.ascended_ability_card_id)
	return ids


func _all_card_ids(artist_definition: ArtistDefinition) -> Array[StringName]:
	var ids: Array[StringName] = artist_definition.deck_card_ids.duplicate()
	ids.append_array(_all_ability_card_ids(artist_definition))
	return ids
