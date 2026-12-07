# Last Spring: architecture and maintainability review (Fable)

Raw report from Fable, 2026-12-07, read at commit `a632982` (goals-acts). Static reading only: nothing was run, so the performance findings are inferences, not measurements. The merged report is `2026-12-07-architecture-review.md` in this folder.

## 1. Summary verdict

The game is maintainable today only by someone who already holds `GameState.gd` and `workshop_main.gd` in their head. Tuning is in good shape: `resources/balance.json` and `resources/goals.json` are real data, `Balance.gd` fails loudly on a missing path, and the small rule helpers in `scripts/data/` are clean. But two files hold 56% of the code (13,460 of 24,026 lines) and are the most-changed files in history (74 and 63 of 146 commits). Nothing in the repo checks that a change did not break something.

The three biggest risks:

1. **No tests or CI in the repo, on a 480-function singleton that every feature touches.** A regression is only found by playing, or by scripts that live in a session scratchpad.
2. **Saves have no version and no failure handling.** There is no top-level save version (only `campaign.goals_version`), writes are not atomic, and a save that fails to parse is silently treated as an empty run that the next autosave writes back over the file.
3. **Game rules live in the table scene.** Recipe matching, process timers and shelter-leak amounts are computed in `workshop_main.gd` from card rectangles, so rules cannot be tested or reused without the UI.

## 2. Architecture as it is

**Autoloads** (`project.godot`): `EventBus`, `GameState`, `TapeExecutionSystem`, `AutomatonSystem`, `EnergySystem`, `InstructionLibrary`, `TapeDecoder`. Only the first two matter to the live game; the three "systems" serve the old single-automaton prototype.

**Scenes.** `ArkDeployment.tscn` (run select) leads to `Main.tscn` (the table, `workshop_main.gd`), which opens `ProgrammingMain.tscn` (`main.gd` + `PunchMachine.gd`) for the bench. `World.tscn`, `GridMap.tscn`, `Automaton.tscn`, the three `scenes/ui/*Panel.tscn` and `scenes/main.tscn` are not referenced by any live scene.

**State.** `GameState.gd:108-160` holds about 40 untyped `Array`/`Dictionary` fields: card lists, `bot_loadouts`, `operator_state`, `campaign`, `workshop_layout`, `card_rooms`. Cards are plain dictionaries read with `.get("key", default)`. Getters return deep copies (`get_location_cards()` etc., lines 1861-1900).

**Rules.** Most are GameState methods. Pure helpers were extracted into `scripts/data/*Rules.gd` (leaks, encounters, tanks, engines, valley, machines) and are called from GameState.

**Data.** `balance.json` is read through `Balance.gd` into `static var`s at class load. `goals.json` is read by `CampaignGoals.gd`. `recipes.json` and `enemy_loot.json` are loaded by GameState (`_load_recipe_catalog`, line 7139). `entities.json` is read by `ResearchSubjectCatalog.gd`. Journal text for every subject is code, in `ResearchDefinitions.gd` (857 lines).

**Save/load.** There is one JSON file per run in `user://runs/`, plus `user://ark_archive.json` for the journal, logbook, fallen operators and Ark layout. `save_programmed_cartridges()` (line 4152) writes the whole state and has 76 call sites inside GameState. `load_programmed_cartridges()` (lines 3967-4151) loads and migrates in one 185-line function.

**Time and the night cycle.** `workshop_main._process` (lines 640-724) scales delta and calls `GameState.advance_run_clock`. That calls `_resolve_night()` (line 5444): meals, tanks, beds, jars, mould, steeping, valley regrowth, gardens, illness, visitor. It returns `lines` and `new_cards`, which the scene animates in `_announce_night`. The scene then runs twelve `_tick_*` functions holding its own cooldown variables (lines 108-130), then steps the drones every 0.55 s through `GameState.tick_active_bots()`.

**Rendering.** Immediate-mode: `workshop_main._draw()` (line 2363) repaints the table through static functions in `WorkshopArt.gd` and `WorkshopOverlayRuntime.gd`. Cards are not nodes; the scene rebuilds a list of "visual card" dictionaries with `_get_table_visual_cards()` (line 4665).

