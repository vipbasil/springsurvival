# Refactor Plan

## Purpose

Track the planned split of oversized GDScript files into preloaded helper scripts.

Current targets:
- `scripts/core/GameState.gd`
- `scripts/workshop_main.gd`

Important constraint:
- no fake `include` pattern
- keep `GameState.gd` as the save/state orchestrator
- keep `workshop_main.gd` as the scene controller
- move subsystem rules/builders/runtime helpers into preloaded scripts

## Current Status

- Leak system feature work is live:
  - shelter leak state
  - decay
  - first leak producers
  - leak detector card
  - first encounter weighting
- Structural refactor into helper scripts has completed the planned extraction order
- Completed so far:
  - leak helper extraction
  - tank helper extraction
  - journal builder extraction
  - workshop enemy runtime extraction
  - storage/state-table/overlay extraction
- Future cleanup can stay opportunistic; the tracked subsystem split pass is complete

## Order

### 1. Shelter Leak Helpers
Status: `completed`

Goal:
- move leak formulas, decay, and encounter-bias math out of `GameState.gd`

Target helper scripts:
- `scripts/data/ShelterLeakRules.gd`
- `scripts/data/EncounterWeightRules.gd`

Expected result:
- `GameState.gd` keeps persistence/state
- leak math and threat weighting become reusable helpers

Implemented:
- `scripts/data/ShelterLeakRules.gd`
- `scripts/data/EncounterWeightRules.gd`
- `GameState.gd` now delegates leak normalization/decay and encounter weighting to those helpers

### 2. Tank Helpers
Status: `completed`

Goal:
- move tank process specs, slot validation, and cycle matching out of `GameState.gd`

Target helper scripts:
- `scripts/data/TankProcessRules.gd`

Expected result:
- tank process mapping and slot logic stop bloating core state code

Implemented:
- `scripts/data/TankProcessRules.gd`
- `GameState.gd` now delegates tank process specs, slot typing, slot normalization, and batch normalization to that helper

### 3. Journal Builder
Status: `completed`

Goal:
- move journal entry shaping, recipe display states, and related-subject building out of `GameState.gd`

Target helper scripts:
- `scripts/data/JournalEntryBuilder.gd`
- `scripts/data/JournalRecipeState.gd`
- `scripts/data/JournalCrossrefs.gd`

Expected result:
- journal construction logic becomes isolated and easier to change without touching save/runtime code

Implemented so far:
- `scripts/data/JournalRecipeState.gd`
- `GameState.gd` now delegates journal recipe-state and locked-formula masking logic to that helper
- `scripts/data/JournalEntryBuilder.gd`
- `GameState.gd` now delegates journal display-entry assembly, formula-known subject expansion, related-subject building, and locked-entry shaping to that helper
- `scripts/data/JournalCrossrefs.gd`
- `GameState.gd` now delegates journal subject-key mapping and recipe-related subject expansion to that helper

### 4. Workshop Enemy Runtime
Status: `completed`

Goal:
- move enemy wander, hostile card interactions, and fight-side table process helpers out of `workshop_main.gd`

Target helper scripts:
- `scripts/ui/WorkshopEnemyProcesses.gd`
- `scripts/ui/WorkshopCombatRuntime.gd`

Expected result:
- workshop scene controller keeps orchestration
- enemy table behavior moves into subsystem helpers

Implemented so far:
- `scripts/ui/WorkshopEnemyProcesses.gd`
- `workshop_main.gd` now delegates hostile card-target selection, hostile action classification, hostile target naming/id lookup, and wander collision clearance to that helper
- `workshop_main.gd` now also delegates enemy fight-state assembly and fight feedback emission to that helper
- `workshop_main.gd` now also delegates enemy interaction-state assembly and wander-candidate assembly to that helper
- `workshop_main.gd` now also routes enemy fight ticks, enemy interaction ticks, and wander cooldown stepping through the shared enemy-process runtime instead of inline cooldown logic
- `scripts/ui/WorkshopCombatRuntime.gd`
- `workshop_main.gd` now delegates enemy fight leak/outcome assembly and hostile card-interaction resolution to that helper

### 5. Storage Runtime
Status: `completed`

Goal:
- move chest/shelf interaction rules and storage modal logic out of `workshop_main.gd`

Target helper scripts:
- `scripts/data/StorageRules.gd`
- `scripts/ui/WorkshopStorageRuntime.gd`

Expected result:
- storage-specific behavior stops being scattered across drag/drop and overlay logic

Implemented so far:
- `scripts/ui/WorkshopStorageRuntime.gd`
- `workshop_main.gd` now delegates storage target selection, withdrawn-card placement dispatch, and storage modal click handling to that helper
- `workshop_main.gd` now also delegates storage container lookup and storage overlay paging/row layout assembly to that helper
- `scripts/ui/WorkshopStateTableRuntime.gd`
- `workshop_main.gd` now routes generated state-card placement through a shared helper, with material auto-stack as the single special-case callback
- `scripts/data/StateTableCardRegistry.gd`
- `GameState.gd` now delegates state-table kind normalization and layout-key construction to that registry
- `workshop_main.gd` now uses that registry for state-table kind normalization, id-field lookup, and shared state-card removal
- `scripts/ui/WorkshopDragDropRuntime.gd`
- `workshop_main.gd` now delegates generic state-card storage-drop resolution and final workspace placement/merge handling to that helper
- `workshop_main.gd` now also delegates the main special drop branches for equipment, material, structure, and blueprint handling to that helper
- `workshop_main.gd` now also delegates enemy-to-cage and empty-cage-to-enemy capture-start resolution to that helper
- `workshop_main.gd` now also delegates non-state-table drag handling (`cartridge`, `bot`, `blank`) to that helper
- `scripts/ui/WorkshopOverlayRuntime.gd`
- `workshop_main.gd` now delegates storage overlay drawing, bot-log overlay drawing, and journal overlay drawing/click model assembly to that helper

