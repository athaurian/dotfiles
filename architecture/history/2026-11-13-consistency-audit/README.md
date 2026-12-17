# Consistency audit — working notes

> Status 2026-11-13: the audit is complete. This directory is retained as
> history; the only open items are B-6, B-7, and B-8 in
> [`08-improvement-backlog.md`](08-improvement-backlog.md), all optional.

Scratch directory. `notes/` is gitignored; nothing here is tracked.

These notes compile every finding produced by the main agent and four
subagent audits during the repo-wide consistency review. The user asked for
one commit for the scratchpad family (see `01-scratchpad-commit.md`) and a
priority-ordered plan for the rest.

## Resume instructions

1. **Open [`08-improvement-backlog.md`](08-improvement-backlog.md) first.** It
   is the live queue: items, evidence, steps, verification and caveats.
2. For anything the audit itself touched, read the tier file for that item and
   `07-verification-log.md` before trusting it: the log records what was
   executed versus only read, and which subagent claims were disproved.

## Open work (2026-11-10)

Tiers 0-4 are complete. The next queue is in
[`08-improvement-backlog.md`](08-improvement-backlog.md); the summary table:

| ID  | Item                                                                       | Effort | State    |
| --- | -------------------------------------------------------------------------- | ------ | -------- |
| O-1 | Commit the launcher-dim and `meta/` tooling work                           | —      | done     |
| O-2 | Refresh the stale launcher screenshots                                     | —      | done     |
| O-3 | Recapture the dimmed picker after the corner fix (`make shots`, ask first) | —      | done     |
| B-1 | Merge the waybar/polybar MPRIS twins                                       | medium | done     |
| B-2 | Rewrite `wlsunset-location` in Python                                      | medium | done     |
| B-3 | Deduplicate the Catppuccin override block                                  | small  | done     |
| B-4 | Replace `acquire_lock` with `flock`                                        | medium | done     |
| B-5 | Split the CI checks job                                                    | medium | done     |
| B-6 | Split `executable_sw` into modules                                         | large  | optional |
| B-7 | Share the updates core between bars                                        | small  | optional |
| B-8 | Drive the captures from one manifest                                       | small  | optional |
| B-9 | Record the palette-mode contract once                                      | tiny   | done     |

The "Closed by decision" section of that file lists what not to reopen.

## Item format

```
- [ ] **T0-3** Title — description. `file:line`. status: verified | reported
```

Status meanings:

- `verified` — executed by the agent, result recorded in `07-verification-log.md`.
- `reported` — read by an agent from source, not independently executed.

Backlog items in `08-improvement-backlog.md` reuse the checkbox format with
their own IDs (`O-*` for operational, `B-*` for code) and add a `State:` line.

## Progress (2026-11-08)

Landed, oldest first. The working tree is clean and the applied configuration
matches the source (`chezmoi diff` is empty).

**Nothing from this audit has been pushed on purpose.** `origin/main` is still at
`3e37c56` (2026-11-06), so the new CI job in T0-1 has never actually run; every
target it calls was executed locally instead (see `07-verification-log.md`).
Push when you want the workflow verified.

