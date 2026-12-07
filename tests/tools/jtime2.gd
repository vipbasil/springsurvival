extends SceneTree
func t(label: String, c: Callable, n: int = 5) -> void:
	var t0 := Time.get_ticks_usec()
	for i in range(n):
		c.call()
	print(label, " ms: ", float(Time.get_ticks_usec() - t0) / 1000.0 / float(n))
func _initialize() -> void:
	if str(root.get_node("GameState").get("SAVE_ROOT")) == "user://":
		print("FAILS: 1  (refusing to run against real saves: use tests/run.sh)")
		quit()
		return
	await process_frame
	var gs = root.get_node("GameState")
	gs.deploy_new_run("dren")
	t("base entries", func(): gs._build_research_journal_display_entries())
	var entries: Array = gs._build_research_journal_display_entries()
	t("study info all", func():
		for e in entries: gs.get_study_info(str(e.get("subject_key", ""))))
	t("links all", func():
		var known := {}
		for e in entries: known[str(e.get("subject_key",""))] = true
		for e in entries: gs._add_journal_links(e, known, {}))
	t("related ids all", func():
		for e in entries: gs._get_related_recipe_ids(str(e.get("subject_key", ""))))
	t("subject def by key all", func():
		for e in entries: gs._get_research_subject_definition_by_key(str(e.get("subject_key", ""))))
	print("entries ", entries.size())
	quit()
