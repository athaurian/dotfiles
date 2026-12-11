#!/usr/bin/env sh
# Shared lock helpers for the i3 and sway lock scripts. Source lib_runtime.sh
# first. Do not run this file directly.

# lock_notify MESSAGE warns that the screen is about to lock. The timeout
# keeps a hanging notifier from blocking suspend.
lock_notify() {
	lock_notify_message=$1
	timeout 2 notify-send -a lock -u low -t 2500 "$lock_notify_message" || true
	sleep 2.5
}

# lock_pause_dunst raises the dunst pause level and remembers the previous
# one for lock_resume_dunst. A second locker must not save the level, or it
# would capture the raised 100 and leave dunst stuck there after unlock.
lock_pause_dunst() {
	lock_pause_file="$(runtime_dir)/dunst_pause_before_lock"
	lock_pause_owner=0
	if [ ! -f "$lock_pause_file" ]; then
		timeout 2 dunstctl get-pause-level 2>/dev/null >"$lock_pause_file" || echo 0 >"$lock_pause_file"
		lock_pause_owner=1
	fi
	timeout 2 dunstctl set-pause-level 100 2>/dev/null || true
}

# lock_resume_dunst restores the saved pause level and closes the notices
# raised while the screen was locked.
lock_resume_dunst() {
	if [ "$lock_pause_owner" -eq 1 ]; then
		lock_restore_level=0
		if [ -f "$lock_pause_file" ]; then
			lock_restore_level=$(state_digits "$(cat "$lock_pause_file" 2>/dev/null || true)")
			[ -n "$lock_restore_level" ] || lock_restore_level=0
			rm -f "$lock_pause_file"
		fi
		timeout 2 dunstctl set-pause-level "$lock_restore_level" 2>/dev/null || true
		timeout 2 dunstctl close-all 2>/dev/null || true
	fi
}

# lock_blur_image IMAGE scales and dims the background screenshot in place.
lock_blur_image() {
	lock_image=$1
	if command -v magick >/dev/null 2>&1; then
		timeout 3 magick "$lock_image" -scale 33% -blur 0x8 -fill black -colorize 20% "$lock_image" 2>/dev/null || true
	elif command -v convert >/dev/null 2>&1; then
		timeout 3 convert "$lock_image" -scale 33% -blur 0x8 -fill black -colorize 20% "$lock_image" 2>/dev/null || true
	fi
}