| Order | Commit                                                                                 | Items                                |
| ----- | -------------------------------------------------------------------------------------- | ------------------------------------ |
| 1     | `chore: ignore the notes/ scratch directory`                                           | T0-9                                 |
| 2     | `fix(wm): identify scratchpad windows by class and cycle topgrade`                     | S-1 to S-9, T1-9                     |
| 3     | `style(favicon): use the Great Vibes monogram`                                         | — (a real change, not an audit item) |
| 4     | `fix(ruff): exempt the polybar script paths from EXE001`                               | T0-7                                 |
| 5     | `test(shell): check the shell scripts and the rendered templates`                      | T0-2, T0-3                           |
| 6     | `test(nvim): check the Lua sources and assert the palette probes`                      | T0-4, T0-5, T0-6                     |
| 7     | `test(calibre): wire the drive-sync test into a target`                                | T0-8                                 |
| 8     | `ci: run the check targets on every push`                                              | T0-1                                 |
| 9     | `fix(sway): make the lock script survive a signal and a second locker`                 | T1-1, T1-2, T1-3, T1-4               |
| 10    | `fix(waybar): time out the dunst calls and read the pause level safely`                | T1-5                                 |
| 11    | `fix(i3): take the idle timings from one place`                                        | T1-13, T2-13                         |
| 12    | `fix(wm): hold the scratchpad lock until the window mark appears`                      | T1-11, T1-12                         |
| 13    | `fix(i3): toggle the password manager through a script`                                | T1-6, T1-7, T1-8                     |
| 14    | `fix(mpris): render the same label on both status bars`                                | T1-14, T1-15, T1-16                  |
| 15    | `fix(polybar): match waybar's update poll interval`                                    | T1-17                                |
| 16    | `fix(i3): give the file chooser the same border as sway's`                             | T1-21                                |
| 17    | `fix(i3): give the confirmation menu rofi's row count`                                 | T1-22                                |
| 18    | `fix(sway): report a failed capture instead of failing silently`                       | T1-23, T1-26                         |
| 19    | `fix(updates): surface a failed backend check on both bars`                            | T1-24                                |
| 20    | `fix(wm): keep a failed topgrade on screen and skip the poke`                          | T1-25                                |
| 21    | `fix(refs): fail the fetch when the download breaks`                                   | T1-27                                |
| 22    | `fix(sway): parse the idle notification id the same way everywhere`                    | T1-28                                |
| 23    | `fix(chezmoi): fail instead of skipping when uv is missing`                            | T1-29                                |
| 24    | `fix(palette-mode): report a usage error with the shared exit code`                    | T1-30                                |
| 25    | `refactor(scripts): share the runtime helpers in one place`                            | T2-1, T2-2, T2-3, T2-4, T2-5, T2-7   |
| 26    | `refactor(notify): send the idle and dnd notices from one helper`                      | T2-6, T2-8                           |
| 27    | `refactor(themes): read the theme names from the data file`                            | T2-9                                 |
| 28    | `refactor(aliases): drop the redundant keepassxc alias`                                | T2-10                                |
| 29    | `refactor(vesktop): take the quickCss fonts from the data file`                        | T2-11 (vesktop half)                 |
| 30    | `test(fonts): assert the docs site uses the configured fonts`                          | T2-11 (zensical half)                |
| 31    | `docs(chezmoi): cross-reference the hostname selection rule`                           | T2-15                                |
| 32    | `refactor(wm): name the scratchpad identity the same way everywhere`                   | T3-1, T3-2, T3-3                     |
| 33    | `chore(chezmoi): drop the template suffix from plain files`                            | T3-6                                 |
| 34    | `refactor(gtk): take the home paths from chezmoi data`                                 | T3-7, T3-8, T3-21                    |
| 35    | `chore(git): normalize the file modes to the repo default`                             | T3-9                                 |
| 36    | `refactor(shell): use the POSIX dialect and one shebang everywhere`                    | T3-10, T3-11, T3-12, T3-13           |
| 37    | `docs(lib): record the pid read-back invariant`                                        | T3-16                                |
| 38    | `fix(systemd): drop the dead i3 session references`                                    | T3-18                                |
| 39    | `chore(chezmoi): keep the test suites out of the applied config`                       | T3-20                                |
| 40    | `docs(palette): link the LUT palette reference`                                        | T3-25 (`lut-palette.md` half)        |
| 41    | `chore(make): wire the capture script into a target`                                   | T3-27, T3-29 (`python3 -u` half)     |
| 42    | `e1ace44 refactor(shell): spell the stdin redirect like the rest of the repo`          | T3-17                                |
| 43    | `0361349 chore(make): run the executable fetcher directly`                             | T3-29 (`fetch-refs.sh` half)         |
| 44    | `6bcd397 chore(make): move the social recipe into a shots script`                      | T3-28                                |
| 45    | `caf30af chore(lint): lint both gitignored root docs`                                  | T3-30                                |
| 46    | `99f9f5c docs(palette): correct the palette and Makefile claims`                       | T4-1, T4-3, T4-4, T4-7, T4-8         |
| 47    | `8fac9a1 docs(index): drop the over-claim from the home page`                          | T4-2, T4-16                          |
| 48    | `e6e06ba docs(keybindings): mark the clipboard picker as thinkpad-only`                | T4-15                                |
| 49    | `b814c68 docs(machines): record the one-machine components and capture paths`          | T4-17, T4-18, T4-19                  |
| 50    | `da612f9 docs(screenshots): link the capture reference and qualify the focused window` | T3-25 (`shots.md` half), T4-20       |
| 51    | `920f646 docs(statusbar): record the update check contract`                            | T4-22                                |
| 52    | `fa9a6ba chore(palette): drop the stale chroma rationale from the data`                | T4-6                                 |

**Tiers 0, 1, 2, and 3 are complete.** Tier 2: 14 items fixed across 7 commits
and T2-12 closed with a recorded reason (the two neko logos are different
renderings, each read whole by its own program). `T2-13` and `T2-14` landed
earlier with T1-13 and T1-14. Tier 3: 23 items fixed across 12 commits (T3-14 had
already landed with the Tier 0 shell check), and T3-4, T3-5, T3-15, T3-19, T3-22,
T3-23, T3-24, T3-26 closed with recorded reasons; T3-17's fourth suppress-error
spelling was disproved.

**Tier 4 is complete:** 14 items fixed across 8 commits (T4-12 had landed with
Tier 0), and 19 items verified accurate with no action. Three of the Tier 4
commits also carried the tail of Tier 3, because one file held more than one
change — see the note under the table in `06-tier-4-docs-vs-implementation.md`.

**All four tiers are complete.** 14 items across Tiers 2 and 4 were closed with
recorded reasons rather than changes, and three audit claims were disproved
(T1-19, T3-17's fourth spelling, and T4-19's "one side is interactive").

