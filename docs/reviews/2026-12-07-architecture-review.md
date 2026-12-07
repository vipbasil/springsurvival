# Last Spring — architecture review (merged)

Date: 2026-12-07 · Reviewers: **Fable** and **Codex Astra**, independently and read-only, at commit `a632982` (branch `goals-acts`) · Merged by Claude.

Raw reports: [`2026-12-07-architecture-fable.md`](2026-12-07-architecture-fable.md) and [`2026-12-07-architecture-astra.md`](2026-12-07-architecture-astra.md).

The goal of this review is to make Last Spring supportable later: by its owner, by other developers, and by AI agents. Both reviewers read the code without running it. Performance points are inferences to profile, not measurements. Seven of the sharpest claims were checked against the code while merging; they are marked **(verified)**.

---

## 1. Verdict

**Maintainable today by someone who already knows it; expensive and risky to hand over.** Both reviewers say this almost word for word.

**What is good:**
- Tuning and content are increasingly data: `resources/balance.json`, `resources/goals.json`, `resources/instructions/*.json`.
- `Balance.gd` fails loudly on a missing path.
- The small rule helpers in `scripts/data/*Rules.gd` (leaks, encounters, tanks, engines, valley, machines) are clean and testable.
- The `##` doc comments in the code are current and useful.

**What makes it hard:**

| File | Lines | Functions |
|---|---:|---:|
| `scripts/core/GameState.gd` | 8,385 | 482 |
| `scripts/workshop_main.gd` | 5,075 | 249 |
| `scripts/ui/WorkshopArt.gd` | 2,334 | 129 |
| everything else (≈50 files) | ≈8,200 | |

The first two files hold **56% of all code** and are the most-changed files in the history: 74 and 63 of 146 commits.

### The three biggest risks (both reviewers agree)

1. **No tests or CI in the repository.** The headless test scripts live outside the repo and run on a remote server. A fresh checkout cannot prove anything works, and every feature touches the 480-function singleton.
2. **Saves are not safe.**
   - There is no version for the save file as a whole (only `campaign.goals_version`).
   - Writes truncate the file before writing.
   - A save that fails to parse silently loads defaults **(verified)**, and the next autosave can write that empty run over the damaged file.
3. **Game rules live in the table scene.** Recipe matching, process timers and some leak amounts are computed in `workshop_main.gd` from card rectangles. The state API trusts what the scene hands it **(verified)**. Rules can't be tested or reused without the UI, and leaving the table resets running processes.

---

## 2. How it fits together today

- **Startup:** `project.godot` starts `scenes/main/ArkDeployment.tscn` (choose an operator), which leads to `scenes/main/Main.tscn` (the table, `workshop_main.gd`), which opens `scenes/main/ProgrammingMain.tscn` (the bench, `main.gd` + `PunchMachine.gd`).
- **Autoloads:**
  - `GameState` owns almost everything.
  - `EventBus` is mostly a redraw trigger.
  - `InstructionLibrary` and `TapeDecoder` support tape programming.
  - `TapeExecutionSystem`, `AutomatonSystem` and `EnergySystem` belong to the old single-automaton prototype. The live drones run in `GameState._execute_instruction_on_state`.
- **State:** about 40 untyped `Array`/`Dictionary` fields on `GameState` (`GameState.gd:108-160`). Cards are plain dictionaries read with `.get("key", default)`, and getters return deep copies.
- **Data:**
  - `balance.json` → `Balance.gd` → `static var`s at class load.
  - `goals.json` → `CampaignGoals.gd`.
  - `recipes.json` and `enemy_loot.json` → loaded inside `GameState`.
  - `entities.json` → `ResearchSubjectCatalog.gd`.
  - Journal text for every subject is code (`ResearchDefinitions.gd`, 857 lines).
