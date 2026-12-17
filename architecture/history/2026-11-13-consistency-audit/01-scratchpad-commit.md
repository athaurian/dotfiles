# The one approved commit — scratchpad family

One commit, as the user decided. The findings here are one problem, not four:
**scratchpad windows identify themselves by title instead of by class, and
`topgrade_term` was omitted from the cycle filter.**

Suggested header: `fix(wm): identify scratchpad windows by class and cycle topgrade`

## Scope

- [x] **S-1** Move sway `drop_term` from title matching to a unique class.
      `for_window [app_id="kitty" title="drop_term"]` matches by substring, so any
      kitty window whose title contains `drop_term` takes the mark and hijacks the
      toggle. `home/dot_config/sway/config.tmpl:152`. status: verified (substring
      matching proven by probe earlier in session).

- [x] **S-2** Move sway `clipboard_term` from title matching to a unique class,
      same defect class. `home/dot_config/sway/config.tmpl:157`. status: reported.

- [x] **S-3** Retire the comment that blesses title matching.
      `home/dot_config/sway/config.tmpl:151` — "Every kitty window carries the same
      app_id, so these rules match on title." This is the anti-pattern, not an
      invariant. status: verified.

- [x] **S-4** Add `not_topgrade_term` to the sway `cyclable` predicate.
      `home/dot_config/sway/scripts/executable_cycle_scratchpad.sh:12-15`. Without
      it, `$mod+minus` cycles into the topgrade terminal. status: verified (jq
      predicate executed against a synthetic `__i3_scratch` tree; result:
      `topgrade_term` and `my-own-window` were the only cyclable set).

- [x] **S-5** Add `not_topgrade_term` to the i3 `cyclable` predicate.
      `home/dot_config/i3/scripts/executable_cycle_scratchpad.sh:12-14`. status:
      verified (same jq execution; i3 also lacked a `clipboard_term` guard, but i3
      has no such rule so it is moot).

- [x] **S-6** `sway/scripts/executable_toggle_drop_term.sh:4,20` — spawn with a
      unique class (`kitty --class=drop_term --title=drop_term`) to match S-1.
      status: reported.

- [x] **S-7** `sway/scripts/executable_toggle_clipboard.sh:5` — document or set
      the class the picker window carries, to match S-2. status: reported.

- [x] **S-8** Keep the ASD-STE100 comment style already applied to the topgrade
      script and rule. Plain phrasing, approved vocabulary, no "otherwise"/"takes
      it". status: verified (style agreed with the user in-session).

- [x] **S-9** Docs: `docs/keybindings.md:26,32-34` already cover `$mod+minus`
      and the scratchpad paragraph. Re-read after the change to confirm the
      "cycle them with `$mod+minus`" wording still matches the new filter set.
      status: verified (doc read; no edit currently known to be required).

## Explicitly out of scope for this commit

These came out of the same audit but are separate defects and must not ride
along (see Tier 1):

- T1-3 sway lock.sh trap and pause-owner guard.
- T1-11 i3 `$mod+Shift+p` KeePassXC race.
- T1-12 i3 `$mod+Shift+space` missing repeat guard.
- T1-2 i3 idle `xset` literal duplication.
- T1-13 sway topgrade comment describing a hazard its own command does not
  create.

## Verification to run before committing

- [x] `make check-config`
- [x] `make lint`
- [x] `chezmoi diff` — confirm only the intended files changed
- [x] Re-run the synthetic-tree jq check to confirm all four app marks are now
      excluded from `cyclable` on sway and the two i3 marks on i3.

## Outcome (2026-11-07)

Committed as one commit: `fix(wm): identify scratchpad windows by class and
cycle topgrade` (10c4467). `.gitignore` notes/ entry committed separately as
`chore: ignore the notes/ scratch directory` (20c20cd).

Deviations from this plan, all deliberate:

- S-2/S-7: the picker window is launched by the external `clipboard-picker`
  tool as `kitty --title clipboard_term` (verified in
  `~/.local/share/uv/tools/clipboard-picker/.../picker_lib/ui.py:67`), so no
  class can be set from this repo. The rule now anchors the title to an exact
  match (`title="^clipboard_term$"`), which removes the substring hazard while
  keeping `meta/shots/clipboard.py` (which waits for that exact title) working.
- S-3: consolidated two comments into one per rule group.
- The sway drop_term script's dead `title=` variable is gone; `name=` now
  parameterizes the mark probe, the mark command, and the spawn (this is T3-3,
  landed here because it is the same identity defect).

Verified live in the running sway session after `chezmoi apply` + `swaymsg
reload`: spawn with `--class=drop_term` marks the window `drop_term`;
`kitty --title "drop_term notes"` and `kitty --title "OC | drop_term shortcut
for Sway/i3"` take no mark; `kitty --title clipboard_term` takes the mark;
`kitty --title "my clipboard_term list"` takes none.
