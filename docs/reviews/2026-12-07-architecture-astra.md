# Last Spring architecture review

## 1. Summary verdict

**Last Spring is maintainable by its current author, but expensive and risky to hand over.** Its gameplay has a coherent structure, and several useful rule helpers already exist. However, understanding a change often requires reading both a large state singleton and a large scene controller, then reconstructing assumptions distributed across dictionaries, JSON catalogs, and outdated documentation.

The supplied headline metrics are accurate:

| File | Lines | Functions |
|---|---:|---:|
| `scripts/core/GameState.gd` | 8,385 | 482 |
| `scripts/workshop_main.gd` | 5,075 | 249 |
| `scripts/ui/WorkshopArt.gd` | 2,334 | 129 |

The three biggest risks are:

1. **Gameplay correctness depends on UI-side validation and scheduling.** Calling a state method independently can bypass rules.
2. **Persistence lacks a complete versioned, failure-safe boundary.** Loading, migration, normalization, and live-state mutation are interleaved.
3. **The repository cannot independently demonstrate correctness.** It contains no automated tests or CI configuration, while important documentation describes older behavior.

This is a static review. I changed no files and ran no game, tests, or exports. Repository absence of tests was verified; the external remote testing arrangement comes from the supplied briefing.

## 2. Architecture as it is

**Startup and scenes.** [project.godot](/Users/vasilibraga/springsurvival/project.godot:13) starts `scenes/main/ArkDeployment.tscn`. The Ark UI manages deployment selection; `scenes/main/Main.tscn` hosts the workshop controller. `ProgrammingMain.tscn` uses `scripts/main.gd`, the punch machine, a tape-preview map, and journal UI.

**Autoloads.** `GameState` is the principal authority. `EventBus` distributes notifications. `InstructionLibrary` and `TapeDecoder` provide programming support. Three additional autoloads—`TapeExecutionSystem`, `AutomatonSystem`, and `EnergySystem`—retain an older single-automaton implementation alongside the current multi-drone implementation inside `GameState`.

**Data.** `Balance.gd` loads `resources/balance.json`. `CampaignGoals.gd` loads `resources/goals.json`. Recipes and enemy loot load into `GameState`; `ResearchSubjectCatalog.gd` reads `entities.json` for research identities and aliases. These catalogs do not constitute a complete entity schema: research descriptions, result classification, and art mappings also live in GDScript.

**Runtime flow.** Workshop input becomes card selection, overlap detection, and drag/drop operations. The scene constructs process candidates and invokes `GameState` operations. Those operations mutate state, frequently save immediately, and emit `EventBus` notifications. UI helpers build card dictionaries; `WorkshopArt` draws their presentation.

**Time and night.** `workshop_main.gd:640–723` drives the simulation. It applies pause/speed, advances the campaign clock, checks goals, ticks machinery/combat, and steps drones. `GameState.advance_run_clock()` at 5216–5229 resolves crossed day boundaries. `_resolve_night()` at 5444–5521 orders meals, starvation, cultures, waste, gardens, illness, campaign accounting, and visitors. The scene then places generated cards and displays announcements.

**Persistence.** Saves now live under `user://runs`; `user://ark_archive.json` preserves shared journal/history information. The old `programmed_cartridges.json` is migrated. Run loading normalizes legacy structures, power, equipment, bots, journal entries, rooms, and campaign state. Saving writes both the run and archive.

## 3. Findings

### A. Oversized modules retain too many responsibilities — High

**Where:** `GameState.gd`, `workshop_main.gd`; particularly persistence at 3967–4195, drone execution at 4491–4935, campaign/night at 4936–5799, and storage/crafting elsewhere.

These are responsibility problems, not merely line-count problems. A culture change can affect resource consumption, night ordering, campaign progress, generated-card placement, and saving across two files.

Existing extractions—`ShelterLeakRules`, `EngineRules`, `ValleyRules`, and journal builders—are valuable. However, some helpers chiefly relocate callback-heavy code rather than establish independent subsystem contracts. `ResearchDefinitions.gd:9–34` explicitly forwards dependencies back to `GameState`.

