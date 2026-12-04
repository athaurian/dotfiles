#!/usr/bin/env sh
set -eu

# shellcheck source=lib_session.sh
. "$HOME/.local/lib/lib_session.sh"

# Skip when there is no state file or the saved state has no restorable
# content.
if ! session_has_restorable; then
	exit 0
fi

. "$(dirname -- "$0")/lib_confirm.sh"

choice=""
if command -v fuzzel >/dev/null 2>&1; then
	choice="$(confirm_menu --timeout 3 "restore previous session? " "Enter=restore, Esc=start fresh" restore "start fresh")" || choice=""
else
	notify-send -a session-restore -u critical "fuzzel not found" "starting fresh" 2>/dev/null || true
fi

if [ "$choice" = "restore" ]; then
	session_restore
fi
