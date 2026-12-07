# Goals: the three acts carry everything we built — design

Date: 2026-12-07 · Owner: the game's designer · Branch: `goals-acts`

## Intent

The campaign's three acts stay as they are (SURVIVE THE FIRST WEEK → GO QUIET → BREAK THE WATCH: food and mending, then needing the valley less, then the WARDEN at the tower). But the goals were written before the food chain, illness, the garden, the fermenting jar, the mushroom bed, rooms and the "closed shelter" idea existed, and they ignore all of it. The owner wants the goals to cover what the game now is, every goal required, without forcing an order inside an act, and wants to see the act's whole list.

Why: the goals are the game's teacher and its story. Systems no goal mentions are systems most players never meet; and a strict one-goal-at-a-time chain ignores what the player already did.

## Goals

- Every goal is required. The campaign is complete when all goals of all three acts are done. No optional goals: the one side goal (KEEP RECORDS) becomes a regular goal.
- Acts open in order. Act 2 opens when every Act 1 goal is done; Act 3 when every Act 2 goal is done.
- Inside the open act, any order: every goal of that act is visible and ticks the moment its check holds.
- Future acts are inactive and hidden: their goals are not shown, but their checks keep working in the background. A future-act goal whose check already holds ticks the moment its act opens (reward paid then, logbook line written then).
- The journal shows the open act's whole list (done and open), one spread per act, continuing onto a further spread if an act does not fit.
- The journal's NOW page shows the first goal still to complete: the first open goal of the current act, in list order.
- Goals live in a data file (`resources/goals.json`), not in code: acts, titles, how-to text, checks and their targets, rewards, journal links, logbook lines. This follows the owner's rule that gameplay numbers are data (see `resources/balance.json`), and the future balance editor (#20) can edit goals too.
- Six new goals bring the new systems in (below), each with a logbook line in the voice of the existing ones.

## Non-goals

- No branching quests, conditions trees or alternative endings.
- No change to the acts' titles, to the WARDEN ending, or to what happens after the last goal (it stays as today).
- No change to the systems themselves (garden, jar, rooms...): goals only watch them.

## Anti-goals (it would be a failure even if it technically works)

- A future act's goal list visible before the act opens.
- A goal done early being lost or done twice (reward paid twice, logbook line written twice).
- A player stuck because a goal's check can never hold in a normal run.
- Gameplay numbers (targets, reward quantities) written in GDScript.

## The goal list

Act 1 · SURVIVE THE FIRST WEEK (10)
1. STEP OUTSIDE — kept
2. SEND A DRONE INSTEAD — kept
3. FIND THE FACILITY — kept
4. BRING SOMETHING HOME — kept
5. LEARN A RECIPE — kept
6. MAKE GROWTH MEDIUM — kept
7. BUILD A TANK — kept
8. GROW FOOD — kept
9. MAKE MEDICINE — kept
10. **GET WELL** — new: learn the other ways to heal. Done when the operator has steeped BARK TEA (a STEEPING JAR turned into tea overnight) **or** grown MEDICINE in a TANK (BACTERIA or MOULD process). Owner's choice (2026-12-07) over "get over a sickness", which a careful player might never meet; grown medicine rather than crafted medicine because Act 1 already has MAKE MEDICINE (crafted) — builder's call made by the designer of this doc, see "Calls made". Check: `{"any": [{"stat": "bark_tea_made", "at_least": 1}, {"stat": "tank_medicine", "at_least": 1}]}`. `tank_medicine` exists (tank outputs bump `tank_<type>`); `bark_tea_made` is new, bumped when a STEEPING JAR turns into BARK TEA.

Act 2 · GO QUIET (11)
1. SURVIVE A VISIT — kept
2. ARM THE OPERATOR — kept
3. WATCH FOR LEAKS — kept
4. A DOG AT THE DOOR — kept
5. MAP THE VALLEY — kept
6. KEEP RECORDS — moved here from the side goals (ARCHIVE SHELF)
7. **A BED IN THE DARK** — new: a first mushroom flush. Check: stat `bed_flushes` ≥ 1 (exists).
8. **FIRST HARVEST** — new: sow a garden and harvest it. Check: stat `gardens_harvested` ≥ 1 (exists).
9. **PUT FOOD BY** — new: make PRESERVES in the fermenting jar. Check: stat `jar_batches` ≥ 1 (exists).
10. **DIG A ROOM** — new. Check: stat `crafted_room` ≥ 1 (exists: crafts bump `crafted_<type>`).
11. **A QUIET WEEK** — new: 3 closed nights in a row. Check: stat `closed_nights_best` ≥ 3 (new).

Act 3 · BREAK THE WATCH (5)
1. BUILD A MANTIS — kept
2. ARM FOR THE TOWER — kept
3. BREAK THE WATCH — kept
4. **HOLD OUT** — new: 7 closed nights in a row; the shelter must be able to last a siege. Check: `closed_nights_best` ≥ 7.
5. FACE THE WARDEN — kept, and **always ticks last**: a WARDEN defeated early is remembered (its counter holds), but the goal ticks only when every other goal of every act is done. The ending's logbook lines ("WARDEN down", the ARK's reply) therefore always come last. The game itself is unchanged: the WARDEN can still be fought whenever the tower is reached. Marked in the data with `"last": true`.