**Failure scenario:** a developer extracts one operation but misses its implicit save, cache invalidation, or notification requirement.

### B. Crafting trusts the UI and can partially mutate state — High

**Where:** [workshop_main.gd:2099](/Users/vasilibraga/springsurvival/scripts/workshop_main.gd:2099), `_build_blueprint_craft_state()`; [GameState.gd:3241](/Users/vasilibraga/springsurvival/scripts/core/GameState.gd:3241), `resolve_blueprint_craft()`.

The scene validates recipe participants and constructs material deductions. The state method accepts that list without independently establishing that it satisfies the recipe.

It also consumes entries sequentially. If a later deduction fails, earlier deductions remain consumed. An empty list can reach output creation for a valid, unblocked blueprint.

**Failure scenario:** a future keyboard shortcut, automation agent, or test calls the state API directly and creates an item without ingredients—or loses ingredients on failure. The current UI path need not exhibit this for the API boundary to be unsafe.

### C. Simulation lifetime is tied to the workshop scene — High

**Where:** `workshop_main.gd:108–130`, `640–723`, `1083–1107`; `scripts/main.gd:_leave()`.

Crafting, recovery, capture, and other cooldowns belong to the scene. Leaving for the programming bench removes the workshop scheduler; returning creates fresh scene-local timers.

There is also inconsistent elapsed-time handling: the day clock catches up through a `while` loop, while outside stepping subtracts elapsed time and resets its cooldown after one step.

**Failure scenario:** a long frame advances survival pressure farther than drone work, or a scene transition resets an unfinished process. These behaviors need explicit contracts before extraction.

### D. Save ownership and migrations are implicit — High

**Where:** `GameState.gd:491–547`, `3967–4195`, `_normalize_campaign()`, `_migrate_campaign_done()`.

Campaign goals have a version and migration logic; the overall run/archive format has no corresponding schema version. Compatibility depends on field presence and scattered normalization functions.

The archive is authoritative for journal data when loaded, overriding a run’s copy. Saves also duplicate crafted cards across legacy and current fields.

**Failure scenario:** a future change preserves the run file but loses newer journal knowledge through archive precedence, or an unrelated normalization unexpectedly rewrites a loaded save.

Public mutable arrays compound this: callers can bypass the mutation/save/notification sequence even though many getters return defensive copies.

### E. Persistence errors are hidden and writes are not transactional — High

**Where:** `GameState.gd:324–330`, `3994–4002`, `4158–4195`, `506–513`.

`continue_run()` reports success based on file existence, although parsing may fail. Loading resets substantial live state before validating the file. Saving opens the destination directly for writing and silently returns when opening fails; run and archive are written separately.

Backups exist for shredding and legacy migration, which is good, but ordinary saves lack equivalent protection.

**Failure scenario:** a malformed save appears to load into defaults; subsequent gameplay overwrites recoverable data. An interrupted write can damage the only current copy.

### F. Data-driven content has incomplete contracts — Medium

**Where:** `Balance.gd:15–72`; `ResearchSubjectCatalog.gd:46–105`; `GameState._get_craft_result_spec()`; `WorkshopArt` asset mappings.

JSON extraction is a strength, but recipes still encode ingredients as display-oriented tokens such as `"FIBER x2"`. Entity aliases, research definitions, output classification, and images require separate maintenance.

`Balance` reports missing keys, but does not validate the complete schema before gameplay. `reload()` also cannot refresh values already copied into `GameState` static variables.

The “every gameplay number” claim is inaccurate: `WorkshopCombatRuntime.gd:5–13` hardcodes leak amounts.

**Failure scenario:** a renamed item appears in recipes but cannot resolve consistently in crafting, research, or artwork.

### G. Legacy code and terminology invite edits to the wrong implementation — Medium