- **Time:** `workshop_main._process` (lines 640-724) scales delta and calls `GameState.advance_run_clock()`, which calls `_resolve_night()` once per crossed day. The night runs meals → tanks → beds → jars → mould → steeping → valley → gardens → illness → closed-night count → visitor, and returns lines and new cards for the scene to animate. Twelve `_tick_*` functions in the scene keep their own cooldowns (lines 108-130); drones step every 0.55 s through `tick_active_bots()`.
- **Drawing:** immediate mode. `workshop_main._draw()` repaints everything through static helpers in `WorkshopArt.gd` / `WorkshopOverlayRuntime.gd`. Cards are not nodes: a list of "visual card" dictionaries is rebuilt by `_get_table_visual_cards()`.
- **Saving:** one JSON per run in `user://runs/`, plus `user://ark_archive.json` (journal, logbook, fallen operators). `save_programmed_cartridges()` saves the whole game and is called from 76 places. `load_programmed_cartridges()` loads and migrates in one 185-line function.

---

## 3. Findings

**Who found it:** **F** = Fable, **A** = Astra, **F+A** = both.

### High

**H1. God objects (F+A).**
- **What `GameState.gd` does:** saves, runs, rooms, tapes, engines, the drone interpreter, equipment, storage, cages, crafting, study, combat, foraging, gardens, campaign, clock, night, valley, tanks, journal building and name generation.
- **`workshop_main.gd`:** has about 100 instance variables.
- **Longest functions:** `_complete_table_card_drag` (204 lines), `load_programmed_cartridges` (185), `resolve_enemy_fight` (165), `_execute_instruction_on_state` (151).
- **Failure scenario:** a change to tank feeding needs `_resolve_tanks_night`, `insert_card_into_tank`, the save normalisers and the scene tick, all thousands of lines apart. Someone extracts one operation and misses its implicit save, cache invalidation or signal. An AI agent can't hold the file in context and edits only one of the copies.

**H2. Crafting trusts the UI and can half-happen (A, verified).**
- **Where:** `workshop_main._build_blueprint_craft_state` (line 2099) validates the stack and builds the list of materials to take. `GameState.resolve_blueprint_craft` (≈line 3241) consumes that list entry by entry without re-checking the recipe.
- **Failure scenario:** a later entry fails after earlier ones were taken, so the ingredients are lost. Or an empty list from any other caller (a future shortcut, a test, an agent) produces the item for free.

**H3. Rules and timers in the scene (F+A).**
- **Where:**
  - `_parse_material_requirement` (`workshop_main.gd:2220`) holds its own map from recipe names to material types.
  - Craft, recovery, capture and taming progress live in scene variables and aren't saved.
  - Leak amounts are literals in `workshop_main.gd` (lines 835, 1163, 1179, 1328) and `WorkshopCombatRuntime.gd:5-13` **(verified)**, despite the balance rule.
  - The scene calls GameState private functions.
- **Failure scenarios:**
  - A material added to `recipes.json` but not to the scene's map makes its recipe silently never start.
  - Going to the bench and back resets every running craft.
  - The day clock catches up in a loop, while drone stepping takes at most one step per frame, so a long frame advances hunger further than drone work.

**H4. Saves: no version, no safety, migrations scattered (F+A, verified).**
- **No overall version:** the run and archive files have none. Compatibility depends on which keys are present and on about 20 `_normalize_saved_*` / `_migrate_*` functions (lines ≈6587-7110), plus fallback keys in `get_workshop_card_position`.
- **Duplicated cards:** cards are written three times, under `crafted_cards`, `structure_cards` and `mechanism_cards`. The run clock lives inside `campaign`.
- **Non-atomic writes:** `FileAccess.open(…, WRITE)` truncates before writing (lines 509, 537, 543, 4159), and run and archive are written separately.
- **Silent load failure:** `continue_run()` returns `true` whenever the file exists, even if parsing then fails. `load_programmed_cartridges()` returns early with defaults (lines 3998-4001) while `active_run_id` stays set, and the next autosave (including the focus-out save) writes the empty run over the file.
- **Incomplete reset (F):** `dog_cards`, `card_rooms` and `operator_room` aren't reset at the top of a load, so after an early return they keep the previous run's values.
- **Archive precedence (A):** the archive's journal overrides the run's copy, which is undocumented.

