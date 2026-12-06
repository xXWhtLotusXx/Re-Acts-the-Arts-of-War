class_name ArtistVisuals
extends Resource

## How one Artist looks on the table (vetting rule V24): their playmat, their
## colour, a standee for their Artist and each Summon, their card faces, and a
## visual effect scene for every card effect. Kept in
## data/artists/<artist>/visuals/visuals.tres, beside (not inside) the card data
## the card catalog reads. Art comes from the official Tabletop Simulator mod
## (downloaded 2026-12-06 with the user's approval).

@export var artist_id: StringName
## The colour that marks this Artist's player: banners, chain slot edges.
@export var colour: Color = Color.WHITE
## The Artist's mat: one player's 5 × 3 half of the board, with a card area at
## each side, 2:1.
@export var playmat: Texture2D
## Unit definition id (the Artist id for the Artist, a Summon's
## unit_definition_id) -> its standee art.
@export var standees: Dictionary[StringName, StandeeArt] = {}
## Card id -> the card's face, for the play announcement and the card rows.
@export var card_faces: Dictionary[StringName, Texture2D] = {}
@export var card_back: Texture2D
## Masterpiece card position (0 to 2, as the engine numbers them) -> its face.
## Masterpiece cards are known only by position, not by card id.
@export var masterpiece_faces: Dictionary[int, Texture2D] = {}
## One entry per card effect of the Artist's cards.
@export var card_effects: Array[CardEffectVisual] = []
