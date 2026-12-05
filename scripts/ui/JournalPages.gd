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
		"see": GameState.get_goal_see_links(),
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
