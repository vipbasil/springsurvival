extends RefCounted

class_name JournalPages

const ProgrammingManualData = preload("res://scripts/data/ProgrammingManual.gd")

## Builds the journal's pages: GOALS, LOGBOOK spreads and MANUAL around the
## knowledge entries. JournalNav sorts them into the book's sections. Used by
## the shelter table, the bench and the Ark.

const LOG_LINES_PER_SIDE := 6

## front_pages, the MANUAL, then the knowledge entries.
static func assemble(given_front_pages: Array, entries: Array) -> Array:
	# The programming MANUAL (#16) is in every journal: table, bench and Ark.
	# NOW: the landing page; its lists are drawn from the other pages.
	var pages: Array = [{"subject_key": "__now__", "subject_kind": "now", "subject_type": "now", "title": "NOW", "locked": false, "unread": false, "goal_see": GameState.get_goal_see_links()}]
	pages.append_array(given_front_pages)
	for manual_page in ProgrammingManualData.build_pages(GameState.has_advanced_engine()):
		manual_page["see_links"] = GameState.journal_links_for(Array(Dictionary(manual_page).get("see", [])))
		pages.append(manual_page)
	pages.append_array(entries)
	return pages

## GOALS (#13 goals in acts): one spread per opened act, continued on further
## spreads when its rows do not fit. Rows: a done goal takes one line, an open
## goal its title and one line of how. Future acts have no pages.
const GOAL_ROW_DONE_H := 20.0
const GOAL_ROW_OPEN_H := 38.0
const GOAL_ROWS_BUDGET := 400.0

static func build_goals_pages() -> Array:
	var view := GameState.get_campaign_view()
	var pages: Array = []
	var current_act := int(view.get("current_act", 0))
	for act_variant in Array(view.get("acts", [])):
		var act: Dictionary = Dictionary(act_variant)
		var parts: Array = []
		var part_rows: Array = []
		var used := 0.0
		var act_rows: Array = []
		for goal_variant in Array(act.get("goals", [])):
			var linked: Dictionary = Dictionary(goal_variant).duplicate(true)
			linked["see_links"] = GameState.journal_links_for(Array(linked.get("see", [])))
			act_rows.append(linked)
		for row_variant in act_rows:
			var row: Dictionary = Dictionary(row_variant)
			var height := GOAL_ROW_DONE_H if bool(row.get("done", false)) else GOAL_ROW_OPEN_H
			if used + height > GOAL_ROWS_BUDGET and not part_rows.is_empty():
				parts.append(part_rows)
				part_rows = []
				used = 0.0
			part_rows.append(row)
			used += height
		parts.append(part_rows)
		for part_index in range(parts.size()):
			pages.append({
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
				"act": int(act.get("index", 0)),
				"act_title": str(act.get("title", "")),
				"done_count": int(act.get("done_count", 0)),
				"total": int(act.get("total", 0)),
				"part": part_index,
				"parts": parts.size(),
				"spread": pages.size(),
				"current": int(act.get("index", 0)) == current_act and part_index == 0,
				"rows": parts[part_index],
				"act_goals": act_rows,
				"first_open": Dictionary(view.get("first_open", {})),
				"current_act": current_act,
				"complete": bool(view.get("complete", false)),
				"see": GameState.get_goal_see_links(),
			})
	return pages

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
