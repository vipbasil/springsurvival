extends RefCounted



## Where the reader is in the journal, and how they move (#7). Shared by the
## shelter table, the programming bench and the Ark, so all three behave the
## same.
##
## A place in the book is {section, key, sub}:
## - section: one of SECTIONS (the tabs on the book's edge);
## - key: the subject_key of the page shown; "" = the section's grid (subject
##   sections) or its first spread (text sections);
## - sub: the grid sheet; the LOGBOOK spread (1..n, 0 = newest) - all its
##   spreads share one key; the recipe page on a subject page.
## Pages are found by key every time, never by their place in the list (the
## list changes as logbook spreads and new subjects appear).

const SECTIONS := [
	{"id": "now", "label": "NOW", "kinds": ["now"], "text": true},
	{"id": "goals", "label": "GOALS", "kinds": ["goals"], "text": true},
	{"id": "log", "label": "LOG", "kinds": ["logbook", "operator"], "text": true},
	{"id": "manual", "label": "MANUAL", "kinds": ["manual"], "text": true},
	{"id": "materials", "label": "MATERIALS", "kinds": ["material", "resource"], "text": false},
	{"id": "places", "label": "PLACES", "kinds": ["location"], "text": false},
	{"id": "gear", "label": "GEAR", "kinds": ["equipment", "tape"], "text": false},
	{"id": "machines", "label": "MACHINES", "kinds": ["machine", "mechanism", "structure"], "text": false},
	{"id": "drones", "label": "DRONES", "kinds": ["drone"], "text": false},
	{"id": "creatures", "label": "CREATURES", "kinds": ["enemy"], "text": false},
]
const GRID_COLUMNS := 4
const GRID_ROWS := 3
## Tiles per sheet: both facing pages.
const GRID_PER_SHEET := GRID_COLUMNS * GRID_ROWS * 2

var section := "now"
var key := ""
var sub := 0
var history: Array = []
## One line under the book for what a click could not do (an unknown link).
var note := ""
## Grid filter: "all", "new" or "make" (subjects that can be made right now).
var filter := "all"
## GOALS: the goal shown on the left page ("" = the act's first open goal).
var goal_pick := ""

static func section_def(section_id: String) -> Dictionary:
	for spec in SECTIONS:
		if str(Dictionary(spec).get("id", "")) == section_id:
			return Dictionary(spec)
	return {}

static func is_text_section(section_id: String) -> bool:
	return bool(section_def(section_id).get("text", false))

static func section_of_kind(kind: String) -> String:
	for spec in SECTIONS:
		if kind in Array(Dictionary(spec).get("kinds", [])):
			return str(Dictionary(spec).get("id", ""))
	return ""

## The section's entries, in book order (index pages are not part of any).
static func section_entries(entries: Array, section_id: String) -> Array:
	var kinds: Array = Array(section_def(section_id).get("kinds", []))
	var result: Array = []
	for entry_variant in entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		if str(Dictionary(entry_variant).get("subject_kind", "")) in kinds:
			result.append(entry_variant)
	return result

## A subject section's tiles: known subjects first (in book order), then the
## unknown "?" tiles.
static func grid_entries(entries: Array, section_id: String) -> Array:
	var known: Array = []
	var unknown: Array = []
	for entry in section_entries(entries, section_id):
		if bool(Dictionary(entry).get("locked", false)):
			unknown.append(entry)
		else:
			known.append(entry)
	return known + unknown

## Pages one can open: in subject sections only known subjects have a page.
static func readable_entries(entries: Array, section_id: String) -> Array:
	var result: Array = []
	for entry in section_entries(entries, section_id):
		if is_text_section(section_id) or not bool(Dictionary(entry).get("locked", false)):
			result.append(entry)
	return result

static func find_entry(entries: Array, subject_key: String) -> Dictionary:
	if subject_key.is_empty():
		return {}
	for entry_variant in entries:
		if typeof(entry_variant) == TYPE_DICTIONARY and str(Dictionary(entry_variant).get("subject_key", "")) == subject_key:
			return Dictionary(entry_variant)
	return {}

func snapshot() -> Dictionary:
	return {"section": section, "key": key, "sub": sub}

func restore(place: Dictionary) -> void:
	section = str(place.get("section", "goals"))
	key = str(place.get("key", ""))
	sub = int(place.get("sub", 0))

## Moves to a place; push = remember where we were for BACK.
func go(section_id: String, subject_key: String = "", sub_index: int = 0, push: bool = true) -> void:
	var next := {"section": section_id, "key": subject_key, "sub": sub_index}
	if next == snapshot():
		return
	if push:
		history.append(snapshot())
		while history.size() > 40:
			history.pop_front()
	restore(next)

func back() -> bool:
	if history.is_empty():
		return false
	restore(Dictionary(history.pop_back()))
	return true

func clear_history() -> void:
	history.clear()

## The entry on screen, or {} for a grid. Text sections without a key show
## their default spread (LOG: the newest logbook spread; others: the first).
func current_entry(entries: Array) -> Dictionary:
	if not key.is_empty():
		var found := find_entry(entries, key)
		if str(found.get("subject_kind", "")) == "logbook":
			found = _logbook_spread_entry(entries, sub)
		elif str(found.get("subject_kind", "")) == "goals":
			found = _goals_spread_entry(entries, sub)
		if not found.is_empty():
			if not bool(found.get("locked", false)) or is_text_section(section):
				return found
		key = ""
	if not is_text_section(section):
		return {}
	var pages := readable_entries(entries, section)
	if pages.is_empty():
		return {}
	if section == "log":
		var newest := _logbook_spread_entry(entries, 0)
		if not newest.is_empty():
			return newest
	if section == "goals":
		# The GOALS tab and ALL GOALS land on the current act's spread.
		for page in pages:
			if bool(Dictionary(page).get("current", false)):
				return Dictionary(page)
	return Dictionary(pages[0])

