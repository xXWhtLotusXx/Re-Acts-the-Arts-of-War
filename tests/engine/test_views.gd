extends GutTest

## Requirements for what each viewer may see (step 1.1). Phones, the table and
## the computer opponent only ever read views, so these tests are what keeps
## hidden information hidden.


# Requirement: a player sees their own hand and only the size of the opponent's.
func test_player_view_hides_the_opponent_hand() -> void:
	# Given a state where Player 1 holds 3 cards and Player 2 holds 5
	# When Player 1's view is built
	# Then it lists Player 1's 3 card ids and shows Player 2's hand only as 5 cards
	fail_test("not implemented: step 1.1")


# Requirement: deck order is secret from everyone, including the deck's owner.
func test_views_show_deck_sizes_but_never_deck_order() -> void:
	# Given a state with 25 cards in each deck
	# When each player's view and the table view are built
	# Then each shows both decks only as 25 cards
	fail_test("not implemented: step 1.1")


# Requirement: the shared table screen sees no hand at all.
func test_table_view_shows_only_hand_sizes() -> void:
	# Given a state where both players hold cards
	# When the table view is built
	# Then both hands appear only as sizes
	fail_test("not implemented: step 1.1")


# Requirement: a face-down chain card's identity is hidden from the opponent and
# the table, but its slot and owner stay visible (Fortune Teller, ruling R6).
func test_face_down_chain_card_is_hidden_from_everyone_but_its_owner() -> void:
	# Given a chain with a face-down card in slot 3 owned by Player 2
	# When Player 1's view, the table view and Player 2's view are built
	# Then Player 1 and the table see slot 3 owned by Player 2 with no card id
	# And Player 2 sees the card id
	fail_test("not implemented: step 1.1")


# Requirement: a paused resolution reaches views only as public metadata: never
# its starting state (a full copy of the game), its recorded answers (which can
# reveal private choices) or its event bookkeeping.
func test_views_show_only_public_metadata_of_a_paused_resolution() -> void:
	# Given a state with an open resolution waiting on a question, holding two
	#   recorded answers
	# When each player's view and the table view are built
	# Then each shows the resolution with exactly the keys kind,
	#   controlling_player, chain_slot_index and source
	# And none contains its starting_state, answers or reported_event_count
	# And for a face-down chain slot, only its owner's view shows the source's
	#   card_id
	fail_test("not implemented: step 1.1")


# Requirement (non-interference): changing only the opponent's hidden
# information changes nothing a player can see.
func test_player_view_is_identical_when_only_opponent_secrets_differ() -> void:
	# Given two states identical except for Player 2's hand contents, both deck
	#   orders, and a paused resolution's starting state
	# When Player 1's view of each is built
	# Then the two views' fingerprints are identical
	fail_test("not implemented: step 1.1")


# Requirement (sensitivity control): a view does change when the viewer's own
# information changes, so the test above can't pass by hiding everything.
func test_player_view_changes_when_the_viewer_own_hand_changes() -> void:
	# Given two states identical except for Player 1's hand contents
	# When Player 1's view of each is built
	# Then the two views' fingerprints differ
	fail_test("not implemented: step 1.1")


# Requirement: an event's private part reaches only its owner.
func test_draw_event_shows_the_card_only_to_the_drawing_player() -> void:
	# Given a CARD_DRAWN event for Player 1 whose private part names the card
	# When it is seen by Player 1, by Player 2 and by the table
	# Then Player 1 sees the card id; Player 2 and the table see only that a
	#   card was drawn
	# And none of the three copies keeps a private part
	fail_test("not implemented: step 1.1")
