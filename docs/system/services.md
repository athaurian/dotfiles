# Background services

Background daemons run as [user units](../glossary.md#systemd-user-unit) instead
of bare `exec` lines in the window manager configuration.

| Property        | User unit                       | Bare `exec` line             |
| :-------------- | :------------------------------ | :--------------------------- |
| Restart policy  | Declared per unit               | None                         |
| Log stream      | Per unit, through the journal   | None per daemon              |
| Source location | `home/dot_config/systemd/user/` | Window manager configuration |

## Design choices

Three mechanisms solve distinct startup and session problems. The table names
each one, and the sections below explain the constraint it resolves.

| Choice                       | Units involved                                                 | Mechanism                                                                                       |
| :--------------------------- | :------------------------------------------------------------- | :---------------------------------------------------------------------------------------------- |
| Non-blocking session startup | `sway-session.target`, `i3-session.target`                     | The window manager starts the [session target](../glossary.md#session-target) with `--no-block` |
| Split idle timers            | `swayidle-unlocked.service`, `swayidle-locked.service`         | Separate timeouts for unlocked and locked sessions                                              |
| Generated night-light data   | `wlsunset.service`, `redshift.service`, `wlsunset-env.service` | A oneshot unit writes coordinates before the daemons start                                      |

### Non-blocking session startup

By default, starting a unit returns only after the target and the units it pulls
in finish starting. Both [Sway](../glossary.md#sway) and [i3](../glossary.md#i3)
run the start command during their own initialization, and a slow or
network-dependent user unit would delay the first interactive frame. They start
their session targets without blocking instead. The job is queued and the start
command finishes at once, which decouples startup latency from the readiness of
optional services.

### Split idle timers

Normal blanking and locked-screen blanking do different jobs, so they use
separate units.

| Unit                        | Timeout                                                |
| :-------------------------- | :----------------------------------------------------- |
| `swayidle-unlocked.service` | Normal screen-blanking timeout                         |
| `swayidle-locked.service`   | Short [DPMS](../glossary.md#dpms) timeout while locked |

Normal blanking must not interrupt work, but a locked screen can power off
quickly. With separate units, the lock script can stop one and start the other
without changing the normal idle policy. Toggling the idle inhibitor pauses
normal blanking during video playback or long builds, and the locked-screen
timeout stays in effect. On the [X11](../glossary.md#x11) profile, the idle
toggle script restores timeout values that I maintain by hand in
`home/.chezmoidata.toml`.

### Generated night-light data

A daemon that requires coordinates must not do the lookup itself, because that
would add a geolocation request to its startup path. A separate
[oneshot unit](../glossary.md#oneshot-unit) produces the coordinates, and the
daemons are ordered after it and read its output from the environment. The
lookup logic stays in one place instead of in each daemon.

| Element     | Mechanism                                           |
| :---------- | :-------------------------------------------------- |
| Producer    | `wlsunset-env.service`, running `wlsunset-location` |
| Hand-off    | `~/.config/wlsunset.env`                            |
| Dependency  | `Wants=wlsunset-env.service` in each daemon         |
| Ordering    | `After=` that unit in each daemon                   |
| Consumption | `EnvironmentFile=` in each daemon                   |

Location sources and their order are under
[`wlsunset-location`](tools.md#wlsunset-location). The oneshot does the lookup,
and the daemons make no network request.

## Unit overview

| Unit                               | Machine    | Purpose                                                                                     |
| :--------------------------------- | :--------- | :------------------------------------------------------------------------------------------ |
| `awww-daemon.service`              | `thinkpad` | Wallpaper daemon used by [`sw`](../desktop/wallpapers.md)                                   |
| `cliphist.service`                 | `thinkpad` | Watches the [Wayland](../glossary.md#wayland) clipboard (`wl-paste --watch cliphist store`) |
| `polkit-agent.service`             | Both       | Authentication agent (`wrapper-polkit`)                                                     |
| `syncthing.service`                | Both       | Starts the distro-provided Syncthing user unit                                              |
| `swayidle-unlocked.service`        | `thinkpad` | Normal session idle and lock timeouts                                                       |
| `swayidle-locked.service`          | `thinkpad` | Short DPMS display-off timeout while locked                                                 |
| `wlsunset.service`                 | `thinkpad` | Color-temperature adjustment using generated data                                           |
| `redshift.service`                 | `optiplex` | Color-temperature adjustment using generated data                                           |
| `wlsunset-env.service`             | Both       | Generates `~/.config/wlsunset.env` for `wlsunset` and `redshift`                            |
| `calibre-sync.service` / `.timer`  | `thinkpad` | Syncs `~/Library` to Google Drive (see [Calibre sync](calibre-sync.md))                     |
| `calibre-sync-netmon.service`      | `thinkpad` | Starts a sync shortly after NetworkManager reconnects                                       |
| `chezmoi-drift.service` / `.timer` | Both       | Classifies configuration drift and feeds the status bar                                     |

## Drift monitoring

`chezmoi-drift.service` runs on a 15-minute timer and classifies how the
deployed files differ from the source tree. It writes one state file and
notifies only when the set of drifted items changes, which is why an unresolved
item doesn't repeat on every run. Both status bars read the state file and open
the review menu on click. [Tools](tools.md#chezmoi-drift) lists the categories
and commands.

## Inspecting units

The status, log, and restart commands are shared with the failure workflow in
[Inactive user service](../troubleshooting.md#inactive-user-service).