**Signals.** `EventBus` is mostly a redraw trigger: in `workshop_main._ready`, 11 signals connect to `_refresh_labels` or similar. The scene reads state by calling GameState directly: 209 call sites in `workshop_main.gd`, and 127 distinct members across it and `scripts/ui/`.

## 3. Findings

### High

**F1. God objects.** `GameState.gd` (8,385 lines, 482 functions) covers saves, runs, rooms, tapes, engines, drones and the tape interpreter, equipment, storage, cages, crafting, study, combat, foraging, gardens, campaign, clock, night, valley, tanks, journal building and name generation. `workshop_main.gd` (5,075 lines) has about 100 instance variables. Longest functions: `load_programmed_cartridges` (185), `resolve_enemy_fight` (165), `_execute_instruction_on_state` (151), `_complete_table_card_drag` (204, line 2957). A change to tank feeding means reading `_resolve_tanks_night`, `insert_card_into_tank`, `_normalize_saved_storage_entries` and the UI tick, thousands of lines apart; an AI agent cannot fit the file in context and will edit one of the copies.

**F2. Rules in the UI.** `_build_blueprint_craft_state` (`workshop_main.gd:2099`) decides whether a recipe can run; `_parse_material_requirement` (line 2220) holds a hard-coded map from recipe names to material types. Leak amounts are literals in the scene (`workshop_main.gd:835`, `1163`, `1179`, `1328`; `WorkshopCombatRuntime.gd:7`). Process progress lives in scene variables and is not saved. The scene calls GameState privates (`_get_research_subject_key`, `_get_named_subject_key`). Failure: a material added to `recipes.json` parses nowhere because the scene map was not updated, and the recipe silently never starts; leaving for the bench resets every running craft.

**F3. Save format and migrations.** No top-level save version; legacy handling is spread over about 20 `_normalize_saved_*` / `_migrate_*` functions (lines 6587-7110) plus key fallbacks in `get_workshop_card_position` (line 928). The save writes the same cards under `crafted_cards`, `structure_cards`, `mechanism_cards` (lines 4180-4182). The run clock and day live inside `campaign` (line 5222). `FileAccess.open(WRITE)` truncates before writing (line 4159). On a parse failure `load_programmed_cartridges` returns with defaults (lines 3998-4001) while `active_run_id` stays set; the next autosave (including the focus-out save in `_notification`, line 416) overwrites the damaged file with an empty run. `dog_cards`, `card_rooms` and `operator_room` are not reset at the top of the load, so on early-return paths they keep the previous run's values.

**F4. No tests, no CI.** No `tests/`, no `.github/`. The one test hook is `illness_roll_override` (line 5333). 33 unseeded `randf`/`randi` call sites; only `ValleyRules.gd:37` uses its own `RandomNumberGenerator`.

### Medium

**F5. Content split between JSON and code.** Recipe JSON uses display strings (`"FIBER x2"`, `"result": "PAPER"`); code turns names back into types (`_get_craft_result_spec` line 7597, `STACKABLE_CRAFT_RESULT_SPECS` line 164, `_result_name_to_type`). Study risk tables (`STUDY_RISKY_TYPES` line 3353), `FORAGE_TYPES`, `GARDEN_TOOLS` are code constants. Adding one craftable mechanism touches `recipes.json`, `entities.json`, `ResearchDefinitions.gd`, `_get_craft_result_spec`, a `WorkshopArt` texture function and possibly the scene map.

**F6. Duplication.** Seven `_find_*_card_index` functions and eight `forget_*_card`; equip/unequip three times (operator, bot, dog, lines 2377-2508); `_store_card_in_archive_shelf` (117 lines) vs `_store_card_in_tool_chest` (line 6979); eight `_place_generated_*_card` and eleven `_table_*_positions` stores in the scene; six near-identical machine blocks in `_get_table_visual_cards`; JSON loading written four times; about 80 `static var _xxx_art` texture fields in `WorkshopArt.gd` with per-type lookup functions.

