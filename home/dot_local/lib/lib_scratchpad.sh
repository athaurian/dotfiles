#!/usr/bin/env sh
# Shared scratchpad helpers for the session scripts. Source lib_wm.sh first.
# Do not run this file directly.

# scratchpad_state MARK prints absent, hidden, visible, or focused for the
# window carrying MARK. A scratchpad window is hidden while it lives under
# the __i3_scratch workspace and visible once it is shown on a real one.
scratchpad_state() {
	scratch_tree=$(wm_msg -t get_tree 2>/dev/null) || return 1
	scratch_found=$(
		printf '%s\n' "$scratch_tree" | jq -r --arg mark "$1" '
def scan($hidden):
  (if (.type? == "workspace" and .name? == "__i3_scratch") then true else $hidden end) as $h
  | (if ((.marks // []) | index($mark)) != null and (.window? != null or .app_id? != null)
     then (if .focused? == true then "focused" elif $h then "hidden" else "visible" end)
     else empty end),
    ((.nodes // [])[] | scan($h)),
    ((.floating_nodes // [])[] | scan($h));
scan(false)' | head -n 1
	)
	printf '%s\n' "${scratch_found:-absent}"
}

# scratchpad_has MARK succeeds while MARK exists, hidden or visible.
scratchpad_has() {
	wm_msg -t get_marks 2>/dev/null | grep -qF "\"$1\""
}

# scratchpad_show MARK shows a hidden window, centered.
scratchpad_show() {
	wm_msg "[con_mark=$1] scratchpad show, resize set width 75 ppt height 70 ppt, move position center" >/dev/null 2>&1 || true
}

# scratchpad_focus MARK focuses and raises a visible window.
scratchpad_focus() {
	wm_msg "[con_mark=$1] focus" >/dev/null 2>&1 || true
}

# scratchpad_hide MARK sends a visible window back to the scratchpad.
scratchpad_hide() {
	wm_msg "[con_mark=$1] move scratchpad" >/dev/null 2>&1 || true
}

# scratchpad_dispatch MARK shows, focuses, or hides the marked window.
# Returns 1 when the window does not exist, so the caller can spawn it.
# The mark check is one small IPC query. The full tree scan runs only when
# the window exists, so a launch pays no tree-scan cost. A failed tree query
# does nothing rather than risk a duplicate window.
scratchpad_dispatch() {
	scratchpad_has "$1" || return 1
	scratch_state=$(scratchpad_state "$1") || scratch_state=unknown
	case "$scratch_state" in
	focused) scratchpad_hide "$1" ;;
	visible) scratchpad_focus "$1" ;;
	hidden) scratchpad_show "$1" ;;
	absent) return 1 ;;
	esac
	return 0
}
