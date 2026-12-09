#!/usr/bin/env sh
# Sandboxed checks for the shared window manager helpers. Fake swaymsg and
# i3-msg binaries serve the tree fixtures, so both backends run without a
# desktop session.
set -eu

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

failures=0

pass() {
	printf '[PASS] %s\n' "$1"
}

fail() {
	failures=$((failures + 1))
	printf '[FAIL] %s\n' "$1"
}

assert_eq() {
	assert_name=$1
	assert_expected=$2
	assert_actual=$3
	if [ "$assert_expected" = "$assert_actual" ]; then
		pass "$assert_name"
	else
		fail "$assert_name: expected [$assert_expected], got [$assert_actual]"
	fi
}

assert_contains() {
	assert_name=$1
	assert_needle=$2
	assert_haystack=$3
	case $assert_haystack in
	*"$assert_needle"*) pass "$assert_name" ;;
	*) fail "$assert_name: [$assert_needle] not in [$assert_haystack]" ;;
	esac
}

mkdir -p "$tmp/bin" "$tmp/home/.local/lib" "$tmp/runtime"
cp "$repo"/home/dot_local/lib/lib_runtime.sh "$tmp/home/.local/lib/"
cp "$repo"/home/dot_local/lib/lib_wm.sh "$tmp/home/.local/lib/"
cp "$repo"/home/dot_local/lib/lib_scratchpad.sh "$tmp/home/.local/lib/"

cat >"$tmp/bin/fake-ipc" <<'EOF'
#!/usr/bin/env sh
# i3-msg parses its own options before the message. A bare --no-startup-id
# argument is rejected there, unlike the same text inside the message.
if [ "${0##*/}" = i3-msg ]; then
	for arg in "$@"; do
		if [ "$arg" = --no-startup-id ]; then
			printf "i3-msg: unrecognized option '%s'\n" "$arg" >&2
			exit 1
		fi
	done
fi
case "${1:-} ${2:-}" in
"-t get_tree") cat "$FAKE_TREE" ;;
"-t get_marks") printf '%s\n' "${FAKE_MARKS:-[]}" ;;
*) printf '%s\n' "$*" >>"$FAKE_LOG" ;;
esac
EOF
chmod +x "$tmp/bin/fake-ipc"
ln -s fake-ipc "$tmp/bin/swaymsg"
ln -s fake-ipc "$tmp/bin/i3-msg"

cat >"$tmp/bin/sleep" <<'EOF'
#!/usr/bin/env sh
exit 0
EOF
chmod +x "$tmp/bin/sleep"

PATH="$tmp/bin:$PATH"
export PATH
HOME="$tmp/home"
export HOME
XDG_RUNTIME_DIR="$tmp/runtime"
export XDG_RUNTIME_DIR

# shellcheck source=lib_wm.sh
. "$repo/home/dot_local/lib/lib_wm.sh"
# shellcheck source=lib_scratchpad.sh
. "$repo/home/dot_local/lib/lib_scratchpad.sh"

# Backend selection.
SWAYSOCK=/run/sway.sock
I3SOCK=/run/sway.sock
assert_eq "sway wins when both sockets are set" sway "$(wm_backend)"
unset SWAYSOCK
assert_eq "i3 is selected from I3SOCK" i3 "$(wm_backend)"
unset I3SOCK
DISPLAY=:0
assert_eq "i3 is selected from DISPLAY" i3 "$(wm_backend)"
unset DISPLAY
assert_eq "no backend outside a session" "" "$(wm_backend 2>/dev/null || true)"
WM_BACKEND=i3
assert_eq "WM_BACKEND overrides detection" i3 "$(wm_backend)"
unset WM_BACKEND

# scratchpad_state and scratchpad_dispatch against each fixture.
dispatch() {
	t_backend=$1
	t_state=$2
	unset SWAYSOCK I3SOCK DISPLAY
	if [ "$t_backend" = sway ]; then
		SWAYSOCK=/run/sway.sock
	else
		I3SOCK=/run/i3.sock
	fi
	if [ "$t_state" = absent ]; then
		t_marks='[]'
	else
		t_marks='["drop_term"]'
	fi
	: >"$tmp/log"
	FAKE_TREE="$repo/tests/wm/fixtures/tree-$t_state.json" \
		FAKE_MARKS="$t_marks" \
		FAKE_LOG="$tmp/log" \
		scratchpad_dispatch drop_term >/dev/null 2>&1 || true
	cat "$tmp/log"
}

