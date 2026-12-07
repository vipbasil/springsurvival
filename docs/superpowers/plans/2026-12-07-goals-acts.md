# Goals carry the new systems — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Three acts that open in order, any-order goals inside the open act, hidden-but-counting future acts, 26 goals (7 new) read from `resources/goals.json`, and a journal that shows one spread per opened act.

**Architecture:** Goal content moves from `CampaignGoals.gd`/`StoryLog.gd` constants into `resources/goals.json`, loaded by `CampaignGoals.gd` (logic only). The run's campaign keeps a list of done goal ids instead of one index; `GameState.update_campaign()` ticks the current act's goals in any order and opens the next act. The journal builds one GOALS page per opened act; NOW points at the first open goal.

**Tech Stack:** Godot 4.6, GDScript. Tests are headless SceneTree scripts (`extends SceneTree`, `check(label, ok)` helper, `print("FAILS: %d")`) kept in the session scratchpad `test/` folder and run on the test server as in the project's existing workflow (`../bin/godot --headless --path . --script res://zz_<name>.gd`, save dir wiped first; scripts are copied in as `zz_*.gd`, never committed). In-game screenshots use `DISPLAY=:78 … --rendering-driver opengl3 --resolution 1280x720`.

**Spec:** `docs/superpowers/specs/2026-12-07-goals-acts-design.md`

## Global Constraints

- No gameplay numbers in GDScript: goal targets and reward quantities live only in `resources/goals.json` (owner rule, as `resources/balance.json`).
- Acts open in order; inside the open act any order; future acts hidden but their checks keep working; a future-act goal already satisfied ticks once when its act opens.
- FACE THE WARDEN (`"last": true`) ticks only when every other goal of every act is done.
- Old saves never go back an act.
- Existing logbook lines kept verbatim; each act gets an `opened_log` line.
- Every new UI text in the journal's existing style; the journal stays reachable on every screen.
- Branch `goals-acts`; one commit per task; merge only when the owner says so.

## Plan review (Astra + Fable, 2026-12-07) — folded in

- New campaign state survives saves: `_normalize_campaign` rebuilds the campaign from a key list on every load and save, so all new counters live in `campaign.stats` and the normaliser keeps `done` and `act_logged` (Tasks 2, 3).
- Migration keeps the frozen old order (`V4_GOAL_IDS`) and the existing v1→v3→v4 index chain, then converts to `done`; a finished campaign (index ≥ 18) stays finished; migrated saves never get earlier acts' opening lines (Task 3).
- GOALS spreads share one page key, so navigation carries the spread number in `nav.sub`; the GOALS tab, ALL GOALS, the arrows and BACK are tested (Task 4).
- `get_current_act()` never returns past the last act; `all_done` is separate (Task 3).

## Review Focus

- A goal ticking twice (reward and logbook line duplicated) when `update_campaign()` runs every second and an act opens mid-call — expected: exactly once. → Task 3 test `tick_once_across_act_open`.
- An old save in old Act 3 with no `closed_nights_best` stat — expected: stays in Act 3, Act 1/2 new goals done silently, HOLD OUT open. → Task 3 test `migrate_v4_act3`.
- The WARDEN defeated during Act 1 — expected: counted, not ticked, ending lines not written until all else is done. → Task 3 test `warden_waits`.
- A night where only a dog went hungry, or only a culture starved — expected: not a closed night, streak resets, best kept. → Task 2 test `open_night_reasons`.
- An act whose goal rows do not fit one spread (Act 2 with 11 rows, all open, long how texts) — expected: continues on a second spread of the same act, nothing clipped. → Task 4 test `act2_overflow`.

---

### Task 1: Goals data file and loader

**Files:**
- Create: `resources/goals.json`
- Modify: `scripts/data/CampaignGoals.gd` (remove `ACTS`, `GOAL_SEE`, `GOALS`, `SIDE_GOALS` content; keep legacy id map/migration helpers)
- Modify: `scripts/data/StoryLog.gd` (remove `GOAL_ENTRIES`; the lines move into goals.json)
- Test: `test/zz_goals_data.gd`

**Interfaces:**
- Produces (static, in `CampaignGoals`): `acts() -> Array` (each `{"title": String, "opened_log": Array[{author,text}], "goals": Array}`), `all_goals() -> Array` (flattened, each goal dict gains `"act": int`), `goal_by_id(id: String) -> Dictionary`, `act_title(goal: Dictionary) -> String` (kept, now from data), `reward_text(goal)` (kept). Goal dict keys: `id, title, how, check, reward, see, log` and optional `last: bool`.
- `check` forms: `{"stat": String, "at_least": int}`, `{"locations": int}`, `{"place_type": String}`, `{"any": Array[check]}`.