The commits were held up for a while by GPG signing: `git commit` failed with
"gpg: signing failed: Timeout" until the key's passphrase was cached in the
agent. Once unlocked, all 11 remaining commits were made one file at a time with
normal signing (`%G?` is `G` for every one). Nothing was ever committed with
`--no-gpg-sign`, because `commit.gpgsign` is a deliberate repository setting.

Useful facts for the next session:

- The host is `thinkpad` under sway. `home/.chezmoiignore` excludes
  `.config/i3`, so every i3 change can only be render-validated here
  (`chezmoi execute-template -f <file>`); `make check-config` skips i3 for the
  same reason.
- The active palette mode is **dark**, not light (the first pass recorded light;
  `~/.local/state/palette-mode` says dark and the deployed GTK settings agree).
  `make palette MODE=light` renders the light data without touching the
  destination, so it is the safe way to check both modes — restore dark
  afterwards.
- `chezmoi apply` also deploys the rendered `run_onchange_*` scripts to
  `~/.chezmoiscripts/` and runs them from there, so an apply can restart bars or
  reload the compositor when a script's rendered content changes. The onboarding
  script also runs `pacman -T` and would install missing packages; check
  `pacman -T` first if a password prompt would be a problem.
- `chezmoi apply` does **not** delete destination files that left the source
  state (verified with a probe file). Removing a file from the source tree needs
  a manual `rm` on hosts that already have it deployed.
- New checks that rely on the applied desktop or Neovim configuration
  (`check-config`, `check-probe`) stay local; CI runs only the headless targets.
- For shell work, use `make check-shell` (shellcheck + shfmt through
  `uv run --with`), which also renders and parses every `*.sh.tmpl`.

## Tier summary

| Tier | File                                  | Theme                                                | State                                                                                     |
| ---- | ------------------------------------- | ---------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| —    | `01-scratchpad-commit.md`             | The one approved commit                              | done (all 9 items + its 4-point verification)                                             |
| 0    | `02-tier-0-the-net.md`                | Checks that exist but are not wired — the root cause | complete (9/9)                                                                            |
| 1    | `03-tier-1-behavioral-defects.md`     | Real defects, user-visible                           | complete (31/31; 4 closed with recorded reasons)                                          |
| 2    | `04-tier-2-sources-of-truth.md`       | Duplicated literals and copied helpers               | complete (14/15 fixed; T2-12 closed with a reason)                                        |
| 3    | `05-tier-3-naming-and-structure.md`   | Naming, idiom, structure                             | complete (23 fixed across 9 commits + 1 Tier 0; 8 closed with reasons; 1 claim disproved) |
| 4    | `06-tier-4-docs-vs-implementation.md` | Documentation claims the code contradicts            | complete (14 fixed; T4-12 landed in Tier 0; 19 verified-accurate with no action)          |
| —    | `07-verification-log.md`              | What was run, and what was disproved                 | twelve passes recorded                                                                    |

## Fix notes

- [`09-launcher-corner-shadow.md`](09-launcher-corner-shadow.md) — why the
  dimmed launcher's corners looked square, the pixel-level repro, the root
  cause in `layer_effects`, and the one-line fix (`d044b3d`).
- [`10-x11-launcher-dim.md`](10-x11-launcher-dim.md) — the i3 counterpart of
  `launcher_dim`: why picom cannot dim behind override-redirect rofi, how the
  sheet is stacked, and why it reads the dock struts instead of
  `_NET_WORKAREA`.
- [`11-picom-shadow-centering.md`](11-picom-shadow-centering.md) — why picom's
  shadows sat down-right by the shadow radius, and why centering needs a
  negative offset equal to the radius (`b1b6a4e`).
- [`12-wayland-launcher-dim-sync.md`](12-wayland-launcher-dim-sync.md) — why the
  Wayland dim landed two frames before fuzzel, and how it now waits for the
  launcher's layer surface to map (`fa4befa`).

## Standing constraints from AGENTS.md

- Write commit headers only, never bodies. Conventional Commits with a scope.
- Smallest change that fixes a real problem.
- Do not preserve historical behavior or rationale the current implementation no
  longer requires.
- Do not remove template-bearing trigger lines from
  `home/.chezmoiscripts/run_onchange_*.tmpl`.
- Do not enable the Neovim inactive-window background that makes transparent
  surfaces opaque.
- Preserve the current Topgrade and MIME-default target paths unless their
  supported lookup behavior changes.
- Wayland-dependent user services must start only after the compositor session
  has established the required environment.
- `~/.fehbg` is generated by `sw`, not managed by chezmoi.
- Idle services are coordinated by the lock script; inspect that control flow
  before changing either unit.
- `ly` starts the graphical session; its system configuration is outside this
  repository.
- `meta/palette.toml` is the palette source of truth: update it, run
  `make palette`, verify consumers, run checks. Do not hand-edit generated data.