state_of() {
	t_backend=$1
	t_state=$2
	unset SWAYSOCK I3SOCK DISPLAY
	if [ "$t_backend" = sway ]; then
		SWAYSOCK=/run/sway.sock
	else
		I3SOCK=/run/i3.sock
	fi
	FAKE_TREE="$repo/tests/wm/fixtures/tree-$t_state.json" scratchpad_state drop_term
}

for backend in sway i3; do
	assert_eq "$backend hidden state" hidden "$(state_of "$backend" hidden)"
	assert_eq "$backend visible state" visible "$(state_of "$backend" visible)"
	assert_eq "$backend focused state" focused "$(state_of "$backend" focused)"
	assert_eq "$backend absent state" absent "$(state_of "$backend" absent)"

	assert_contains "$backend hidden shows" "scratchpad show" "$(dispatch "$backend" hidden)"
	assert_contains "$backend visible focuses" "] focus" "$(dispatch "$backend" visible)"
	assert_contains "$backend focused hides" "move scratchpad" "$(dispatch "$backend" focused)"
	assert_eq "$backend absent acts on nothing" "" "$(dispatch "$backend" absent)"
done

# End-to-end through the deployed toggle entry.
toggle() {
	t_backend=$1
	t_state=$2
	t_marks=$3
	unset SWAYSOCK I3SOCK DISPLAY
	if [ "$t_backend" = sway ]; then
		SWAYSOCK=/run/sway.sock
		export SWAYSOCK
	else
		I3SOCK=/run/i3.sock
		export I3SOCK
	fi
	: >"$tmp/log"
	FAKE_TREE="$repo/tests/wm/fixtures/tree-$t_state.json" \
		FAKE_MARKS="$t_marks" \
		FAKE_LOG="$tmp/log" \
		sh "$repo/home/dot_local/bin/executable_toggle-drop-term" >/dev/null 2>&1 || true
	unset SWAYSOCK I3SOCK
	cat "$tmp/log"
}

assert_contains "toggle sway hidden shows" "scratchpad show" "$(toggle sway hidden '["drop_term"]')"
assert_contains "toggle sway visible focuses" "] focus" "$(toggle sway visible '["drop_term"]')"
assert_contains "toggle sway focused hides" "move scratchpad" "$(toggle sway focused '["drop_term"]')"
assert_contains "toggle sway absent spawns" "exec kitty --title=drop_term" "$(toggle sway absent '[]')"
assert_contains "toggle i3 absent spawns" "exec --no-startup-id kitty --name scratchpad_term" "$(toggle i3 absent '[]')"
# Existence comes from the marks, so a launch never pays for the tree scan.
assert_contains "toggle i3 absent marks spawns despite tree" "exec --no-startup-id kitty --name scratchpad_term" "$(toggle i3 visible '[]')"

# Picker dispatch, rendered the way chezmoi deploys it.
if command -v chezmoi >/dev/null 2>&1; then
	chezmoi --source "$repo" execute-template \
		-f "$repo/home/dot_local/lib/lib_pick.sh.tmpl" >"$tmp/home/.local/lib/lib_pick.sh"
	# shellcheck source=lib_pick.sh
	. "$tmp/home/.local/lib/lib_pick.sh"

	cat >"$tmp/bin/fuzzel" <<'EOF'
#!/usr/bin/env sh
cat >/dev/null
printf '%s\n' "${FAKE_PICK:-choice}"
EOF
	chmod +x "$tmp/bin/fuzzel"
	assert_eq "fuzzel selection" choice "$(FAKE_PICK=choice pick_menu prompt placeholder one two)"
	rm -f "$tmp/bin/fuzzel"

	# The real fuzzel may still be installed, so the fallback runs with a
	# PATH that holds only the fake rofi.
	mkdir -p "$tmp/rofi-bin"
	cat >"$tmp/rofi-bin/rofi" <<'EOF'
#!/bin/sh
while IFS= read -r line; do :; done
printf '%s\n' "${FAKE_PICK:-choice}"
EOF
	chmod +x "$tmp/rofi-bin/rofi"
	assert_eq "rofi fallback" choice "$(PATH="$tmp/rofi-bin" FAKE_PICK=choice pick_menu prompt placeholder one two)"
	assert_eq "empty option list" "" "$(pick_menu prompt placeholder 2>/dev/null || true)"
else
	printf '[SKIP] picker checks (chezmoi not installed)\n'
fi

if [ "$failures" -ne 0 ]; then
	printf '%s failure(s)\n' "$failures"
	exit 1
fi
printf 'all checks passed\n'