**H5. No tests and no CI in the repository (F+A).**
- **Where:** no `tests/`, no `.github/`.
- **Randomness:** 33 unseeded `randf`/`randi` calls. Only `ValleyRules.generate(seed, …)` uses its own RNG. The one test hook is `illness_roll_override`.
- **Failure scenario:** a migration or night-order regression reaches players because the scratchpad test wasn't available to the next developer.

### Medium

**M1. Content split between JSON and code (F+A).**
- **Display strings:** recipes use them (`"FIBER x2"`, `"result": "PAPER"`), and code turns names back into types through `_get_craft_result_spec` (an if-chain), `STACKABLE_CRAFT_RESULT_SPECS` and `_result_name_to_type`.
- **Constants in code:** `STUDY_RISKY_TYPES`, `FORAGE_TYPES`, `GARDEN_TOOLS` and the art mappings.
- **Cost:** adding one craftable machine means editing `recipes.json`, `entities.json`, `ResearchDefinitions.gd`, `_get_craft_result_spec`, a `WorkshopArt` texture function and sometimes the scene map.
- **Balance gaps (A):** `Balance.reload()` can't refresh values already copied into `static var`s, and nothing validates the whole schema at start.

**M2. Duplication (F).**
- seven `_find_*_card_index` and eight `forget_*_card` functions
- equip/unequip written three times (operator, drone, dog)
- two storage implementations (archive shelf, tool chest)
- eight `_place_generated_*_card` functions and eleven position stores in the scene
- six near-identical machine blocks in `_get_table_visual_cards`
- four JSON loaders
- about 80 per-texture static fields in `WorkshopArt.gd`

**M3. Dead and legacy code, confusing names (F+A).**
- **Identical copy:** `scripts/automaton/TapeDecoder.gd` is byte-identical to `scripts/data/TapeDecoder.gd` **(verified)**.
- **Stale copies:** `scripts/automaton/InstructionLibrary.gd` is a stale copy without SNS/YLD, and `scripts/components/WorldObject.gd` says it's a legacy duplicate.
- **Unused scenes:** `World.tscn`, `GridMap.tscn`, `Automaton.tscn`, `scenes/main.tscn` and the three `scenes/ui/*Panel.tscn` aren't used by the live game.
- **Old interpreter:** `TapeExecutionSystem` is reached only from the old `TapeEditorPanel` **(verified)**.
- **Dead functions:** two tank-candidate functions return `{}` unconditionally.
- **Names:** `save_programmed_cartridges()` saves the whole game. "Cartridge" and "tape", "bot" and "drone", "crafted", "structure" and "mechanism" overlap.
- **Failure scenario:** someone fixes the wrong interpreter and thinks the game changed.

**M4. Error handling (F+A).**
- **Where:** 13 `push_error`/`push_warning` calls in the project and no `assert`. A failed save open returns silently. Mutators return `{}` or `false` with no reason.
- **Failure scenario:** a missing recipe catalog is only a warning, and the game runs with no recipes.

**M5. Web performance hot spots (F+A; profile first).**
- **Per-frame copying:** ten of the twelve scene ticks call `_ensure_table_layout()`, which deep-copies every card list through `get_state_table_cards()`. Several then rebuild `_get_table_visual_cards()` (24 call sites). That's roughly 100+ list copies per frame.
- **Constant full saves:** every drone step that changes anything saves the whole game (every 0.55 s), and so does every card drop.
- **Journal rebuilds:** each save invalidates the journal cache, which costs "a few hundred milliseconds" to rebuild.
- **Predictions:** drone predictions simulate up to 64 steps per drone on every change.
- **Why it matters:** with Web threads off, all of this runs on the main thread.

