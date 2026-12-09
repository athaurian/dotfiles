#!/usr/bin/env sh
# Shared window manager helpers for the session scripts. Source this file.
# Do not run it directly.
#
# Sway exports both SWAYSOCK and I3SOCK for i3 compatibility, so SWAYSOCK is
# checked first. i3 exports only I3SOCK. WM_BACKEND overrides the detection
# for tests.

wm_backend() {
	if [ -n "${WM_BACKEND:-}" ]; then
		printf '%s\n' "$WM_BACKEND"
	elif [ -n "${SWAYSOCK:-}" ]; then
		printf 'sway\n'
	elif [ -n "${I3SOCK:-}" ] || [ -n "${DISPLAY:-}" ]; then
		printf 'i3\n'
	else
		return 1
	fi
}

# wm_msg ARGUMENT... sends one IPC message to the running window manager.
wm_msg() {
	case "$(wm_backend)" in
	sway) swaymsg "$@" ;;
	i3) i3-msg "$@" ;;
	*) return 1 ;;
	esac
}

# wm_exec COMMAND starts a command through the window manager.
wm_exec() {
	case "$(wm_backend)" in
	sway) swaymsg exec "$1" ;;
	# i3-msg parses its own options before the message, so a bare
	# --no-startup-id argument is rejected there. Send the whole i3 command
	# as one message argument instead.
	i3) i3-msg "exec --no-startup-id $1" ;;
	*) return 1 ;;
	esac
}

# wm_exit ends the running window manager.
wm_exit() {
	case "$(wm_backend)" in
	sway) swaymsg exit ;;
	i3) i3-msg exit ;;
	*) return 1 ;;
	esac
}

# wm_session_target prints the systemd target of the running session.
wm_session_target() {
	case "$(wm_backend)" in
	sway) printf 'sway-session.target\n' ;;
	i3) printf 'i3-session.target\n' ;;
	*) return 1 ;;
	esac
}
