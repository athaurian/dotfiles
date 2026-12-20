# Session manager

The session-manager tool preserves application windows, workspace layouts, and
terminal working directories across graphical sessions. Power off, reboot, and
logout save a snapshot before running. The next login uses that snapshot to
restore the session or start fresh.

Snapshots are stored under `$XDG_STATE_HOME`, which defaults to
`~/.local/state`.

## Save outcomes

The power menu treats save failures, empty sessions, and suspend differently.

| Condition            | Behavior                                                                                                                                                                                                                                                      |
| :------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Save fails           | The action is canceled, and a desktop notification is shown when a notifier is available                                                                                                                                                                      |
| Session is empty     | The previous snapshot is retained, and the action continues                                                                                                                                                                                                   |
| Suspend is requested | No snapshot is written. On `thinkpad`, [Sway](../glossary.md#sway) locks the screen first and cancels suspend when `swaylock` is not running after a one-second readiness check. On `optiplex`, `xss-lock --transfer-sleep-lock` locks the screen for suspend |

## Restore at login

Restoration reconstructs the saved workspaces and layouts. Floating windows also
recover their saved positions. When the snapshot contains no restorable content,
login skips the prompt and starts a fresh session. Otherwise, the per-machine
picker described in [Session restore](pickers.md#session-restore) presents the
restore choice.

The prompt has two explicit responses and a three-second timeout.

| Input or event              | Result                     |
| :-------------------------- | :------------------------- |
| `Enter`                     | Restores the saved session |
| `Esc`                       | Starts a fresh session     |
| Three seconds without input | Starts a fresh session     |

The [session-manager README](https://github.com/athaurian/session-manager)
documents supported applications and direct command-line use.