**F7. Dead and legacy code, misleading names.** `scripts/automaton/TapeDecoder.gd` is byte-identical to `scripts/data/TapeDecoder.gd`; `scripts/automaton/InstructionLibrary.gd` is a stale copy without `SNS`/`YLD`; `scripts/components/WorldObject.gd` says it is a legacy duplicate; `scripts/automaton.gd`, `scripts/grid.gd`, `scripts/world/`, `scripts/automata/`, `scripts/components/`, the three system autoloads and the `automaton_*` fields belong to the old prototype (verify `ProgrammingMain`/`PunchMachine` use before deleting). `TapeExecutionSystem` is a second interpreter beside `_execute_instruction_on_state`. `save_programmed_cartridges` saves the whole game; "cartridge", "tape", "bot", "drone", "crafted", "structure", "mechanism" overlap.

**F8. Error handling.** 13 `push_error`/`push_warning` calls in the project, no `assert`. Save open failures return silently (lines 4159, 510). Mutators return `{}` or `false` without a reason. A missing recipe catalog is only a warning; the game runs with no recipes.

**F9. Performance on the web build.** Ten of the twelve `_tick_*` functions call `_ensure_table_layout(rect)`, which calls `_sync_state_table_card_positions` for 8 card kinds, each through `GameState.get_state_table_cards(kind)` (deep copy); several ticks then call `_get_table_visual_cards` (24 call sites), repeating it: roughly 100+ deep copies of card lists per frame. Every drone step that changes anything does a synchronous full save every 0.55 s (`tick_active_bots`, line 1751), as does every card drop (`set_workshop_card_position`, line 1030). Each save runs `note_held_subjects()` and invalidates the journal cache, whose rebuild the code puts at "a few hundred milliseconds" (line 1984). `load_svg_texture` reads the file every call; only some callers cache.

**F10. Documentation drift.** `GAME_ARCHITECTURE.md` and `README.md` (March) still give the save file as `user://programmed_cartridges.json` (lines 140, 257), list seven shared commands (no `SNS`/`YLD`), and omit runs and the Ark, rooms, the valley, gardens, dogs, engines, the campaign, the day/night clock, `balance.json`, `goals.json`. `project_memory/refactor-plan.md` declares the split "complete". In-code doc comments are good and current.

### Low

**F11. Build and repo hygiene.** One Web preset; no export script, no pinned Godot version beyond "4.6". `.vscode/settings.json` points at a local `/Applications/Godot 2.app`. `tmp/` is tracked (214 files, 42 MB). About 65 of 162 files in `assets/cards` match no reference (`*_candidate*`, `*_ollama*`, `*_flat*`); with `export_filter="all_resources"` they ship in the 16 MB `.pck` (some may be loaded by built-up paths: check before deleting).

**F12. Typing.** Cards are untyped dictionaries; a mistyped key returns the default silently.

## 4. Refactoring roadmap

Pattern for every extraction: move functions to a `RefCounted` class that receives the state it needs, keep the old GameState method as a one-line forwarder, do not change save keys, one commit per moved group, run the tests after each.

