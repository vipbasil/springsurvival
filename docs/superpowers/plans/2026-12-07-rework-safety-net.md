# Rework phase 1: safety net and safe saves — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Tests and CI live in the repository and never touch real saves; saves are versioned, written atomically with a backup, and a save that fails to load is never overwritten; randomness is seedable for tests.

**Architecture:** Roadmap steps 0 and 1 of `docs/reviews/2026-12-07-architecture-review.md` (issue #23). A small `SaveStore` owns JSON file reads/writes; `GameState` keeps its public save/load functions and calls it. A save root that tests can redirect replaces the hard-coded `user://` paths. Tests stay plain headless SceneTree scripts, one Godot process per test file, run by one shell script locally, on the test server and in GitHub Actions.

**Tech Stack:** Godot 4.6.1 (headless), GDScript, POSIX shell, GitHub Actions (ubuntu-latest).

**Spec:** `docs/reviews/2026-12-07-architecture-review.md` (sections 5 roadmap steps 0-1, 6 testing strategy, 8 quick wins 1-3, 8).

## Global Constraints

- No change to what a save contains except the new top-level `save_version` (run) and `archive_version` (archive); every existing key keeps its name and meaning.
- A save from before this change (no `save_version`) loads exactly as today (treated as version 1).
- Tests must never read or write the player's real saves.
- No gameplay or balance change. Every existing test keeps passing.
- Web build keeps working (user:// on the web is IndexedDB; only `FileAccess`/`DirAccess` calls already used by the game may be relied on, plus `DirAccess.rename_absolute`/`copy_absolute`).
- Branch `rework-safety-net`; one commit per task; merge only when the owner says so.

## Plan review (Astra + Fable, 2026-12-07) — folded in, binding for the builder

1. **Archive guard.** `archive_damaged` like `run_damaged`: when `ark_archive.json` and its `.bak` both fail, the bad file is moved aside to `ark_archive.damaged_<stamp>.json` (kept, never deleted) before the archive is written again, and a log line says so. A test covers it.
2. **Damage flags.** `continue_run` failure sets `active_run_id = ""`. `run_damaged` is cleared at the top of every `load_programmed_cartridges` and in `deploy_new_run`. Test: damaged A → deploy B → B saves and continues.
3. **Isolation.** `tests/run.sh` creates an absolute temp folder (`mktemp -d`) per test and passes it as `LASTSPRING_SAVE_ROOT` (absolute path, ending in `/`); every test file starts by failing immediately if `GameState.SAVE_ROOT == "user://"`. The runner never deletes anything under the real `user://`.
4. **Backup rotation.** `SaveStore.write(path, data, rotate_backup: bool = false)`: the current main file is copied to `.bak` only when `rotate_backup` is true **and** the main file parses as a JSON object. GameState rotates once per successful load or deploy (first save after it), not on every save. No re-read after writing: check `FileAccess.get_error()` and that the file length equals the written length.
5. **Missing main, backup present.** `SaveStore.read()` falls back to `.bak` when the main file is missing too. `continue_run` and `get_saved_runs` treat a run with only a `.bak` as present. `get_saved_runs` returns damaged runs with `"status": "damaged"` instead of hiding them (the Ark card shows DAMAGED; continuing it gives "Deployment failed."). `shred_run` and `wipe_ark_archive` move `.bak`/`.tmp` siblings with the main file.
6. **Write failures propagate.** `_migrate_legacy_save` renames the legacy file only after its writes succeed; `deploy_new_run` returns "" if the first save fails.
7. **Runner.** Portable per-test time limit (background process + kill after 180 s); a missing `FAILS:` line counts as a failure.
8. **RNG test.** Compare what is deterministic (valley site types/positions, visitor types, loot types) — never ids built from the clock; seeded scenarios use different operator profiles so run files do not collide within one second.
9. **CI.** `mkdir -p build/web` before the export.

## Review Focus

- An interrupted write (crash between writing the temp file and replacing the save) — expected: the previous save (or its `.bak`) still loads. → Task 2 test `interrupted_write_keeps_old_save`.
- A save file that is valid JSON but not an object (e.g. `[]` or `"x"`) — expected: treated as damaged, never overwritten. → Task 2 test `non_object_save_is_damaged`.
- A damaged main save with a good `.bak` — expected: the `.bak` loads, with a log message, and the next save writes a fresh main file. → Task 2 test `bak_recovers`.
- Switching from one run to another in the same session — expected: no dogs, rooms or operator room carried over. → Task 2 test `no_state_leaks_between_runs`.
- A test run while the developer also plays — expected: test saves go only under the test root. → Task 1 test `test_root_isolated`.

---

### Task 1: Tests in the repository, isolated save root, one runner

**Files:**
- Create: `tests/` (move the session tests in, renamed `test_<name>.gd`: goals_data, goals_flow, goals_journal, goals_fix, closed, rooms, jar, garden, mould, ill, cake, food1, bed, panel, tankwaste, studyorder, engines, jr→journal_study, journalcheck, bubble/journalclick/feedrepro4 → `tests/visual/` (need a display, not run by default))
- Create: `tests/run.sh` (runner), `tests/README.md` (how to run)
- Modify: `scripts/core/GameState.gd:28-33` (save paths derive from a root), `export_presets.cfg` (exclude `tests/*`), `README.md` (one-line test command)
- Test: `tests/test_save_root.gd`

**Interfaces:**
- Produces: `GameState.SAVE_ROOT: String` (static var; `OS.get_environment("LASTSPRING_SAVE_ROOT")` when set, else `"user://"`), and `RUNS_DIR`, `RUN_BACKUP_DIR`, `ARK_ARCHIVE_PATH`, `LEGACY_SAVE_PATH`, `ARCHIVE_BACKUP_DIR` become static vars built from it (same values as today when unset).
- `tests/run.sh [names...]`: runs each `tests/test_*.gd` (or the named ones) in its own `godot --headless --path . --script res://tests/<file>`, with `LASTSPRING_SAVE_ROOT=user://test_saves/` and that folder removed before each test; prints one line per test (`name: FAILS: n` or the first script error); exits 1 if any test failed or errored. `GODOT` env var selects the binary (default `godot`).
- Test scripts keep their current shape (`extends SceneTree`, `check()`, `print("FAILS: %d")`, `quit()`); the runner reads the `FAILS:` line. Each test file still prints exactly one `FAILS:` line.

- [ ] **Step 1: Write the failing test** `tests/test_save_root.gd`: with `LASTSPRING_SAVE_ROOT` set by the runner, `GameState.RUNS_DIR.begins_with(GameState.SAVE_ROOT)` and `GameState.SAVE_ROOT == "user://test_saves/"`; `deploy_new_run("vega")` writes its file under `user://test_saves/runs/` and nothing new appears in `user://runs/` (compare file lists before/after).
- [ ] **Step 2: Run it** via `tests/run.sh test_save_root` — Expected: FAIL (`SAVE_ROOT` missing).
- [ ] **Step 3: Implement** the save root and the runner; move the tests in (fix their `res://zz_*` assumptions; scripts that referenced scratchpad paths use `res://tests/...`).
- [ ] **Step 4: Run `tests/run.sh`** (all) locally with the Mac Godot and on the test server — Expected: every test `FAILS: 0`, exit 0.
- [ ] **Step 5: Commit** — `git commit -m "Tests in the repository: tests/run.sh, isolated save root (LASTSPRING_SAVE_ROOT)"`

### Task 2: SaveStore — versioned, atomic, never overwrite a damaged save

**Files:**
- Create: `scripts/core/SaveStore.gd`
- Modify: `scripts/core/GameState.gd` (`_read_json_file`, `_save_ark_archive`, `_load_ark_archive`, `save_programmed_cartridges`, `load_programmed_cartridges`, `continue_run`, `deploy_new_run`)
- Test: `tests/test_saves.gd`

**Interfaces:**
- Produces (static, `SaveStore`): `read(path: String) -> Dictionary` = `{"ok": bool, "data": Dictionary, "error": String, "from_backup": bool}` — reads `path`; if missing → `ok false, error "missing"`; if unreadable/not a JSON object → tries `path + ".bak"`; returns its data with `from_backup true`, else `ok false, error "damaged"`. `write(path: String, data: Dictionary) -> Dictionary` = `{"ok": bool, "error": String}` — writes `path + ".tmp"`, closes it, re-reads it to confirm it parses, copies the current `path` (if any) to `path + ".bak"`, then renames `.tmp` over `path`. Creates the folder if needed.
- `GameState.SAVE_VERSION := 2` written as `data["save_version"]`; archive writes `"archive_version": 1`. A save without the key is version 1 (no migration needed now; `SaveMigrations` is phase 2).
- `GameState.run_damaged: bool` — true when the active run's file exists but neither it nor its `.bak` loads. While true, `save_programmed_cartridges()` writes nothing (logs once). `continue_run()` returns false when the load fails (`run_damaged`), so the Ark shows "Deployment failed." and the file stays as it was.
- `load_programmed_cartridges()` also resets `dog_cards`, `card_rooms`, `operator_room` at its top.

- [ ] **Step 1: Write the failing test** `tests/test_saves.gd` with: `round_trip` (deploy, change a few things, save, reload via `continue_run` → same material quantities, rooms, campaign done list; file has `save_version == 2`); `old_save_loads` (a save dict without `save_version` written raw → `continue_run` true); `interrupted_write_keeps_old_save` (good save; then a leftover `<run>.json.tmp` with garbage → `continue_run` true, data as before); `non_object_save_is_damaged` (`[]` written into the run file, no `.bak` → `continue_run` false, and after calling `save_programmed_cartridges()` the file still contains `[]`); `bak_recovers` (good save twice so `.bak` exists; corrupt the main file → `continue_run` true, `from_backup` logged, the next save writes a parseable main file); `no_state_leaks_between_runs` (run A with a dog and a room and the operator in it; deploy run B; `continue_run(A)` then `continue_run(B)` → B has no dogs, no rooms, operator room ""); `archive_versioned` (archive file has `archive_version == 1`).
- [ ] **Step 2: Run it** — Expected: FAIL.
- [ ] **Step 3: Implement** `SaveStore` and route the run and archive reads/writes through it; `_migrate_legacy_save` keeps its own direct read of the legacy file (one-time migration) but writes through `SaveStore.write`.
- [ ] **Step 4: Run `tests/run.sh`** (all) — Expected: all `FAILS: 0`.
- [ ] **Step 5: Commit** — `git commit -m "Safe saves: SaveStore (atomic write, .bak, read with recovery), save_version, never overwrite a damaged run, full reset on load"`

### Task 3: Seedable randomness

**Files:**
- Modify: `scripts/core/GameState.gd` (the 28 `randf()/randi()/randi_range()/randf_range()/shuffle()/pick_random()` call sites), other `scripts/` files that use global randomness in gameplay rules (list them with grep in Step 3; UI-only cosmetic randomness may stay global)
- Test: `tests/test_rng.gd`

**Interfaces:**
- Produces: `GameState.rng: RandomNumberGenerator` (created in `_init`/`_ready`, randomized), `GameState.seed_rng(seed: int) -> void`. Gameplay rules call `rng.randf()`, `rng.randi()`, `rng.randi_range(a, b)`, `rng.randf_range(a, b)`; array shuffles use a helper `_shuffle(array: Array) -> void` and picks `_pick(array: Array) -> Variant` driven by `rng`. `illness_roll_override` keeps working.

- [ ] **Step 1: Write the failing test** `tests/test_rng.gd`: `seed_rng(42)`, deploy a run, advance 5 nights with food, record night lines + valley site types + visitor ids; repeat with `seed_rng(42)` → identical; with `seed_rng(43)` → the valley differs (at least one site type or position differs).
- [ ] **Step 2: Run it** — Expected: FAIL (`seed_rng` missing).
- [ ] **Step 3: Implement**; grep afterwards: no global `randf(`/`randi(` left in `GameState.gd` except inside `_shuffle`/`_pick` helpers if they wrap `rng`.
- [ ] **Step 4: Run `tests/run.sh`** — Expected: all `FAILS: 0`.
- [ ] **Step 5: Commit** — `git commit -m "Seedable randomness: GameState.rng and seed_rng for repeatable tests"`

### Task 4: CI and docs

**Files:**
- Create: `.github/workflows/tests.yml`
- Modify: `README.md` (how to run tests; note the save root), `GAME_ARCHITECTURE.md` (save section: runs folder, archive, `save_version`, `.bak`; remove the old `programmed_cartridges.json` claim)

**Interfaces:**
- Workflow: on push and pull_request; ubuntu-latest; download Godot 4.6.1 stable headless Linux binary and export templates (pinned URLs and version); `godot --headless --path . --import`; `GODOT=… tests/run.sh`; `--export-release "Web" build/web/index.html` as a smoke test (fails the job on a non-zero exit); upload the test log.

- [ ] **Step 1:** Write the workflow; validate it locally with the same commands on the test server (Linux) — Expected: tests exit 0, export exits 0.
- [ ] **Step 2:** Update the two docs.
- [ ] **Step 3: Commit** — `git commit -m "CI: headless tests and Web export on every push; docs: saves and how to run tests"`
- [ ] **Step 4:** After the owner says push: confirm the first GitHub Actions run is green (`gh run list`, `gh run view`).
