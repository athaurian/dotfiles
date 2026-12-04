#!/usr/bin/env sh
# Shared helpers for the session scripts. Source this file. Do not run it
# directly. The callers run with `set -eu`, so the wrappers absorb the
# expected exit codes and report a plain success or failure.

session_manager="$HOME/.local/bin/session-manager"

# session_notify SUMMARY BODY attempts a critical desktop notification. Try
# notify-send and then dunstify, each under a two-second timeout, so a missing
# or hung notifier cannot block the action.
session_notify() {
	session_notify_summary=$1
	session_notify_body=$2
	if command -v notify-send >/dev/null 2>&1; then
		if timeout 2 notify-send -a session-manager -u critical \
			"$session_notify_summary" "$session_notify_body" 2>/dev/null; then
			return 0
		fi
	fi
	if command -v dunstify >/dev/null 2>&1; then
		timeout 2 dunstify -a session-manager -u critical \
			"$session_notify_summary" "$session_notify_body" 2>/dev/null || true
	fi
}

# session_save saves the current session. Exit 3 means the session was empty,
# so the previous snapshot stays in place and the action can continue.
session_save() {
	session_save_status=0
	"$session_manager" save --quiet || session_save_status=$?
	case "$session_save_status" in
	0 | 3) return 0 ;;
	*)
		session_notify "Session save failed" "The action was cancelled."
		return 1
		;;
	esac
}

# session_has_restorable returns 0 when the saved session has restorable
# content.
session_has_restorable() {
	"$session_manager" has-session >/dev/null 2>&1
}

# session_restore restores the saved session.
session_restore() {
	"$session_manager" restore
}