**M6. Root documentation is stale (F+A).**
- **Outdated facts:** `GAME_ARCHITECTURE.md` and `README.md` (March) still give the save file as `user://programmed_cartridges.json` and list seven drone commands (no SNS/YLD). They say study uses a sample each attempt and call equipment missing.
- **Missing:** runs and the Ark, rooms, the valley, gardens, dogs, engines, the campaign, the day/night clock, `balance.json` and `goals.json`.
- **Other docs:** `CARD_UX.md` calls existing cards "future". `project_memory/refactor-plan.md` declares the split "complete".
- **Failure scenario:** an agent re-implements an existing feature or restores old behaviour.

**M7. Builds aren't reproducible (A).** There's a Web preset but no export script, no exact Godot/template pin, and no CI build. `.vscode/settings.json` points at a local Godot path.

### Low

**L1. Repo weight (F).**
- **`tmp/` is tracked:** 214 files, 42 MB **(verified)**.
- **Unused art:** about 65 of 162 files in `assets/cards` match no reference (`*_candidate*`, `*_ollama*`, `*_flat*`). With `export_filter="all_resources"` they ship in the 16 MB `.pck`. Some may be loaded by computed paths, so check before deleting.

**L2. Untyped cards (F).** A misspelled key silently returns the default.

---

## 4. Where the reviewers differ

| Topic | Fable | Astra | Merged recommendation |
|---|---|---|---|
| First fix | Safe saves (atomic write, `save_version`, refuse to overwrite a broken save): a few days, removes the worst risk. | Atomic crafting (validate, then commit). | **Both early, after the test runner.** The save fix protects players' progress; the crafting fix closes an open API hole. Both are small. |
| Dead code | Delete the prototype soon (after grepping). | Classify reachability first; some legacy parts still reference each other. | **Classify, then delete in one commit per group,** with the game launched after each. |
| Timers in the scene | Move process progress into a saved `processes` dictionary in GameState. | First write down the current pause/scene-transition timing contract, then decide what persists. | **Write the contract first, then move.** |
| Extraction order | Interpreter → campaign/clock → night → storage → equipment → journal → valley. | Crafting → saves → night → interpreter → session simulation → campaign/research → rendering. | **Saves and crafting first (risk), then night and interpreter (most complex, and most testable once extracted).** |

---

## 5. Roadmap (merged)

The pattern for every extraction:
1. Move a group of functions into a `RefCounted` class that receives the state it needs.
2. Keep the old `GameState` method as a one-line forwarder, so callers and saves don't change.
3. Make one commit per group, and run the tests after each.

Never change module boundaries, balance and the save format in the same step.