**Where:** `scripts/systems/TapeExecutionSystem.gd`, `scripts/automaton/`, `scripts/data/`, `scripts/components/WorldObject.gd`, `workshop_main.gd:2093–2097`.

The older executor has different instruction and energy behavior. Repository search found its `execute_next_instruction()` declaration but no caller. Nevertheless, it remains an autoload. Duplicate instruction-library/decoder paths and the explicitly labeled legacy `WorldObject` reinforce ambiguity.

Two tank candidate functions now return empty dictionaries unconditionally. The whole-run save method still bears the name `save_programmed_cartridges()`.

**Failure scenario:** a maintainer fixes obsolete code and believes live gameplay changed. Classify reachability before deletion; some legacy components still reference each other.

### H. Web performance risks arise from repeated work — Medium

**Where:** `GameState.gd:1738–1755`, `1861–1898`, `4833–4885`; `workshop_main.gd:2040–2091`, `4665–4731`.

Every changed drone tick refreshes predictions and saves. Prediction can simulate up to 64 steps per bot. Card getters deep-copy collections; visual-card construction rebuilds and sorts them; crafting scans overlaps repeatedly.

Position changes also save the whole run and archive through `set_workshop_card_position()`.

With Web threads disabled, these are credible main-thread costs. They are **profiling targets, not measured bottlenecks**. Texture caches and the imported-texture fallback in `WorkshopArt.gd:302–313` are positive existing measures.

### I. Tests and CI are not reproducible from the repository — High

**Where:** tracked repository files; no test suite or CI workflow found.

External scripts may provide useful coverage, but a fresh checkout cannot reproduce it. Global randomness and singleton state make isolated regression cases harder, although `ValleyRules.generate(seed, …)` already demonstrates a testable boundary.

**Failure scenario:** a migration or night-order regression reaches players because the relevant scratchpad test was unavailable to the next developer.

### J. Root documentation is materially stale — Medium

**Where:** `GAME_ARCHITECTURE.md:140`, `263–264`, `316`, `339`; `README.md:152`, `257`.

Examples:

- Both documents identify the legacy save as current.
- Research is described as consuming a sample each attempt; `study_journal_subject_step()` consumes it after accumulated study completes.
- Equipment behavior is listed as missing despite implemented equip/stat functions.
- Tank descriptions predate the night-based culture system.
- `CARD_UX.md` describes operator/material/knowledge cards as future additions.

`project_memory/refactor-plan.md` correctly records earlier extractions, but its size snapshot and “complete” status should not imply current architectural closure.

**Failure scenario:** a developer or AI agent implements an already-existing feature or restores obsolete behavior.

### K. Export configuration exists; release reproducibility does not — Medium

**Where:** [export_presets.cfg](/Users/vasilibraga/springsurvival/export_presets.cfg:1).

The Web preset includes JSON, excludes temporary asset directories, and uses disabled thread support. `project.godot` selects compatibility rendering.

However, the repository lacks a verified build pipeline and exact engine/template pin. Exporting all resources also retains legacy resources unless explicitly excluded.

**Failure scenario:** editor gameplay works while an exported catalog, texture, or persistence path fails. A successful headless launch cannot establish browser correctness.

## 4. Recommended refactoring roadmap

Effort: **S** = approximately one day; **M** = several days; **L** = multiple staged changes over one or more weeks.

