# Project tooling baseline

Canonical tooling settings for first-party projects under `~/Projects`. Each project carries its own copy so CI works without this
machine, and `make check-tooling` fails when a copy drifts from the baseline.

| File           | Consumer                                                            |
| :------------- | :------------------------------------------------------------------ |
| `ruff.toml`    | Python projects, copied into `[tool.ruff]` in `pyproject.toml`       |
| `mypy.ini`     | Python projects, copied into `[tool.mypy]` in `pyproject.toml`       |
| `biome.json`   | JS, TS, Svelte, and JSON projects, copied to the project root         |
| `editorconfig` | Every project, copied to `.editorconfig`                             |

## Project rules

- Python projects run their `check` Make target, which covers ruff, mypy, and
  the test suite. CI runs the same target.
- JS and TS projects run `biome check` from `package.json` scripts. Markdown is
  excluded from Biome because docs use the Prettier pipeline.
- Per-project exceptions live below the canonical block and are listed in the
  project's own configuration. Do not change the canonical values in one
  project only.
- Agent-facing Markdown (`AGENTS.md`, `SKILL.md`, `commands/`) uses compact
  tables. Human-facing docs (`README.md`, `docs/`) stay on Prettier, which pads
  tables.

## Baseline updates

1. Edit the file here.
2. Run `make sync-tooling` to copy it into every project.
3. Run `make check-tooling` and each project's `check` target.