| # | Goal | Change | Risk | Effort |
|---|---|---|---|---|
| 0 | Safety net | Tests and CI in the repo (section 5). Inject one `RandomNumberGenerator` into GameState and replace the 33 global calls. | Low | M |
| 1 | Safe saves | `scripts/core/SaveStore.gd`: `read(path)` returns `{ok, data, error}`; `write(path, data)` writes `.tmp` then renames, keeping one `.bak`. Add `"save_version"` (absent = 1). On a read failure, refuse to load and show the run as damaged. | Low | S |
| 2 | Migrations in one place | `scripts/core/SaveMigrations.gd`: ordered `vN -> vN+1` functions on the raw dictionary before normalising; move existing `_migrate_*` and legacy-key code there one at a time; then stop writing `crafted_cards` and `structure_cards`. | Medium | M |
| 3 | Save less often | Replace the 76 direct saves with `mark_dirty()` and one flush per second, plus night, scene change, focus-out and close. Give the journal cache its own dirty flag. | Medium | S |
| 4 | Delete the prototype | Remove the dead scenes, duplicate scripts, unused autoloads and `automaton_*` fields after grepping each. | Low | S |
| 5 | Extract leaf systems | In order: `DroneInterpreter` (4491-4930), `Campaign` + `RunClock` (4934-5260), `NightResolver` (5266-5730), `Storage` + `Cages` (2509-3045, 6883-7065), `Equipment` (2356-2508, 7973-8108), `JournalModel` (1981-2215, 7171-7500), `Valley` (5893-6260). | Medium | L |
| 6 | One card store | `CardStore` with `find(kind, id)`, `remove`, `add`, `all(kind)`; collapses the `_find_*`, `forget_*`, `_place_generated_*` families. | Medium | M |
| 7 | Rules out of the scene | `CraftingRules.match(recipe, stack)` (stack = list of `{kind, type, quantity, id}`); the scene only builds the stack from rectangles. Leak amounts to `balance.json`. Process progress into a saved GameState `processes` dictionary. | Medium-High | L |
| 8 | Structured recipes | `{type, quantity}` parts and a result `kind`/`type` in `recipes.json`; keep the string parser as fallback until converted; move result specs and journal text to data. | Medium | M |
| 9 | Split the scene | Build visual cards once per frame and pass the list to the ticks (fixes most of F9); then split `workshop_main.gd` into drag/drop, processes, journal modal, effects. | Medium | L |

Steps 0-4 are a few days in total and remove most of the risk of losing a player's save. Steps 7 and 9 should not start before tests cover crafting and a full night.

## 5. Testing strategy

Plain headless scripts in `tests/` (move the existing `zz_*.gd` in first). Runner `tests/run_all.gd` extends `SceneTree`, loads each `tests/test_*.gd`, exits non-zero on failure: `godot --headless --path . -s tests/run_all.gd` (a `-s` script must not name autoloads in its own code; load test files at run time). GUT is an alternative. GameState needs a settable save root (variable instead of the `RUNS_DIR` constant) and the injected RNG seed. CI: GitHub Actions on Linux with a pinned Godot 4.6: `--headless --import`, tests, then the Web export as a smoke test.

First tests: data validation (recipe parts/results resolve, goal checks name known stats, every `Balance` path used exists); save round trip + fixture saves from older versions (`tests/fixtures/saves/`); a corrupt save is not overwritten; `_resolve_night` (fed, hungry, a starving tank); tape interpreter (every opcode incl. `SNS`, `YLD`); campaign (goal order, v1-v5 migration); fight and craft with a fixed seed.

## 6. Conventions

- `scripts/core` = state and saving, `scripts/rules` = pure logic with no autoload access, `scripts/ui` = drawing and input only. Soft limit 800 lines per file, 60 per function.
- UI → rules: direct calls to public GameState methods returning `{ok, reason, ...}`; no `_private` calls from outside; no gameplay numbers in `scripts/ui`.
- Rules → UI: signals only; replace the catch-all `outside_world_changed` (49 emits) with specific ones as systems are extracted.
- Every JSON file has a top-level `version`, validated at load with `push_error`. Ids are `snake_case` types; display names derived, never parsed.
- Any change to a saved key bumps `save_version`, adds one migration and one fixture save.
- Keep the `##` doc comments; replace the root architecture doc with a short current one (module map, save format, how to add a recipe, a card type, a goal); move old design notes to `docs/history/`.

## 7. Quick wins

1. Atomic write with `.bak`, and refusal to overwrite a save that failed to parse.
2. `save_version` in the save file.
3. Reset `dog_cards`, `card_rooms` and `operator_room` at the top of `load_programmed_cartridges`.
4. Cache `_get_table_visual_cards` per frame (key on `Engine.get_process_frames()`, invalidate on mutation).
5. Delete the duplicate `scripts/automaton/` files and `scripts/components/WorldObject.gd`.
6. Move `tmp/` out of git and the unused art candidates out of `assets/cards`.
7. Move the nine leak literals from the scene into `balance.json`.
8. Commit the external `zz_*.gd` tests into `tests/` with a one-line run command in the README.
9. Fix the save path and command list in `README.md` and `GAME_ARCHITECTURE.md`; mark `refactor-plan.md` as superseded.
10. One `JsonFile.read_dict(path)` helper used by the four loaders.
