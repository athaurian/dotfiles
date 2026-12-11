#!/usr/bin/env bash
set -euo pipefail

readonly service='calibre-server.service'
readonly calibre='/usr/bin/calibre'
restore_service=0

fail() {
	printf 'calibre-desktop: %s\n' "$1" >&2
}

restore_service_state() {
	local status=$?
	trap - EXIT
	if ((restore_service)); then
		if ! systemctl --user start "$service"; then
			fail "could not restart $service"
			exit 1
		fi
	fi
	exit "$status"
}

trap restore_service_state EXIT

if systemctl --user is-active --quiet "$service"; then
	restore_service=1
	if ! systemctl --user stop "$service"; then
		fail "could not stop $service"
		exit 1
	fi
fi

"$calibre" "$@"
