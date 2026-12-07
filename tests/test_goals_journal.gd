extends SceneTree
var gs
var CG
var JP
var JN
var OV
var fails := 0
func check(label: String, ok: bool, detail: String = "") -> void:
	print(("PASS " if ok else "FAIL ") + label + ("" if detail.is_empty() else "  [" + detail + "]"))
	if not ok: fails += 1
func satisfy(c: Dictionary) -> void:
	if c.has("any"): satisfy(Dictionary(Array(c.any)[0])); return
	if c.has("stat"):
		var have := int(Dictionary(gs.campaign.get("stats", {})).get(str(c.stat), 0))
		gs.bump_campaign_stat(str(c.stat), maxi(int(c.at_least) - have, 0)); return
	if c.has("place_type"):
		gs.location_cards.append({"id": "loc_%s" % c.place_type, "type": str(c.place_type), "position": {"x": 0, "y": 0}}); return
	if c.has("locations"):
		while gs.location_cards.size() < int(c.locations):
			gs.location_cards.append({"id": "loc_f_%d" % gs.location_cards.size(), "type": "field", "position": {"x": 1, "y": gs.location_cards.size()}})
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	gs = root.get_node("GameState")
	CG = load("res://scripts/data/CampaignGoals.gd")
	JP = load("res://scripts/ui/JournalPages.gd")
	JN = load("res://scripts/ui/JournalNav.gd")
	OV = load("res://scripts/ui/WorkshopOverlayRuntime.gd")
	gs.deploy_new_run("vega")
	gs.location_cards.clear()
	gs.update_campaign()
	var pages: Array = JP.build_goals_pages()
	check("act 1 open: one GOALS page", pages.size() == 1 and int(pages[0].act) == 0, str(pages.size()))
	check("act 1 page has its 10 rows", Array(pages[0].rows).size() == 10, str(Array(pages[0].rows).size()))
	check("picked goal carries its ABOUT links", Array(Dictionary(Array(pages[0].act_goals)[1]).get("see_links", [])).size() > 0)
	check("NOW goal on the page", str(Dictionary(pages[0].get("first_open", {})).get("id", "")) == "step_outside")
	for g in Array(Dictionary(CG.acts()[0]).goals): satisfy(Dictionary(g.check))
	gs.update_campaign()
	pages = JP.build_goals_pages()
	var acts_seen := {}
	var act1_rows := 0
	var ids := {}
	for p in pages:
		acts_seen[int(p.act)] = true
		if int(p.act) == 1:
			act1_rows += Array(p.rows).size()
			var h := 0.0
			for r in Array(p.rows): h += JP.GOAL_ROW_DONE_H if bool(r.get("done", false)) else JP.GOAL_ROW_OPEN_H
			check("act 2 part %d fits its budget" % int(p.part), h <= JP.GOAL_ROWS_BUDGET, str(h))
			for r in Array(p.rows): ids[str(r.id)] = int(ids.get(str(r.id), 0)) + 1
	check("acts 1 and 2 have spreads", acts_seen.size() == 2)
	check("act 2: all 11 rows, each on exactly one part (act2_overflow)", act1_rows == 11 and ids.size() == 11 and ids.values().all(func(n): return n == 1), "%d rows, %d ids" % [act1_rows, ids.size()])
	check("act 1 page fully ticked", Array(pages[0].rows).all(func(r): return bool(r.get("done", false))))
	# nav_spreads
	var entries: Array = JP.assemble(pages, [])
	var nav = JN.new()
	nav.open_section("goals")
	check("GOALS tab lands on the current act", int(nav.current_entry(entries).get("act", -1)) == 1, str(nav.current_entry(entries).get("act", -1)))
	var before := int(nav.current_entry(entries).get("spread", -1))
	nav.history.append(nav.snapshot())
	nav.step(entries, -1)
	check("< goes to the previous spread", int(nav.current_entry(entries).get("spread", -1)) == before - 1, "%d -> %d" % [before, int(nav.current_entry(entries).get("spread", -1))])
	check("BACK returns to the spread we came from", nav.back() and int(nav.current_entry(entries).get("spread", -1)) == before)
	nav.open_section("materials")
	OV.apply_journal_hit(nav, {"action": "tab", "arg": "goals"}, entries)
	check("ALL GOALS / GOALS tab lands on the current act", int(nav.current_entry(entries).get("act", -1)) == 1)
	OV.apply_journal_hit(nav, {"action": "goal_pick", "arg": "first_harvest"}, entries)
	check("goal_pick sets the picked goal", nav.goal_pick == "first_harvest")
	# a subject's GOAL link opens the act with that goal picked
	nav.open_section("materials")
	nav.open_subject(entries, "__goals__#dig_room")
	check("GOAL link opens GOALS with the goal picked", nav.section == "goals" and nav.goal_pick == "dig_room" and int(nav.current_entry(entries).get("act", -1)) == 1, "%s %s" % [nav.section, nav.goal_pick])
	print("FAILS: %d" % fails)
	quit()
