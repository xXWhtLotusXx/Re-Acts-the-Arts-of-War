class_name ReactCatalogValidator
extends CatalogValidator

## The card-data rules (vetting rule V14: a Resource default never stands in for
## a printed value) plus the rules the engine relies on.

const DECK_SIZE: int = 30


func problems_in(catalog: CardCatalog, artist_ids: Array[StringName]) -> Array[String]:
	# Plain-English implementation (each failed rule adds one sentence naming the
	# Artist or card; nothing stops at the first problem):
	# 1. Artist: id equals the id it was asked for; name is not empty; a setup
	#    behaviour is set; no passive trigger is empty.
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
	# 8. Card ids are unique across all the Artists checked.
	assert(false, "not implemented: step 2.1")
	return []
