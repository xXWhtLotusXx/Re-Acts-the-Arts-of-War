class_name CardTranscript
extends RefCounted

## Reads one Artist's verbatim card transcription (docs/artists/<Artist>.md) into
## plain rows, so the card data can be compared with what is printed (vetting
## rule V6). Only runs of spaces are collapsed; everything else, Unicode, bold
## markers and icon placeholders such as "[adjacent icon]" included, is kept as
## printed.
##
## A row is one card: {"name": String, "kind": CardDefinition.Kind,
## "copies": int, "effects": [{"type": EffectDefinition.Type, "label": String,
## "printed_cost": String, "printed_text": String}]}.

const ARTISTS_DOCUMENTS_FOLDER: String = "res://docs/artists/"


## Every card row of `document_name` (for example "Calligrapher.md"), in the
## order the document lists them.
func rows_of(document_name: String) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Read the document. Ability-card sections ("Artist Ability Card",
	#    "Ascended side", each "###" card under "Other Ability Cards") are tables
	#    with the columns Type | Cost bar | Label | Effect: one effect per row,
	#    the card name taken from the bold title above the table, copies 0.
	# 2. The "Action Deck" table has Name | Copies | Effects | Footer: one card
	#    per row, its Effects cell read as "TYPE — COST — text" (a blank cost bar
	#    is written "(blank cost bar)" or "(no cost text; blank bar)" and reads
	#    as an empty cost).
	# 3. Collapse runs of spaces in every text cell; keep everything else.
	# 4. A card printed several times with identical text (for example the four
	#    Sealbrush Spirits) gives one row per printed card id.
	# 5. Return the rows in document order.
	assert(false, "not implemented: step 2.1")
	return []
