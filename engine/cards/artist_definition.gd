class_name ArtistDefinition
extends Resource

## One Artist's static information: their cards, setup and passive triggers.

@export var id: StringName
@export var name: String
## False for the Painter and the Animator, who have no deck (ruling R4).
@export var has_deck: bool
## Each distinct Action card in the deck, listed once. How many copies of each is
## stated only on the CardDefinition (one source of truth); the card catalog
## validator (pull request 2) checks the copies add up to 30.
@export var deck_card_ids: Array[StringName]
## Ability cards in front of the player from the start, including the Normal
## side of the Artist Ability card.
@export var ability_card_ids: Array[StringName]
## The Artist Ability card is two-sided (rulebook): this is its Normal side, one
## of ability_card_ids. While the Artist is Ascended, the Ascended side is in
## play in its place.
@export var artist_ability_card_id: StringName
@export var ascended_ability_card_id: StringName
## Summon definition ids this Artist can put on the board, with how many of each.
@export var summon_pool: Dictionary[StringName, int]
## Tokens this Artist owns, with how many of each (for example 20 Ink). Token
## names are unique to their Artist, so a token's name tells whose pool it is in;
## you can't place more than you own (rulebook).
@export var token_pool: Dictionary[StringName, int]
## Runs once during setup, after the first player is chosen (ruling R14).
@export var setup_behaviour: CardEffect
## The Artist's passive abilities that fire on events (for example a unit entering
## a Mural, or a third Scale landing in a zone).
@export var passive_triggers: Array[TriggerCondition]