Rewards for the new goals (builder's call, small and on theme, in the data file): e.g. GET WELL → MEDICINE 1; A BED IN THE DARK → FERTILISER 1; FIRST HARVEST → SEEDS 2; PUT FOOD BY → BACTERIA 1; DIG A ROOM → FIBER 2; A QUIET WEEK → DRY RATIONS 3; HOLD OUT → MEDICINE 2.

Logbook lines for the new goals (draft, owner to adjust):
- GET WELL: "Fever broke in the night. The tea is bitter. I am still here."
- A BED IN THE DARK: "Mushrooms came up in the crate. They grew on what I threw away."
- FIRST HARVEST: "Pulled the first cabbage. Kept the seeds. HALE never got this far."
- PUT FOOD BY: "Jars on the shelf. Food that will still be food next month."
- DIG A ROOM: "Dug a room into the earth under the shelter. More dark. More quiet."
- A QUIET WEEK: "Three nights and the door stayed shut. Nothing came. Nothing needed to."
- HOLD OUT: "A week sealed in. The shelter keeps itself. Now I can look north."

## Closed nights (new stat)

A night counts as closed when, during the day that ends with it: the operator made no trip on foot (ROUTE TABLE scan), no forage or garden visit, launched no drone; the operator and every dog ate; and no culture in a tank or bed starved. Each closed night adds 1 to the current streak (`closed_streak`); any open night resets it to 0. `closed_nights_best` keeps the longest streak, so an earlier streak still counts for a goal of a later act. (#13 also proposed "food not lower than at the streak's start"; left out to keep the rule readable — builder's call to revisit.)

## Approaches considered

1. Keep goals in code (`CampaignGoals.gd`), change only the bookkeeping (a set of done goals instead of one index). Smallest, but goal targets and rewards stay as numbers in code, against the owner's rule.
2. **Chosen by the owner:** the same bookkeeping, and the goals move into `resources/goals.json` read by a small loader. About a third more work; follows the no-numbers-in-code rule; editable without code; the balance editor (#20) can edit goals later.
3. A general quest system (branches, conditions). Rejected: nothing asked for needs it.

## How it works (decided)

- **Data:** `resources/goals.json` holds `acts`: an ordered list of `{title, goals: [...]}`; each goal `{id, title, how, check, reward, see, log}`. `check` keeps today's three forms (`{"stat", "at_least"}`, `{"locations"}`, `{"place_type"}`) and gains `{"any": [check, ...]}` (holds when one of its checks holds). Each act also has `opened_log`: a short logbook line written when the act opens (Act 1's at deployment, after the deploy line), so the logbook still reads as chapters when goals tick in any order. The existing goal lines are kept unchanged. `see` replaces `GOAL_SEE`; `log` replaces the goal lines in `StoryLog.GOAL_ENTRIES`. `CampaignGoals.gd` keeps only logic (loading, act lookup, text helpers).
- **Run state:** `campaign.done` = list of goal ids completed (with the order they ticked); `campaign.goal_index` and `side_done` are replaced. The current act = the first act with a goal not in `done`.
- **Ticking:** `update_campaign()` walks the current act's goals in list order; each one not yet done whose check holds is marked done, pays its reward, writes its logbook line. When the act becomes complete, the next act opens and is walked in the same call (so goals already satisfied tick at once). Goals of acts not yet open are never ticked or shown, but their checks are plain state/counters, so they hold later.
- **Migration (never send a player back an act):** an old save's `goal_index` marks every goal before that index in the old order as done; `side_done` ids are added to `done`; then the act the save was in (the act of the old goal at `goal_index`) stays the current act: every goal of earlier acts — including the new ones (GET WELL, the five new Act 2 goals) — is marked done (no reward, no logbook line for those). Bump `CAMPAIGN_GOALS_VERSION`.
- **Journal:** GOALS shows one spread per opened act (finished acts stay, fully ticked; GOALS and NOW's ALL GOALS button land on the current act's spread) (header "ACT n · TITLE · done/total"); done goals as one ticked line, open goals with title and a short how; overflow continues on another spread like the LOGBOOK; clicking a goal opens its own page (how, reward, journal links). Acts not yet open are not shown. NOW shows the first open goal of the current act (or the "every goal is done" text).
- **Completing a goal** keeps today's feedback (bubble, journal badge, reward cards on the table).

## Calls made (settled after the builder check, for the owner to check while reading)

1. FACE THE WARDEN always ticks last (above), so the story's ending always comes last.
2. Old saves never go back an act (migration above).
3. Existing logbook lines stay; each act gets an `opened_log` line so the story reads in chapters.
4. Finished acts stay visible in GOALS; GOALS opens on the current act.
5. GET WELL counts BARK TEA or tank-grown MEDICINE (not crafted MEDICINE, which MAKE MEDICINE already covers).

Draft act-opening lines (owner to adjust):
- Act 1 · SURVIVE THE FIRST WEEK: "First the body: food, warmth, mending. The rest can wait."
- Act 2 · GO QUIET: "I can live here. Now I must live here without being heard."
- Act 3 · BREAK THE WATCH: "The shelter keeps itself. Time to look at the tower."

## Left to the builder

- Exact layout of the act spread (row heights, how much of "how" fits on a row), within the journal's existing style.
- Reward choices for the new goals (suggested above).
- Wording polish of the new how-to texts (in the voice of the existing ones).
- Whether to show a quiet line like "the next act opens when this one is done" at the end of the act list (no future goal names).
- Tests: a headless test for any-order ticking, hidden future acts, early future-act goals ticking when the act opens (once), migration of an old `goal_index` save, closed-night streaks; an in-game screenshot of the GOALS spreads and NOW.