| # | Goal | Concrete change | Risk | Effort |
|---|---|---|---|---|
| 0 | **Safety net** | Move the existing `zz_*.gd` tests into `tests/` with a runner (`tests/run_all.gd`, exits non-zero). Add a settable save root so tests never touch real saves. Inject one seeded `RandomNumberGenerator` in place of the 33 global calls. Add CI: a pinned Godot 4.6 on Linux running `--import`, the tests and the Web export. | Low | M |
| 1 | **Safe saves** | Add `SaveStore.gd`: `read()` returns `{ok, data, error}`, and `write()` writes `.tmp`, renames, and keeps one `.bak`. Add `"save_version"` (missing means 1). A save that fails to parse is shown as damaged and never overwritten. Reset all state at the top of a load. | Low | S |
| 2 | **Atomic crafting** | Add `CraftingRules.plan(recipe, stack, inventory)` → plan or reason, and `commit(plan)`. The state re-checks the recipe itself; nothing is consumed unless everything is available. | Medium | M |
| 3 | **Migrations in one place** | Add `SaveMigrations.gd` with ordered `vN → vN+1` functions on the raw dictionary, run before normalising. Move the existing `_migrate_*` code there one function at a time. Then stop writing the duplicate card keys. Each change gets a fixture save in `tests/fixtures/saves/`. | Medium | M |
| 4 | **Save less, copy less** | Replace the 76 direct saves with `mark_dirty()` and one flush per second (plus night, scene change, focus-out and close). Build the visual cards once per frame and pass them to the ticks. Give the journal cache its own dirty flag. | Medium | S–M |
| 5 | **Remove the prototype** | Classify, then delete: the duplicate `scripts/automaton/` files, `WorldObject.gd`, the unused scenes and panels, the three prototype autoloads and the `automaton_*` fields. Stop tracking `tmp/` and the unused art candidates. | Low | S |
| 6 | **Extract the night** | `NightResolver.resolve(state, rules, rng) -> NightResult`, keeping the exact current order and moving one night subsystem per change. | High | M–L |
| 7 | **Extract the drone interpreter** | `DroneInterpreter.step()` from `_execute_instruction_on_state`, reused for live play and predictions, with an assertion that predictions change nothing. | High | L |
| 8 | **Rules out of the scene** | The scene builds a neutral stack (`{kind, type, quantity, id}`) from rectangles, and the rules decide. Leak amounts go to `balance.json`. Process progress goes into a saved `processes` dictionary, following the timing contract written first. | Medium-High | L |
| 9 | **Structured content** | Recipes get `{type, quantity}` parts and a result `kind`/`type`, with the string parser kept as a fallback until all recipes are converted. Result specs and journal text move to data. One `JsonFile` loader with schema checks. | Medium | M |
| 10 | **Smaller pieces** | One `CardStore` (find/add/remove/all) replaces the `_find_*`, `forget_*` and `_place_generated_*` families. Then extract campaign/clock, storage/cages, equipment, journal model and valley from GameState. Split `workshop_main.gd` into drag-and-drop, processes, journal modal and effects. | Medium | L |

Steps **0-5 are about one to two weeks** and remove most of the risk of losing a player's progress or breaking the game unnoticed. Steps 6-10 shouldn't start until the tests cover crafting, saves and a full night.

---

## 6. Testing strategy (merged)

- **Where:** plain headless scripts in `tests/`. The ones written during development (`zz_goals_*`, `zz_closed`, `zz_rooms`, `zz_jar`, `zz_garden`, `zz_mould`, `zz_ill`, `zz_engines`, `zz_food1`, …) move in first, renamed `test_*.gd`.
- **Runner:** `tests/run_all.gd` extends `SceneTree`, loads each test file at run time, prints a summary and exits non-zero on any failure.
- **Run locally and in CI:**
  ```sh
  godot --headless --path . --import
  godot --headless --path . --script res://tests/run_all.gd
  godot --headless --path . --export-release Web build/web/index.html   # smoke test
  ```
- **Isolation:** a settable save root (a temporary directory) and an injected seeded RNG, so tests never touch personal saves and fights, loot and visitors are repeatable.
- **CI:** GitHub Actions on Linux with an exactly pinned Godot 4.6 and matching export templates. It keeps the logs, fails on any script error, and publishes the Web build as an artifact.
- **First tests, in order:**
  1. **Data validation:** recipe parts and results resolve to known types, goal checks name real stats, every `Balance` path used in code exists, and ids are unique.
  2. **Saves:** round trip (save → load → deep-equal), fixture saves from older versions that must load, a corrupt save that must not be overwritten, and archive precedence.
  3. **Crafting:** missing or extra ingredients, a later entry failing, and nothing changing on failure.
  4. **Night:** fed, hungry, a starving culture, illness, several nights crossed at once, death.
  5. **Drone interpreter:** every opcode including SNS and YLD, power running out, jumps, and predictions changing nothing.
  6. **Campaign:** goal order and v1-v5 migration (already written).
  7. **Scenes:** deployment → table → bench → table, with pause, journal, storage and rooms (partly written as screenshot scripts).

