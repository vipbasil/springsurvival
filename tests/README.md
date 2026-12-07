# Tests

Headless Godot tests. Each `tests/test_*.gd` is a `SceneTree` script that
drives the game through the `GameState` autoload, prints `PASS`/`FAIL` lines
and ends with exactly one `FAILS: n` line.

```sh
GODOT=/path/to/godot tests/run.sh               # every test
GODOT=/path/to/godot tests/run.sh test_saves    # some tests
```

- `tests/run.sh` runs one Godot process per test, each with its own empty
  temporary save folder (`LASTSPRING_SAVE_ROOT`), so tests never read or write
  real saves. Every test refuses to run if it would use `user://`.
- A test fails if it prints `FAILS: n` with n > 0, hits a script error, prints
  no `FAILS` line, or runs longer than `TEST_TIME_LIMIT` seconds (default 180).
- `tests/visual/` needs a display (screenshots, real clicks): run with
  `--rendering-driver opengl3` and `SHOT_DIR` set; not part of `run.sh`.
- `tests/tools/` holds diagnostic scripts that print information only.

Write a new test by copying an existing one: keep the save-root guard at the
top of `_initialize()`, use `check(label, ok, detail)`, finish with
`print("FAILS: %d" % fails)` and `quit()`.
