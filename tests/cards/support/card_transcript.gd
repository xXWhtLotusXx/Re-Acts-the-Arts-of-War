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


## Which kind of table the reader is in.
enum Table {
	NONE,
	ABILITY,
	DECK,
}

const ABILITY_COLUMNS: int = 4
const DECK_COLUMNS: int = 4
const BLANK_COSTS: Array[String] = ["(blank cost bar)", "(no cost text; blank bar)", "(green bar, no cost)"]
const NO_LABEL: String = "(none)"
const TYPES: Dictionary[String, EffectDefinition.Type] = {
	"INTENTION": EffectDefinition.Type.INTENTION,
	"REACTION": EffectDefinition.Type.REACTION,
	"PASSIVE": EffectDefinition.Type.PASSIVE,
}


## Every card row of `document_name` (for example "Calligrapher.md"), in the
## order the document lists them.
func rows_of(document_name: String) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Read the document. Ability-card sections ("Artist Ability Card",
	#    "Ascended side", each "###" card under "Other Ability Cards") are tables
	#    with the columns Type | Cost bar | Label | Effect: one effect per row,
	#    the card name taken from the bold title above the table, copies 0.
	#    Each new table starts a new card, and every row must have all 4 cells.
	# 2. The "Action Deck" table has Name | Copies | Effects | Footer: one card
	#    per row, its Effects cell read as "TYPE — COST — text" (a blank cost bar
	#    is written "(blank cost bar)" or "(no cost text; blank bar)" and reads
	#    as an empty cost).
	# 3. Collapse runs of spaces in every text cell; keep everything else.
	# 4. A card printed several times with identical text (for example the four
	#    Sealbrush Spirits) gives one row per printed card id.
	# 5. Return the rows in document order.
	var lines: PackedStringArray = FileAccess.get_file_as_string(ARTISTS_DOCUMENTS_FOLDER + document_name).split("\n")
	var rows: Array[Dictionary] = []
	var card_name: String = ""
	var printed_count: int = 1
	var boxes: Array[Dictionary] = []
	var table: Table = Table.NONE
	for raw_line: String in lines:
		var line: String = raw_line.strip_edges()
		if line.begins_with("|"):
			var cells: PackedStringArray = _cells_of(line)
			if cells[0] == "Type":
				# A new ability table always starts a new card.
				_add_ability_rows(rows, card_name, printed_count, boxes)
				table = Table.ABILITY
				continue
			if cells[0] == "Name":
				table = Table.DECK
				continue
			if cells[0].begins_with("---"):
				continue
			# 1. An effect box of the current Ability card.
			if table == Table.ABILITY:
				assert(cells.size() == ABILITY_COLUMNS, "Ability row should have %d cells: %s" % [ABILITY_COLUMNS, line])
				boxes.append(_box(cells[0], cells[1], cells[2], cells[3]))
			# 2. A whole Action card.
			elif table == Table.DECK:
				assert(cells.size() == DECK_COLUMNS, "Deck row should have %d cells: %s" % [DECK_COLUMNS, line])
				rows.append(_deck_row(cells))
			continue
		_add_ability_rows(rows, card_name, printed_count, boxes)
		table = Table.NONE
		# 1 and 4. The card's name, and how many times it is printed.
		if line.begins_with("### "):
			card_name = _heading_name(line)
			printed_count = _printed_count(line)
		elif line.begins_with("## "):
			card_name = ""
			printed_count = 1
		elif card_name.is_empty() and line.find("**") != -1 and line.find(" — **") != -1:
			card_name = line.get_slice("**", 1)
	_add_ability_rows(rows, card_name, printed_count, boxes)
	# 5. In document order.
	return rows


## The same rows built from card data, for comparing with rows_of().
func rows_from_catalog(catalog: CardCatalog, artist_id: StringName) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Gather the Artist's deck card ids, then its Ability card ids, then its Ascended side if
	#    it has one.
	# 2. For each card, build its effect boxes (type, label, and printed cost and text with runs
	#    of spaces collapsed).
	# 3. Return one row per card with its name, kind, copies and boxes.
	var artist_definition: ArtistDefinition = catalog.artist(artist_id)
	var card_ids: Array[StringName] = artist_definition.deck_card_ids.duplicate()
	card_ids.append_array(artist_definition.ability_card_ids)
	if artist_definition.ascended_ability_card_id != &"":
		card_ids.append(artist_definition.ascended_ability_card_id)
	var rows: Array[Dictionary] = []
	for card_id: StringName in card_ids:
		var card_definition: CardDefinition = catalog.card(card_id)
		var boxes: Array[Dictionary] = []
		for box: EffectDefinition in card_definition.effects:
			boxes.append({"type": box.type, "label": box.label, "printed_cost": _collapsed(box.printed_cost), "printed_text": _collapsed(box.printed_text)})
		rows.append({"name": card_definition.name, "kind": card_definition.kind, "copies": card_definition.copies, "effects": boxes})
	return rows


## Every row on one side and not the other, as readable sentences. Rows are
## matched as a whole, so a card printed several times (four identical Sealbrush
## Spirits) must appear as often on both sides.
func differences(transcript_rows: Array[Dictionary], data_rows: Array[Dictionary]) -> Array[String]:
	# Plain-English implementation:
	# 1. Write every card-data row as text.
	# 2. For each transcript row, remove one matching card-data row, or report it as only in the
	#    transcript.
	# 3. Report every card-data row left over as only in the card data, and return the reports.
	var found: Array[String] = []
	var unmatched_data: Array[String] = []
	for row: Dictionary in data_rows:
		unmatched_data.append(var_to_str(row))
	for row: Dictionary in transcript_rows:
		var key: String = var_to_str(row)
		var index: int = unmatched_data.find(key)
		if index == -1:
			found.append("In the transcript but not the card data: %s" % key)
		else:
			unmatched_data.remove_at(index)
	for key: String in unmatched_data:
		found.append("In the card data but not the transcript: %s" % key)
	return found


## Adds the card the ability table just read (once per printed copy), then
## empties `boxes` for the next card.
func _add_ability_rows(rows: Array[Dictionary], card_name: String, printed_count: int, boxes: Array[Dictionary]) -> void:
	# Plain-English implementation:
	# 1. Stop if no boxes were read.
	# 2. Assert a card name was read for them.
	# 3. Add one Ability row with copies of the boxes per printed copy.
	# 4. Empty the boxes.
	if boxes.is_empty():
		return
	assert(not card_name.is_empty(), "An ability table should follow a card name.")
	for printed_number: int in range(printed_count):
		rows.append({"name": card_name, "kind": CardDefinition.Kind.ABILITY, "copies": 0, "effects": boxes.duplicate(true)})
	boxes.clear()


func _box(type_cell: String, cost_cell: String, label_cell: String, text_cell: String) -> Dictionary:
	# Plain-English implementation:
	# 1. Return the box with its type looked up, "(none)" read as no label, and a blank cost bar
	#    read as an empty cost.
	return {
		"type": TYPES[type_cell],
		"label": "" if label_cell == NO_LABEL else label_cell,
		"printed_cost": "" if BLANK_COSTS.has(cost_cell) else cost_cell,
		"printed_text": text_cell,
	}


## A deck row: Name | Copies | "TYPE — COST — text" | Footer.
func _deck_row(cells: PackedStringArray) -> Dictionary:
	# Plain-English implementation:
	# 1. Split the Effects cell into type, cost and text.
	# 2. Build the single box from them, with no label.
	# 3. Return the row: the name without any bracketed suffix, kind Action, the copies, the box.
	var name_cell: String = cells[0]
	var bracket: int = name_cell.find(" (")
	var effect_parts: PackedStringArray = cells[2].split(" — ", true, 2)
	# Typed like rows_from_catalog's, so the two print identically.
	var boxes: Array[Dictionary] = [_box(effect_parts[0], effect_parts[1], NO_LABEL, effect_parts[2])]
	return {
		"name": name_cell if bracket == -1 else name_cell.substr(0, bracket),
		"kind": CardDefinition.Kind.ACTION,
		"copies": int(cells[1]),
		"effects": boxes,
	}


## 3. Each cell with its runs of spaces collapsed.
func _cells_of(line: String) -> PackedStringArray:
	# Plain-English implementation:
	# 1. Trim the outer bars from the line.
	# 2. Split it on bars, trimming and collapsing each cell.
	# 3. Return the cells.
	var inner: String = line.trim_prefix("|").trim_suffix("|")
	var cells: PackedStringArray = []
	for cell: String in inner.split("|"):
		cells.append(_collapsed(cell.strip_edges()))
	return cells


## "### Sealbrush Spirit (x4 cards: …)" -> "Sealbrush Spirit".
func _heading_name(line: String) -> String:
	# Plain-English implementation:
	# 1. Drop the "### " prefix.
	# 2. Return the heading up to any bracketed suffix.
	var heading: String = line.trim_prefix("### ")
	var bracket: int = heading.find(" (")
	return heading if bracket == -1 else heading.substr(0, bracket)


## "(x4 cards: …)" in a heading -> 4; otherwise 1.
func _printed_count(line: String) -> int:
	# Plain-English implementation:
	# 1. Return 1 if the line has no "(x" marker.
	# 2. Otherwise return the number after it.
	var marker: int = line.find("(x")
	if marker == -1:
		return 1
	return int(line.substr(marker + 2).get_slice(" ", 0))


func _collapsed(text: String) -> String:
	# Plain-English implementation:
	# 1. Replace double spaces with single ones until none are left, and return the text.
	var collapsed: String = text
	while collapsed.find("  ") != -1:
		collapsed = collapsed.replace("  ", " ")
	return collapsed