---

## 7. Conventions to adopt

- **Boundaries:**
  - `scripts/core` holds state and saving.
  - `scripts/rules` holds pure logic with no autoload access, taking explicit inputs and returning results.
  - `scripts/ui` only draws and handles input.
  - Soft limits are about 800 lines per file and 60 per function.
- **Calls and signals:**
  - The UI calls public GameState commands that return `{ok, code/reason, …}`. Nothing calls `_private` functions from outside, and there are no gameplay numbers in `scripts/ui`.
  - Rules tell the UI about committed outcomes through specific signals, emitted after the whole change. These replace the catch-all `outside_world_changed` (49 emits) as systems are extracted.
- **Ownership:** each state collection has one owner, changes go through its commands, and reads go through snapshots.
- **Data:**
  - Every JSON file has a top-level `version` and is validated at load.
  - Ids are stable `snake_case` types. Display names are derived from them, never parsed back.
  - Gameplay numbers live only in data (`balance.json`, `goals.json`), the owner's standing rule.
- **Saves:** any change to a saved key bumps `save_version` and adds one migration function and one fixture save. Run and archive keep their own versions.
- **Docs:**
  - Keep the `##` doc comments.
  - Replace `GAME_ARCHITECTURE.md` with a short, current one: the module map, the save format, the night order, archive precedence, and how to add a recipe, a card type and a goal.
  - Mark design notes as "implemented" or "intended", and move old notes to `docs/history/`.

---

## 8. Quick wins (each under a day)

1. **Atomic saves:** write to a temporary file and keep a `.bak`. Refuse to overwrite a save that failed to parse (`continue_run` must report failure).
2. **`save_version`** in run and archive files.
3. **Reset on load:** `dog_cards`, `card_rooms` and `operator_room` at the top of `load_programmed_cartridges`.
4. **Visual-card cache:** build `_get_table_visual_cards()` once per frame and invalidate it when anything changes.
5. **Remove duplicates:** `scripts/automaton/TapeDecoder.gd`, the stale `InstructionLibrary.gd` and `WorldObject.gd` (after a grep).
6. **Repo weight:** untrack `tmp/` (42 MB) and move unused art candidates out of `assets/cards`.
7. **Leak literals:** move the remaining ones from `workshop_main.gd` and `WorkshopCombatRuntime.gd` into `balance.json`.
8. **Tests in the repo:** commit the external tests into `tests/` with a one-line run command in the README.
9. **Root docs:** fix the save path, command list, study behaviour and equipment status in `README.md` and `GAME_ARCHITECTURE.md`, and mark `refactor-plan.md` as superseded.
10. **Data checks:** one `JsonFile.read_dict()` helper for the four loaders, plus a check for duplicate ids and unresolved recipe references.
11. **Counters:** lightweight counts of saves, visual-card rebuilds and prediction steps, to profile the Web build before optimising.

---

## Checked while merging

| Claim | Result |
|---|---|
| `tmp/` tracked in git | 214 files, 42 MB |
| `continue_run()` succeeds even if the save fails to parse | `return true` after `load_programmed_cartridges()`, which returns early on a parse failure |
| Saves open the target file directly for writing | `FileAccess.open(…, WRITE)` at lines 509, 537, 543, 4159 |
| Crafting consumes the scene's list without re-checking the recipe | loop over `material_consumptions`, each `_consume_material_quantity`, then the result is made |
| Duplicate tape decoder | `scripts/automaton/TapeDecoder.gd` and `scripts/data/TapeDecoder.gd` are identical |
| `TapeExecutionSystem` only used by the old panel | only `scripts/ui/TapeEditorPanel.gd` references it |
| Leak amounts hard-coded in UI code | `WorkshopCombatRuntime.gd:5-13` (noise 8, heat 2, trace 1) |
