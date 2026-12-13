#!/usr/bin/env python3
"""Check first-party projects against the canonical tooling baseline.

Reads data/tooling/ in this checkout and compares each project under
~/Projects/github/athaurian and ~/Projects/experiments. Local-only, because
the projects live on this machine and not in this repository.
"""

from __future__ import annotations

import configparser
import json
import sys
import tomllib
from pathlib import Path

HOME = Path.home()
PROJECTS = HOME / "Projects"
CANON = Path(__file__).resolve().parents[1] / "data" / "tooling"
SKIP = (
    "/github/others/",
    "/archive/",
    "/learn/",
    "/research/",
    "/node_modules/",
    "/.venv/",
)


def project_dirs() -> list[Path]:
    found: list[Path] = []
    for base in (PROJECTS / "github" / "athaurian", PROJECTS / "experiments"):
        if not base.is_dir():
            continue
        for path in sorted(base.iterdir()):
            if not path.is_dir() or any(part in str(path) + "/" for part in SKIP):
                continue
            if (path / "pyproject.toml").is_file() or (path / "package.json").is_file():
                found.append(path)
    return found


def canon_ruff() -> dict:
    return tomllib.loads((CANON / "ruff.toml").read_text())


def canon_mypy() -> dict[str, str]:
    parser = configparser.ConfigParser()
    parser.read(CANON / "mypy.ini")
    return dict(parser["mypy"])


def check_python(path: Path, problems: list[str]) -> None:
    data = tomllib.loads((path / "pyproject.toml").read_text())
    tool = data.get("tool", {})
    base = canon_ruff()
    ruff = tool.get("ruff", {})
    if ruff.get("target-version") != base["target-version"]:
        problems.append(f"ruff target-version is {ruff.get('target-version')!r}")
    if ruff.get("line-length") != base["line-length"]:
        problems.append(f"ruff line-length is {ruff.get('line-length')!r}")
    select = set(ruff.get("lint", {}).get("select", []))
    missing = set(base["lint"]["select"]) - select
    if missing:
        problems.append(f"ruff select missing {sorted(missing)}")
    mypy = tool.get("mypy", {})
    for key, expected in canon_mypy().items():
        actual = mypy.get(key.replace("-", "_"))
        if str(actual).lower() != str(expected).lower():
            problems.append(f"mypy {key} is {actual!r}")


def check_biome(path: Path, problems: list[str]) -> None:
    canon = json.loads((CANON / "biome.json").read_text())
    local = json.loads((path / "biome.json").read_text())
    for section in ("formatter", "javascript", "assist"):
        want = canon.get(section, {})
        have = local.get(section, {})
        for key, value in want.items():
            if isinstance(value, dict):
                for sub, sub_value in value.items():
                    if have.get(key, {}).get(sub) != sub_value:
                        problems.append(
                            f"biome {section}.{key}.{sub} is {have.get(key, {}).get(sub)!r}"
                        )
            elif have.get(key) != value:
                problems.append(f"biome {section}.{key} is {have.get(key)!r}")
    if not local.get("vcs", {}).get("useIgnoreFile"):
        problems.append("biome vcs.useIgnoreFile is not true")


def check_editorconfig(path: Path, problems: list[str]) -> None:
    target = path / ".editorconfig"
    if not target.is_file():
        problems.append(".editorconfig is missing")
        return
    canonical = (CANON / "editorconfig").read_text()
    if not target.read_text().startswith(canonical):
        problems.append(".editorconfig does not start with the canonical content")


def main() -> int:
    drift = 0
    projects = project_dirs()
    for path in projects:
        problems: list[str] = []
        if (path / "pyproject.toml").is_file():
            check_python(path, problems)
        if (path / "package.json").is_file():
            check_biome(path, problems)
        check_editorconfig(path, problems)
        if problems:
            drift += 1
            print(f"{path.relative_to(HOME)}")
            for problem in problems:
                print(f"  {problem}")
    print(f"checked {len(projects)} projects, {drift} with drift")
    return 1 if drift else 0


if __name__ == "__main__":
    sys.exit(main())
