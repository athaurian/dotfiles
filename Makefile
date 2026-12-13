PRETTIER := npx --yes prettier@3.10.2
RUFF := uv run --with ruff ruff
MYPY := uv run --with mypy mypy
SHELLCHECK := uv run --with shellcheck-py shellcheck
SHFMT := uv run --with shfmt-py shfmt -i 0
STYLUA := stylua

MD_FILES := $(wildcard meta/*.md) $(shell find docs -type f -name '*.md' | sort) $(wildcard AGENTS.md) README.md
LAUNCHER_WAYLAND_SRC := home/.local/share/launcher-dim/launcher_dim_wayland.c
LAUNCHER_X11_SRC := home/.local/share/launcher-dim/launcher_dim_x11.c
LAUNCHER_XML := home/.local/share/launcher-dim/wlr-layer-shell-unstable-v1.xml
WAYLAND_CFLAGS = $(shell pkg-config --cflags wayland-client)
WAYLAND_LIBS = $(shell pkg-config --libs wayland-client)
WAYLAND_PROTOCOLS = $(shell pkg-config --variable=pkgdatadir wayland-protocols)
X11_CFLAGS = $(shell pkg-config --cflags x11 xext)
X11_LIBS = $(shell pkg-config --libs x11 xext)
GIT_FILE_LIST := if git rev-parse --git-dir >/dev/null 2>&1; then git ls-files -z --cached --others --exclude-standard -- home data meta tests .github; else find home data meta tests .github -type f -print0; fi
SHELL_FILES := $(shell $(GIT_FILE_LIST) | xargs -0 -r grep -lE '^#!.*[ /](ba|da|k|z)?sh([[:space:]]|$$)' 2>/dev/null | grep -v -e '\.tmpl$$' -e '^home/dot_config/lutgen/' | sort)
SHELL_TMPL_FILES := $(shell find home -type f -name '*.sh.tmpl' | sort)
PY_FILES := $(shell { if git rev-parse --git-dir >/dev/null 2>&1; then git ls-files --cached --others --exclude-standard -- 'home/*.py' 'tests/*.py'; git ls-files -z --cached --others --exclude-standard -- home | xargs -0 -r grep -lE '^#!.*python' 2>/dev/null; else find home tests -name '*.py'; find home -type f -perm -u+x -print0 | xargs -0 -r grep -lE '^#!.*python' 2>/dev/null; fi; } | sort -u)
PALETTE_GENERATED := home/dot_config/lutgen
LUA_FILES := $(sort $(shell find home/dot_config/nvim -type f -name '*.lua'))
META_FILES := $(sort $(wildcard meta/*.py))
META_SHOTS_FILES := $(sort $(wildcard meta/shots/*.py))
META_LUA_FILES := $(sort $(shell find meta -type f -name '*.lua'))
META_MYPY := uv run --with mypy --with numpy --with pillow --with types-Pillow mypy
PROBE_FILES := meta/probe.lua meta/probe_pills.lua meta/probe_backdrop.lua

.PHONY: help format lint format-md lint-md palette check-palette light dark check check-python check-mpris check-sw check-config check-shell check-wm check-nvim check-probe check-calibre check-wlsunset check-drift check-prettier-math check-tooling check-launcher check-meta check-fonts shots site social

.DEFAULT_GOAL := help

help:
	@echo "Available commands:"
	@echo "  format            - Format project docs with prettier"
	@echo "  lint              - Check docs formatting without modifying them"
	@echo "  palette           - Write both LUTs + the active mode's data, run checks"
	@echo "  light             - Switch to light: record mode, regenerate, apply"
	@echo "  dark              - Switch to dark: record mode, regenerate, apply"
	@echo "  check             - Run every headless check target"
	@echo "  check-palette     - Regenerate the palette and fail on generated-file drift"
	@echo "  check-python      - Ruff + mypy over every Python file under home/ and tests/"
	@echo "  check-mpris       - Ruff + mypy + tests for the shared MPRIS poller"
	@echo "  check-sw          - Ruff + mypy + tests for the sw wallpaper utility"
	@echo "  check-calibre     - Ruff + mypy + tests for the calibre sync scripts"
	@echo "  check-wlsunset    - Ruff + mypy + tests for the wlsunset location script"
	@echo "  check-drift       - Ruff + mypy + tests for the drift manager"
	@echo "  check-tooling     - Compare first-party projects against data/tooling"
	@echo "  check-prettier-math  - Run the prettier-math regression corpus"
	@echo "  check-launcher    - Compile-check the launcher dim helper"
	@echo "  check-meta        - Ruff + stylua + mypy for the repository tooling in meta/"
	@echo "  check-fonts       - Check that the docs site uses the shared theme fonts"
	@echo "  shots             - Rebuild the automatic screenshot captures"
	@echo "  check-shell       - Shellcheck + shfmt over the repository shell scripts"
	@echo "  check-wm          - Exercise the shared window manager helpers on both backends"
	@echo "  check-nvim        - Stylua over the Neovim Lua sources"
	@echo "  check-probe       - Assert the deployed Neovim highlights against the palette"
	@echo "  check-config      - Validate the applied configs with each program's checker"
	@echo "  site              - Build the docs site into site/"
	@echo "  social            - Rebuild the Open Graph banner from the editor and empty captures"

format: format-md

lint: lint-md
	@echo "lint passed"

format-md:
	$(PRETTIER) --write $(MD_FILES)

lint-md:
	$(PRETTIER) --check $(MD_FILES)

MODE :=

palette:
	uv run python3 -u meta/palette.py $(MODE:%=MODE=%)

# Regenerate the palette and fail if a tracked generated file changed. The
# chezmoi data file is untracked, so git diff covers the LUTs only.
check-palette:
	uv run python3 -u meta/palette.py $(MODE:%=MODE=%)
	git diff --exit-code -- $(PALETTE_GENERATED)

light dark:
	printf '%s\n' '$@' > $(HOME)/.local/state/palette-mode
	uv run python3 -u meta/palette.py MODE=$@
	chezmoi apply --force

# check-shell renders the templates with the palette data that check-palette generates.
check: check-palette check-mpris check-sw check-calibre check-wlsunset check-drift check-prettier-math check-meta check-shell check-wm check-nvim check-launcher check-fonts
	@echo "check passed"

check-python:
	$(RUFF) check $(PY_FILES)
	$(RUFF) format --check $(PY_FILES)
	$(MYPY) --scripts-are-modules $(PY_FILES)

check-mpris: check-python
	uv run python3 -u home/dot_local/bin/tests/test_mpris.py

check-sw: check-python
	uv run python3 -u home/dot_local/bin/tests/test_sw.py

check-calibre: check-python
	uv run python3 -u home/dot_local/bin/tests/test_calibre_drive_sync.py

check-wlsunset: check-python
	uv run python3 -u home/dot_local/bin/tests/test_wlsunset_location.py

check-drift: check-python
	uv run python3 -u home/dot_local/bin/tests/test_chezmoi_drift.py

check-tooling:
	python3 meta/check_tooling.py

check-prettier-math:
	uv run python3 -u tests/prettier-math/run.py

# The layer-shell protocol references xdg-popup. The generated code thus needs
# the stable xdg-shell protocol from wayland-protocols.
check-launcher:
	@set -e; build=$$(mktemp -d); trap 'rm -rf "$$build"' EXIT HUP INT TERM; \
	wayland-scanner client-header $(LAUNCHER_XML) "$$build/wlr-layer-shell-unstable-v1-client-protocol.h"; \
	wayland-scanner private-code $(LAUNCHER_XML) "$$build/wlr-layer-shell-unstable-v1-protocol.c"; \
	wayland-scanner client-header $(WAYLAND_PROTOCOLS)/stable/xdg-shell/xdg-shell.xml "$$build/xdg-shell-client-protocol.h"; \
	wayland-scanner private-code $(WAYLAND_PROTOCOLS)/stable/xdg-shell/xdg-shell.xml "$$build/xdg-shell-protocol.c"; \
	$(CC) -O2 -Wall -Wextra -Werror -I "$$build" -o "$$build/launcher_dim_wayland" \
		$(LAUNCHER_WAYLAND_SRC) \
		"$$build/wlr-layer-shell-unstable-v1-protocol.c" \
		"$$build/xdg-shell-protocol.c" \
		$(WAYLAND_CFLAGS) $(WAYLAND_LIBS); \
	$(CC) -O2 -Wall -Wextra -Werror -o "$$build/launcher_dim_x11" \
		$(LAUNCHER_X11_SRC) $(X11_CFLAGS) $(X11_LIBS)

check-fonts:
	uv run python3 -u meta/check_fonts.py

check-meta:
	$(RUFF) check $(META_FILES) $(META_SHOTS_FILES)
	$(RUFF) format --check $(META_FILES) $(META_SHOTS_FILES)
	$(STYLUA) --check $(META_LUA_FILES)
	$(META_MYPY) $(META_FILES)
	MYPYPATH=meta/shots $(META_MYPY) $(META_SHOTS_FILES)

shots:
	meta/shots/redo-all.sh

# The scripts source the shared libs by full path. Give shellcheck the
# directories that hold them. The templates hold no shell syntax, so they
# are rendered into a scratch tree that shellcheck can follow.
check-shell:
	@set -e; lint=$$(mktemp -d); trap 'rm -rf "$$lint"' EXIT HUP INT TERM; \
	for f in $(SHELL_TMPL_FILES); do \
		out="$$lint/$${f%.tmpl}"; \
		mkdir -p "$$(dirname "$$out")"; \
		chezmoi --source "$(CURDIR)" execute-template -f "$$f" > "$$out"; \
		sh -n "$$out" || { echo "check-shell: FAILED $$f"; exit 1; }; \
	done; \
	$(SHELLCHECK) -x -P home/dot_local/lib -P home/dot_config/sway/scripts \
		-P home/dot_config/i3/scripts \
		-P "$$lint/home/dot_local/lib" \
		-P "$$lint/home/dot_config/sway/scripts" \
		-P "$$lint/home/dot_config/i3/scripts" $(SHELL_FILES); \
	$(SHFMT) -d $(SHELL_FILES)

check-nvim:
	$(STYLUA) --check $(LUA_FILES)

check-wm:
	sh tests/wm/run.sh

check-probe:
	nvim --headless -c "luafile meta/probe.lua"
	nvim --headless -c "luafile meta/probe_pills.lua"
	nvim --headless -c "luafile meta/probe_backdrop.lua"

check-config:
	sh meta/check-config.sh

site:
	uv run --with zensical==0.1.6 zensical build --strict

social:
	meta/shots/social.py