Current size snapshot:
- `scripts/workshop_main.gd`: `4054` lines
- `scripts/core/GameState.gd`: `6121` lines

## Progress Notes

- `2026-03-30`
  - decided the split should be subsystem-based, not line-count-based
  - decided the first extraction order is:
    1. leaks
    2. tanks
    3. journal
    4. enemy table processes
    5. storage
  - extracted leak math into:
    - `scripts/data/ShelterLeakRules.gd`
    - `scripts/data/EncounterWeightRules.gd`
  - rewired `GameState.gd` to use those helpers
  - extracted tank rules into:
    - `scripts/data/TankProcessRules.gd`
  - rewired `GameState.gd` to use that helper for tank process lookup, slot normalization, and batch normalization
  - started the journal split by extracting:
    - `scripts/data/JournalRecipeState.gd`
    - `scripts/data/JournalEntryBuilder.gd`
    - `scripts/data/JournalCrossrefs.gd`
  - completed the pure journal split in `GameState.gd`
  - started the workshop enemy runtime split with:
    - `scripts/ui/WorkshopEnemyProcesses.gd`
  - extracted fight-state/combat-side helpers into the same enemy helper
  - extracted interaction-state and wander-candidate builders into the same enemy helper
  - started the dedicated combat helper with:
    - `scripts/ui/WorkshopCombatRuntime.gd`
  - extracted enemy fight leak/outcome assembly and hostile card-interaction resolution into that helper
  - started a broader state-table refactor with:
    - `scripts/ui/WorkshopStateTableRuntime.gd`
  - unified generated state-card placement behind one helper instead of separate per-kind placement functions
  - added a shared state-table kind registry:
    - `scripts/data/StateTableCardRegistry.gd`
  - rewired state-table layout-key construction and kind normalization through that registry
  - replaced repeated state-card table removal/layout cleanup with one helper in `workshop_main.gd`
  - added a drag/drop helper:
    - `scripts/ui/WorkshopDragDropRuntime.gd`
  - moved generic state-card storage-drop resolution and final workspace placement/merge handling out of `_complete_table_card_drag()`
  - moved the major special branches for equipment, material, structure, and blueprint drops into `WorkshopDragDropRuntime.gd`
  - moved enemy/cage capture-start resolution into `WorkshopDragDropRuntime.gd`
  - moved non-state-table drag handling for cartridges, bots, and blank tapes into `WorkshopDragDropRuntime.gd`
  - added a shared unit/drop targeting helper:
    - `scripts/ui/WorkshopUnitInteractionsRuntime.gd`
  - rewired `workshop_main.gd` to delegate shared unit equipment-hit tests, equipment extraction, location drop targeting, and drone drop targeting to that helper
  - added a shared unit runtime helper:
    - `scripts/ui/WorkshopUnitRuntime.gd`
  - rewired `workshop_main.gd` to delegate shared unit card-center lookup, charge-machine drone targeting, bot recovery duration, and active bot-recovery candidate selection to that helper
  - added a shared table card-data builder helper:
    - `scripts/ui/WorkshopTableCardDataRuntime.gd`
  - rewired `workshop_main.gd` to delegate drone and dog table card-data assembly to that helper
  - added a shared overlay drawing helper:
    - `scripts/ui/WorkshopOverlayRuntime.gd`
  - rewired `workshop_main.gd` to delegate storage overlay drawing and bot-log overlay drawing to that helper
  - expanded `scripts/ui/WorkshopEnemyProcesses.gd` with shared enemy process stepping and wander-result building
  - rewired `workshop_main.gd` so enemy fight ticks, enemy card-interaction ticks, and enemy wander ticks use the shared cooldown-step helper instead of inline repeated cooldown math
  - rewired enemy wander execution so candidate movement and landing-target lookup are built by `WorkshopEnemyProcesses.gd`, leaving only scene-side feedback/position effects in `workshop_main.gd`
  - next enemy-runtime substep is either:
    - moving enemy fight/card-interaction cooldown tick orchestration into the combat helper
    - or extracting enemy wander execution next
  - started the storage runtime split with:
    - `scripts/ui/WorkshopStorageRuntime.gd`
  - extracted storage overlay paging, row labels, and button rect layout into `WorkshopStorageRuntime.gd`
  - next storage substep is extracting the storage overlay drawing block
  - next state-table substep should be:
    - `_complete_table_card_drag()` and the non-state-table drag functions are now mostly routers
    - next drag/drop split should target shared unit interactions and route/location targeting helpers
  - shared unit interactions and route/location targeting helpers are now extracted

- `2026-04-10`
  - moved the remaining journal overlay drawing block into `scripts/ui/WorkshopOverlayRuntime.gd`
  - moved journal overlay modal click routing into the same overlay helper, leaving `workshop_main.gd` to handle state updates and side effects only
  - completed the planned workshop-side runtime extraction pass:
    - enemy runtime marked complete
    - storage/state-table/overlay runtime marked complete
  - current tracked refactor pass is now complete; future reductions can be handled as isolated follow-up cleanups instead of keeping this plan open-ended