| Order | Goal and concrete change | Risk / effort | Safe transition |
|---|---|---|---|
| 1 | Establish regression fixtures and a repository test runner. | Low / M | Capture current valid saves and behavior before structural changes. |
| 2 | Make crafting atomic: introduce `CraftingRules.plan(recipe, participants, inventory)` and `commit(plan)`. | Medium / M | Validate all deductions and output eligibility before mutation; preserve existing successful outputs. |
| 3 | Extract `SaveRepository`, `RunSaveCodec`, and ordered migrations. Return explicit load/save results. | High / L | Keep existing JSON fields initially; treat unversioned saves as legacy; add backups and fixtures before changing schemas. |
| 4 | Extract `NightResolver.resolve(state, rules, rng) -> NightResult`. | High / M–L | Preserve the exact current resolution order; move one night subsystem per change. |
| 5 | Extract `DroneInterpreter.step()` from `_execute_instruction_on_state()`, then a mission service for discoveries/salvage. | High / L | Reuse the interpreter for live execution and prediction; assert prediction has no world effects. |
| 6 | Introduce a session-owned `WorkshopSimulation.advance(delta, context)`. Move timers individually. | High / L | Initially preserve existing pause/scene behavior; separately decide timer persistence and catch-up policy. |
| 7 | Extract campaign and research services with narrow commands and snapshots. | Medium / M each | Retain `GameState` forwarding methods while callers migrate. |
| 8 | Separate table geometry, card view models, and rendering; remove verified legacy paths. | Medium / M–L | Keep overlap rules unchanged; compare representative scenes and exported builds. |

Retain `GameState` as the compatibility facade during this work. Avoid simultaneously changing module boundaries, gameplay balance, and save representation.

## 5. Testing strategy

Commit `tests/run_tests.gd`, focused suites, anonymized save fixtures, and execution instructions. The runner should report failures explicitly and exit nonzero.

Prioritize:

1. **Crafting invariants:** missing/duplicate ingredients, insufficient later deductions, invalid outputs, no mutation on failure.
2. **Save compatibility:** legacy migration, campaign versions, rooms, equipment, tape ownership, archive precedence, malformed files, and repeated load/save cycles.
3. **Night ordering:** meals before production, starvation, cultures, illness, visitors, multiple crossed nights, and death.
4. **Drone execution:** power exhaustion, jumps, sensors/yield, multi-tape pointers, return-only salvage, prediction isolation.
5. **Scene integration:** deployment → workshop → programming → workshop; pause, process progress, journal, storage, and room transitions.

Use injected RNGs and clocks as systems are extracted. Start with fixed seeds and controlled fixtures where practical.

Proposed local/CI commands:

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
mkdir -p build/web
godot --headless --path . --export-release Web build/web/index.html
```

These options are documented in the [Godot 4.6 command-line reference](https://docs.godotengine.org/en/4.6/tutorials/editor/command_line_tutorial.html). The runner is proposed, not currently present.

Pin the exact editor and matching export templates. Run tests in an isolated user-data environment so autoload initialization cannot touch personal saves. CI should preserve logs, fail on script errors, and publish the Web artifact.

Add browser smoke checks for first deployment, texture/catalog loading, save/reload, and scene transitions. Benchmark representative crowded tables separately from correctness tests.

## 6. Conventions to adopt

- **Ownership:** one owner per state collection; mutations go through commands. Expose snapshots or documented read-only views.
- **Boundaries:** rules accept explicit inputs and return results; rendering neither saves nor resolves gameplay.
- **Calls/signals:** direct calls for commands requiring results; signals for committed outcomes. Emit after a complete transaction.
- **Identifiers:** use stable entity/recipe IDs; keep labels separate. Introduce structured recipe requirements through a compatibility loader.
- **Persistence:** independent run/archive schema versions, sequential migrations, preserved originals, explicit unsupported-version errors.
- **Errors:** standardize results such as `{ok, code, details}` instead of ambiguous empty dictionaries.
- **Documentation:** distinguish implemented behavior from intended design. Use relative links and record invariants such as night ordering and archive precedence.

## 7. Quick wins

Each is reasonably bounded to under a day:

- Correct save-path and study-behavior documentation.
- Add explicit warnings/results for failed save opens and malformed loads.
- Commit one existing external regression script with repeatable instructions.
- Add a JSON validation check for duplicate IDs and unresolved recipe references.
- Mark the older executor and duplicate components as legacy pending removal.
- Replace hardcoded combat leak amounts with balance keys.
- Add lightweight counters for saves, visual-card rebuilds, and prediction steps.
- Document the current pause and scene-transition timing contract before changing it.