## A GOALS spread by number (0..n-1); out of range = the current act's.
static func _goals_spread_entry(entries: Array, spread: int) -> Dictionary:
	var current := {}
	for entry_variant in entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var page: Dictionary = Dictionary(entry_variant)
		if str(page.get("subject_kind", "")) != "goals":
			continue
		if int(page.get("spread", -1)) == spread:
			return page
		if bool(page.get("current", false)):
			current = page
	return current

static func _spread_of(page: Dictionary) -> int:
	match str(page.get("subject_kind", "")):
		"logbook":
			return int(page.get("log_spread", 0))
		"goals":
			return int(page.get("spread", 0))
	return 0

## A LOGBOOK spread by number (1..n); 0 or out of range = the newest.
static func _logbook_spread_entry(entries: Array, spread: int) -> Dictionary:
	var last := {}
	for entry_variant in entries:
		if typeof(entry_variant) != TYPE_DICTIONARY:
			continue
		var page: Dictionary = Dictionary(entry_variant)
		if str(page.get("subject_kind", "")) != "logbook":
			continue
		if int(page.get("log_spread", 0)) == spread:
			return page
		last = page
	return last

## Pages that < and > step through in this section, and where the current one is.
func stepping(entries: Array) -> Dictionary:
	var current := current_entry(entries)
	if current.is_empty():
		return {"pages": [], "index": -1}
	var pages := readable_entries(entries, section)
	var current_key := str(current.get("subject_key", ""))
	var spread := _spread_of(current)
	for index in range(pages.size()):
		var page: Dictionary = Dictionary(pages[index])
		if str(page.get("subject_key", "")) == current_key and _spread_of(page) == spread:
			return {"pages": pages, "index": index}
	return {"pages": pages, "index": -1}

## < (-1) or > (+1): the neighbour page in this section, or a grid sheet.
## Never pushes history.
func step(entries: Array, direction: int) -> void:
	var current := current_entry(entries)
	if current.is_empty():
		var sheets := grid_sheet_count(entries)
		sub = clampi(sub + direction, 0, sheets - 1)
		return
	var info := stepping(entries)
	var pages: Array = Array(info.get("pages", []))
	var index := int(info.get("index", -1))
	var target := index + direction
	if index < 0 or target < 0 or target >= pages.size():
		return
	var page: Dictionary = Dictionary(pages[target])
	key = str(page.get("subject_key", ""))
	sub = _spread_of(page)
	goal_pick = ""

func can_step(entries: Array, direction: int) -> bool:
	var current := current_entry(entries)
	if current.is_empty():
		var sheets := grid_sheet_count(entries)
		return sub + direction >= 0 and sub + direction < sheets
	var info := stepping(entries)
	var target := int(info.get("index", -1)) + direction
	return int(info.get("index", -1)) >= 0 and target >= 0 and target < Array(info.get("pages", [])).size()

func grid_sheet_count(entries: Array) -> int:
	return maxi(ceili(float(section_entries(entries, section).size()) / float(GRID_PER_SHEET)), 1)

## Opens a subject's page (from a link, a tile, or a card on the table).
## Unknown subjects have no page: nothing happens and false comes back.
func open_subject(entries: Array, subject_key: String, push: bool = true) -> bool:
	# A goal link ("__goals__#<goal id>"): that goal's act spread, the goal picked.
	if subject_key.contains("#"):
		var goal_id := subject_key.get_slice("#", 1)
		var goals_key := subject_key.get_slice("#", 0)
		for page in section_entries(entries, "goals"):
			for row in Array(Dictionary(page).get("rows", [])):
				if str(Dictionary(row).get("id", "")) == goal_id:
					go("goals", goals_key, int(Dictionary(page).get("spread", 0)), push)
					goal_pick = goal_id
					return true
		return false
	var entry := find_entry(entries, subject_key)
	if entry.is_empty() or bool(entry.get("locked", false)):
		return false
	var target_section := section_of_kind(str(entry.get("subject_kind", "")))
	if target_section.is_empty():
		return false
	go(target_section, subject_key, 0, push)
	return true

func open_section(section_id: String, push: bool = true) -> void:
	filter = "all"
	go(section_id, "", 0, push)

## "MATERIALS › METAL · 3 / 9", or "MATERIALS · 9 / 14 KNOWN" on a grid.
func breadcrumb(entries: Array) -> String:
	var label := str(section_def(section).get("label", section.to_upper()))
	var current := current_entry(entries)
	if current.is_empty():
		var all := section_entries(entries, section)
		var known := readable_entries(entries, section).size()
		return "%s · %d / %d KNOWN" % [label, known, all.size()]
	var info := stepping(entries)
	var title := str(current.get("title", "")).to_upper()
	if title.begins_with(label + ": "):
		title = title.substr(label.length() + 2)
	if str(current.get("subject_kind", "")) == "logbook" and int(current.get("log_spreads", 1)) > 1:
		title = "LOGBOOK %d / %d" % [int(current.get("log_spread", 1)), int(current.get("log_spreads", 1))]
	if title == label:
		title = ""
	var count := Array(info.get("pages", [])).size()
	var position := "" if count <= 1 else " · %d / %d" % [int(info.get("index", 0)) + 1, count]
	if title.is_empty():
		return label + position
	return "%s › %s%s" % [label, title, position]

## Does a section hold anything unread (the dot on its tab)?
static func section_unread(entries: Array, section_id: String) -> bool:
	for entry in section_entries(entries, section_id):
		var page: Dictionary = Dictionary(entry)
		if bool(page.get("unread", false)) and (is_text_section(section_id) or not bool(page.get("locked", false))):
			return true
	return false