- [ ] **Step 1: Write the failing test** `zz_goals_data.gd`: `acts().size() == 3`; act goal counts `[10, 11, 5]`; act titles `["SURVIVE THE FIRST WEEK", "GO QUIET", "BREAK THE WATCH"]`; ids unique; the 7 new ids present (`get_well`, `bed_flush`, `first_harvest`, `put_food_by`, `dig_room`, `quiet_week`, `hold_out`) and `records` in act 1 index (Act 2); `goal_by_id("warden").last == true` and it is the last goal of act 3; every reward `type` is in `GameState.STACKABLE_CRAFT_RESULT_SPECS` values' types or a known material; every goal has non-empty `log`; each act has non-empty `opened_log`; `get_well.check` is an `any` of `bark_tea_made` and `tank_medicine`, `quiet_week` = `closed_nights_best ≥ 3`, `hold_out` = `closed_nights_best ≥ 7`.
- [ ] **Step 2: Run it** — Expected: FAIL (`acts` not found).
- [ ] **Step 3: Write `resources/goals.json`**: the 19 existing goals copied with their exact `how`, `check`, `reward`, `see` (from `GOAL_SEE`) and `log` (from `StoryLog.GOAL_ENTRIES`, warden's two lines included), placed per the spec's list order; the 7 new goals with the spec's checks, the spec's suggested rewards and the spec's draft logbook lines; each act's `opened_log` from the spec's draft act lines (author ""). `"_note"` keys are allowed (ignored by the loader, as in `Balance.gd`).
- [ ] **Step 4: Implement the loader in `CampaignGoals.gd`** (load once from `res://resources/goals.json`, cache, drop `_`-prefixed keys, ints for whole numbers like `Balance._ints`); point every current user of `CampaignGoalsData.GOALS`, `.SIDE_GOALS`, `.GOAL_SEE`, `StoryLogData.GOAL_ENTRIES` at the new functions (GameState `update_campaign`, `get_campaign_view`, goal see-links at GameState:678-710).
- [ ] **Step 5: Run `zz_goals_data` and the existing suites** (`zz_rooms zz_jar zz_garden zz_engines zz_food1`) — Expected: all `FAILS: 0`.
- [ ] **Step 6: Commit** — `git commit -m "Goals data in resources/goals.json (26 goals, 3 acts, logbook lines, act opening lines)"`

### Task 2: New counters — bark tea and closed nights

**Files:**
- Modify: `scripts/core/GameState.gd` (`_resolve_steeping_night`, `launch_bot`, `launch_bot_to_location`, `_resolve_night`, `_resolve_tanks_night`, `_resolve_mushroom_beds_night`)
- Test: `test/zz_closed.gd`

**Interfaces:**
- Produces stats, **all in `campaign.stats`** (which the save normaliser already keeps): `bark_tea_made` (+n when n jars steep), `drone_launches` (+1 per successful launch), `closed_streak`, `closed_nights_best`, `day_start_trips`, `day_start_launches`.
- Rule: at the end of `_resolve_night()`, the night is closed when, since the previous night: `operator_trips` and `drone_launches` did not grow (compare with `stats.day_start_trips` / `stats.day_start_launches`; **a missing snapshot means the current counter**, so a migrated save's first night is judged fairly), nobody went hungry this night (operator or any dog), and no culture starved this night (a local flag set in the tank/bed starvation branches). Closed → `closed_streak += 1`, `closed_nights_best = max(best, streak)`; open → `closed_streak = 0`. Then both snapshots are set to the current counters.

- [ ] **Step 1: Write the failing test** `zz_closed.gd`: `save_reload_mid_streak` — with nonzero historical `operator_trips`/`drone_launches`, two closed nights, save (`save_programmed_cartridges`) and reload the run, one more quiet night → `closed_streak == 3`; three quiet fed nights → `closed_nights_best == 3`; then a night after `resolve_operator_scan()` → `closed_streak == 0`, best stays 3; `open_night_reasons`: a night where a dog had no food (dog added, only operator food) → open; a night where a tank culture starves → open; a launched drone day → open; a steeped jar → `bark_tea_made == 1`.
- [ ] **Step 2: Run it** — Expected: FAIL.
- [ ] **Step 3: Implement** the counters per the rule above.
- [ ] **Step 4: Run `zz_closed` and `zz_mould zz_food1 zz_bed zz_engines`** — Expected: all `FAILS: 0`.
- [ ] **Step 5: Commit** — `git commit -m "Counters for goals: bark tea made, drone launches, closed-night streaks"`

### Task 3: Campaign bookkeeping — acts in order, any order inside, migration

**Files:**
- Modify: `scripts/core/GameState.gd` (`_default_campaign`, campaign normalisation near `goals_version`, `_is_campaign_goal_done`, `update_campaign`, `get_campaign_view`, the goal see-links helpers, `CAMPAIGN_GOALS_VERSION` → 5)
- Modify: `scripts/data/CampaignGoals.gd` (`migrate_legacy_index` returns done ids)
- Test: `test/zz_goals_flow.gd`

**Interfaces:**
- Consumes: Task 1 `CampaignGoals.acts()/all_goals()/goal_by_id()`; Task 2 stats.
- Produces: `campaign["done"]: Array[String]` (tick order) and `campaign["act_logged"]: int` (highest act whose `opened_log` has been written; -1 before any), **both kept by `_normalize_campaign`**; `GameState.get_current_act() -> int` (first act with an undone non-`last` goal, or the act of a still-open `last` goal; **the last act's index when all are done — never past it**); `GameState.is_campaign_complete() -> bool`; `GameState.get_first_open_goal() -> Dictionary` (first undone goal of the current act in list order; the `last` goal only when nothing else is open; `{}` when all done); `get_campaign_view() -> {"acts": Array[{title, goals, done_count, total, opened}], "current_act": int, "done": Array, "first_open": Dictionary, "unread": bool, "done_unseen": int}` — acts beyond `current_act` are omitted entirely; `update_campaign() -> Array` (goals ticked this call, as today).
- Ticking algorithm (not determined by the signature): first, if `act_logged < current act`, write the opening lines of each act up to the current one and set `act_logged`; then loop { for each undone goal of the current act in list order: skip a `last` goal unless every other goal of every act is done; if its check holds → mark done, pay reward, write its `log` lines, count it }; if the act is now complete and a next act exists → write the next act's `opened_log`, set `act_logged`, move on and repeat; else stop }.
- Migration (saved `goals_version` < 5): keep a frozen `CampaignGoals.V4_GOAL_IDS` (the 18 v4 ids in v4 order, with their v4 acts: indexes 0-8 act 0, 9-13 act 1, 14-17 act 2). Run the existing v1/v2/v3 adjustments unchanged to get a v4 `goal_index`. Then: `done` = `V4_GOAL_IDS[0..goal_index)` + `side_done`; if `goal_index >= 18` the campaign was finished → mark **every** goal done (new ones included), no rewards, no lines; otherwise the save's act = v4 act of `V4_GOAL_IDS[goal_index]`, and every goal of earlier acts (new ones included) is marked done with no reward or line. Set `act_logged` to the save's act (finished: last act) so no opening line is written for acts the save already played.

- [ ] **Step 1: Write the failing test** `zz_goals_flow.gd` with: `any_order` (satisfy act-1 goal 9's check before goal 1's → both tick, `done` order follows the satisfaction order); `future_hidden` (in act 1, `get_campaign_view().acts.size() == 1`); `future_early` (bump `bed_flushes` during act 1 → not ticked; complete act 1 → `bed_flush` ticks in the same `update_campaign()` call); `tick_once_across_act_open` (call `update_campaign()` 3 times after act 1 completes → each goal's reward granted once, its log line present once in the story log); `warden_waits` (bump `defeated_warden` in act 1 → not done; finish all others → done last, warden lines written after `hold_out`'s); `any_check` (`get_well` ticks with only `tank_medicine` bumped, and separately with only `bark_tea_made`); `first_open` (NOW goal = first undone of the current act in list order); `migrate_v4_act2` and `migrate_v4_act3` (a campaign dict `{"goals_version": 4, "goal_index": 10}` / `{"goal_index": 15}` → current act 1 / 2, all earlier-act goals done incl. new ones, no extra rewards granted, **no new logbook lines**); `migrate_v1` and `migrate_v3` (one case each across an act boundary: v3 `goal_index` 8 is Act 2 → current act 1); `migrate_finished` (v4 `goal_index` 18 → `is_campaign_complete()`, no lines, no rewards, `get_current_act() == 2`); `save_reload` (done list and `act_logged` survive a save + reload, no act line written twice).
- [ ] **Step 2: Run it** — Expected: FAIL.
- [ ] **Step 3: Implement** the bookkeeping, ticking, view and migration per the Interfaces block; `workshop_main.gd`'s goal-done announcement keeps working unchanged (it consumes `update_campaign()`); also announce an opened act there with a floating "ACT n" banner (title from `CampaignGoals.acts()`).
- [ ] **Step 4: Run `zz_goals_flow`, `zz_goals_data`, `zz_closed` and the existing suites** — Expected: all `FAILS: 0`.
- [ ] **Step 5: Commit** — `git commit -m "Campaign: acts open in order, any order inside, hidden future acts, WARDEN last, v5 migration"`

### Task 4: Journal — one spread per opened act, NOW's first open goal

**Files:**
- Modify: `scripts/ui/JournalPages.gd` (`build_goals_page` → `build_goals_pages() -> Array`)
- Modify: `scripts/ui/JournalNav.gd` (goals section steps through its pages like the LOGBOOK; new field `goal_pick: String`)
- Modify: `scripts/ui/WorkshopOverlayRuntime.gd` (`_draw_journal_goals_page`, the NOW page's goal box, `apply_journal_hit` new action `"goal_pick"`)
- Modify: `scripts/workshop_main.gd:4230` and `scripts/ui/JournalView.gd:68` (append the array instead of one page)
- Test: `test/zz_goals_journal.gd` (headless) + in-game screenshot script

**Interfaces:**
- Consumes: Task 3 `get_campaign_view()`, `get_first_open_goal()`.
- Produces: GOALS pages, one per opened act (plus continuation pages when rows overflow), all with `subject_key = GameState.CAMPAIGN_PAGE_KEY`, `subject_kind = "goals"`, and `"act": int`, `"part": int`, `"parts": int`, `"spread": int` (0-based position among GOALS pages), `"rows": Array[goal]`. **Navigation carries the spread in `nav.sub`** (like the LOGBOOK's spread): `JournalNav` resolves GOALS pages by `(key, sub)`, steps `<`/`>` through spreads, records them in history so BACK returns to the spread you came from; the GOALS tab and NOW's ALL GOALS open the current act's first part (`sub` = its spread).
- Subject-page GOAL link (GameState goal see-links, around GameState.gd:678-710): the goal shown on a subject's page = the first open goal of the current act whose `see` contains that subject; clicking it opens that act's spread with `goal_pick` set to it.
- Layout: right page = act header `"ACT n · TITLE · done/total"` (+ `"· 2/2"` on a continuation) and rows: done goal = one ticked line (title); open goal = title + one wrapped line of `how`; each row a hit `{"action": "goal_pick", "arg": id}`. Left page = the picked goal (default: first open goal of that act, else its last done goal): title, full `how`, reward text, see-link chips (as the current left page draws them). Rows per part = as many as fit the right page height at the current fonts (computed in `build_goals_pages` from a fixed row height for done/open rows — the builder picks the constants in the drawing file's existing style).
- NOW: the goal box shows `get_first_open_goal()` (title, how, "ACT n" label) or the existing "Every goal is done." text.

- [ ] **Step 1: Write the failing test** `zz_goals_journal.gd`: `nav_spreads` — with acts 1 and 2 open, opening the GOALS tab lands on act 1's spread (current act index 1), `<` goes to act 0's spread, BACK returns to act 1's, ALL GOALS lands on the current act; act 1 open → `build_goals_pages().size() == 1`, page `act == 0`, rows = 10; complete act 1 → 2 act spreads (act 0 all ticked, act 1 rows 11); `act2_overflow` — with all 11 Act 2 goals open, every row appears on exactly one part and no part's rows exceed the computed capacity; `apply_journal_hit` with `{"action": "goal_pick", "arg": "first_harvest"}` sets `nav.goal_pick == "first_harvest"`.
- [ ] **Step 2: Run it** — Expected: FAIL.
- [ ] **Step 3: Implement** pages, navigation, drawing and NOW per the Interfaces block.
- [ ] **Step 4: Run `zz_goals_journal`, `zz_goals_flow`, the existing suites, and an in-game screenshot** of GOALS (act 1; acts 1+2 after completing act 1) and NOW — Expected: tests `FAILS: 0`; screenshots show the act header, ticked one-line rows, open rows with a how line, the picked goal on the left, no clipped text.
- [ ] **Step 5: Commit** — `git commit -m "Journal: GOALS shows one spread per opened act; NOW shows the first open goal"`

### Task 5: Web build and hand-off

- [ ] **Step 1:** Run every suite on the server (all `zz_*` above plus `zz_mould zz_ill zz_cake zz_bed zz_panel zz_tankwaste zz_studyorder`) — Expected: all `FAILS: 0`.
- [ ] **Step 2:** Export the web build (`--export-release "Web" build/web/index.html`) — Expected: exit 0; the local server at http://127.0.0.1:8765 serves it.
- [ ] **Step 3:** Show the owner the GOALS and NOW screenshots; do not merge until the owner says so.
