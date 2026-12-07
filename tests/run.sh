#!/bin/sh
# Runs the headless tests: one Godot process per tests/test_*.gd file.
#   tests/run.sh                 all tests
#   tests/run.sh test_saves ...  only these
# GODOT selects the binary (default: godot). Each test gets its own empty
# temporary save folder (LASTSPRING_SAVE_ROOT), so tests never touch real saves.
# Exit status 1 if any test fails, errors, prints no FAILS line, or times out.
cd "$(dirname "$0")/.." || exit 2
GODOT="${GODOT:-godot}"
LIMIT="${TEST_TIME_LIMIT:-180}"
if [ "$#" -gt 0 ]; then names="$*"; else names=$(ls tests/test_*.gd | sed 's#tests/##; s#\.gd$##'); fi
bad=0
for name in $names; do
	root=$(mktemp -d "${TMPDIR:-/tmp}/lastspring_test.XXXXXX") || exit 2
	log="$root/out.log"
	LASTSPRING_SAVE_ROOT="$root/" "$GODOT" --headless --path . --script "res://tests/$name.gd" > "$log" 2>&1 &
	pid=$!
	waited=0
	while kill -0 "$pid" 2>/dev/null; do
		if [ "$waited" -ge "$LIMIT" ]; then kill -9 "$pid" 2>/dev/null; echo "TIMEOUT after ${LIMIT}s" >> "$log"; break; fi
		sleep 1; waited=$((waited + 1))
	done
	wait "$pid" 2>/dev/null
	line=$(grep -E '^FAILS:? ' "$log" | tail -1)
	err=$(grep -E 'SCRIPT ERROR|Parse Error|TIMEOUT' "$log" | head -2 | tr '\n' ' ')
	fails=$(grep -E '^FAIL ' "$log" | head -5)
	echo "$name: ${line:-NO FAILS LINE} $err"
	[ -n "$fails" ] && echo "$fails"
	ok=1
	case "$line" in
		"FAILS: 0"|"FAILS 0") [ -z "$err" ] || ok=0 ;;
		*) ok=0 ;;
	esac
	if [ "$ok" -eq 0 ]; then
		bad=1
		echo "----- $name: full log -----"; cat "$log"; echo "----- end of $name -----"
	fi
	rm -rf "$root"
done
exit $bad
