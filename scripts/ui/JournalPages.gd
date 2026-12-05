extends RefCounted

class_name JournalPages

const ProgrammingManualData = preload("res://scripts/data/ProgrammingManual.gd")

## Builds the journal's front pages (INDEX, LOGBOOK spreads) around the
## knowledge entries. Used by the shelter table and by the Ark.

const LOG_LINES_PER_SIDE := 6

const INDEX_SPECS := [
	{"kind": "location", "label": "LOCATIONS"},
	{"kind": "material", "label": "MATERIALS"},
	{"kind": "equipment", "label": "EQUIPMENT"},
	{"kind": "mechanism", "label": "MECHANISMS"},
	{"kind": "structure", "label": "STRUCTURES"},
	{"kind": "drone", "label": "DRONES"},
	{"kind": "enemy", "label": "ENEMIES"},
	{"kind": "machine", "label": "MACHINES"},
	{"kind": "tape", "label": "MEDIA"},
	{"kind": "operator", "label": "FALLEN"},
]

## INDEX, then front_pages, then the knowledge entries.
static func assemble(given_front_pages: Array, entries: Array) -> Array:
	# The programming MANUAL (#16) is in every journal: table, bench and Ark.
	var front_pages: Array = given_front_pages.duplicate()
	front_pages.append_array(ProgrammingManualData.build_pages(GameState.has_advanced_engine()))
	var index_entry := build_index_entry(entries, 1 + front_pages.size())
	# LOGBOOK first in the index, opening on its newest spread.
	var log_page := -1
	var log_unread := false
	var log_lines := 0
	for page_index in range(front_pages.size()):
		var page: Dictionary = Dictionary(front_pages[page_index])
		if str(page.get("subject_kind", "")) == "logbook":
			log_page = 1 + page_index
			log_unread = bool(page.get("unread", false))
			log_lines += Array(page.get("log_lines", [])).size()
	var categories: Array = Array(index_entry.get("categories", []))
	if log_page != -1:
		categories.push_front({"kind": "logbook", "label": "LOGBOOK", "total": log_lines, "discovered": log_lines, "unread": log_unread, "page_index": log_page, "count_text": "%d ENTRIES" % log_lines})
	# GOALS on top: it was reachable only by turning one page from the INDEX.
	for page_index in range(front_pages.size()):
		var page: Dictionary = Dictionary(front_pages[page_index])
		if str(page.get("subject_kind", "")) == "goals":
			var goals: Array = Array(page.get("goals", []))
			var done := mini(int(page.get("goal_index", 0)), goals.size())
			categories.push_front({"kind": "goals", "label": "GOALS", "total": goals.size(), "discovered": done, "unread": bool(page.get("unread", false)), "badge": str(page.get("badge", "goal_new")), "page_index": 1 + page_index, "count_text": "%d / %d DONE" % [done, goals.size()]})
			break
	var manual_page := -1
	var manual_count := 0
	for page_index in range(front_pages.size()):
		if str(Dictionary(front_pages[page_index]).get("subject_kind", "")) == "manual":
			manual_count += 1
			if manual_page == -1:
				manual_page = 1 + page_index
	if manual_page != -1:
		var insert_at := 0
		for category_index in range(categories.size()):
			if str(Dictionary(categories[category_index]).get("kind", "")) in ["goals", "logbook"]:
				insert_at = category_index + 1
		categories.insert(insert_at, {"kind": "manual", "label": "MANUAL", "total": manual_count, "discovered": manual_count, "unread": false, "page_index": manual_page, "count_text": "%d PAGES" % manual_count})
	index_entry["categories"] = categories
	var pages: Array = [index_entry]
	pages.append_array(front_pages)
	pages.append_array(entries)
	return pages

## The GOALS page of the current run (shelter table and bench).
static func build_goals_page() -> Dictionary:
	var view := GameState.get_campaign_view()
	return {
		"subject_key": GameState.CAMPAIGN_PAGE_KEY,
		"subject_kind": "goals",
		"subject_type": "goals",
		"title": "GOALS",
		"locked": false,
		"unread": bool(view.get("unread", false)),
		"badge": "goal_done" if int(view.get("done_unseen", 0)) > 0 else "goal_new",
		"attempts": 0,
		"recipes": [],
		"recipe_ids": [],
		"goal_index": int(view.get("goal_index", 0)),
		"goals": Array(view.get("goals", [])),
		"side_goals": Array(view.get("side_goals", [])),
		"side_done": Array(view.get("side_done", [])),
	}

## One spread per LOG_LINES_PER_SIDE * 2 lines of GameState.get_story_log_view().
static func build_logbook_pages(view: Dictionary) -> Array:
	var pages: Array = []
	var lines: Array = Array(view.get("lines", []))
	var per_spread := LOG_LINES_PER_SIDE * 2
	var spread_count := maxi(1, ceili(float(lines.size()) / float(per_spread)))
	for spread_index in range(spread_count):
		pages.append({
			"subject_key": GameState.STORY_PAGE_KEY,
			"subject_kind": "logbook",
			"subject_type": "logbook",
			"title": "LOGBOOK",
			"locked": false,
			"unread": bool(view.get("unread", false)),
			"attempts": 0,
			"recipes": [],
			"recipe_ids": [],
			"log_lines": lines.slice(spread_index * per_spread, (spread_index + 1) * per_spread),
			"log_lines_per_side": LOG_LINES_PER_SIDE,
			"log_spread": spread_index + 1,
			"log_spreads": spread_count,
		})
	return pages

static func build_index_entry(entries: Array, front_page_count: int) -> Dictionary:
	return {
		"subject_key": "__index__",
		"subject_kind": "index",
		"subject_type": "index",
		"title": "INDEX",
		"description": "",
		"locked": false,
		"unread": false,
		"attempts": 0,
		"recipes": [],
		"recipe_ids": [],
		"categories": _build_index_categories(entries, front_page_count),
	}

static func _build_index_categories(entries: Array, front_page_count: int) -> Array:
	var categories: Array = []
	for spec_variant in INDEX_SPECS:
		var spec: Dictionary = spec_variant
		var kind := str(spec.get("kind", ""))
		var total := 0
		var discovered := 0
		var unread := false
		var first_page_index := -1
		for entry_index in range(entries.size()):
			var entry: Dictionary = Dictionary(entries[entry_index])
			if str(entry.get("subject_kind", "")) != kind:
				continue
			total += 1
			if not bool(entry.get("locked", true)):
				discovered += 1
			if bool(entry.get("unread", false)):
				unread = true
			# Land on the first known subject, not on a "??" page.
			if first_page_index == -1 and not bool(entry.get("locked", true)):
				first_page_index = entry_index + front_page_count
		if total <= 0:
			continue
		# Nothing known yet: the row is shown dimmed and does not open a page.
		categories.append({
			"kind": kind,
			"label": str(spec.get("label", kind.to_upper())),
			"total": total,
			"discovered": discovered,
			"count_text": "%d / %d KNOWN" % [discovered, total],
			"unread": unread,
			"page_index": first_page_index,
		})
	return categories
