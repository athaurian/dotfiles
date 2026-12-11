#!/usr/bin/env python3

import importlib.machinery
import importlib.util
import json
import os
import sys
import tempfile
import tomllib
from pathlib import Path

_HERE = Path(__file__).resolve().parent
_SCRIPT = _HERE.parent / "executable_chezmoi-drift"


def _load():
    name = "chezmoi_drift"
    loader = importlib.machinery.SourceFileLoader(name, str(_SCRIPT))
    spec = importlib.util.spec_from_file_location(name, str(_SCRIPT), loader=loader)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    sys.modules[name] = module
    spec.loader.exec_module(module)
    return module


mod = _load()
_failures = 0


def check(name, cond, extra=""):
    global _failures
    if cond:
        print(f"[PASS] {name}")
    else:
        _failures += 1
        print(f"[FAIL] {name} {extra}")


def test_parse_status():
    output = (
        " M .bashrc\n"
        "MM .config/git/config\n"
        "M  .local/bin/tool\n"
        " A .config/new file\n"
        " D .config/gone\n"
        "  .config/same"
    )
    items = {item.path: item for item in mod.parse_status(output)}
    check("update kind", items[str(mod.HOME / ".bashrc")].kind == "update")
    check(
        "conflict kind",
        items[str(mod.HOME / ".config/git/config")].kind == "conflict",
    )
    check("local kind", items[str(mod.HOME / ".local/bin/tool")].kind == "local")
    check("create kind", items[str(mod.HOME / ".config/new file")].kind == "create")
    check("remove kind", items[str(mod.HOME / ".config/gone")].kind == "remove")
    check("path with space kept", str(mod.HOME / ".config/new file") in items)
    check("unchanged skipped", str(mod.HOME / ".config/same") not in items)
    check("short line skipped", mod.parse_status("M\n") == [])


def test_unmanaged():
    with tempfile.TemporaryDirectory() as tmpdir:
        root = Path(tmpdir)
        text = root / "script.sh"
        text.write_text("#!/bin/sh\n")
        text.chmod(0o755)
        elf = root / "binary"
        elf.write_bytes(b"\x7fELF" + b"\0" * 8)
        link = root / "link"
        os.symlink(text, link)
        personal = root / "check-docs"
        personal.write_text("#!/bin/sh\n")
        cache = root / "__pycache__"
        cache.mkdir()
        cached = cache / "x.pyc"
        cached.write_text("x")
        directory = root / "dir"
        directory.mkdir()
        items = mod.unmanaged_items([text, elf, link, personal, cached, directory])
        check(
            "only the text file is kept",
            [Path(item.path).name for item in items] == ["script.sh"],
            [item.path for item in items],
        )


def test_sync_conflicts():
    with tempfile.TemporaryDirectory() as tmpdir:
        root = Path(tmpdir)
        (root / "sub").mkdir()
        conflict = root / "sub" / "file.sync-conflict-20260101-ABC"
        conflict.write_text("x")
        (root / ".git").mkdir()
        (root / ".git" / "ignored.sync-conflict-20260101-ABC").write_text("x")
        items = mod.sync_conflict_items(root)
        check(
            "git conflicts are ignored",
            len(items) == 1 and items[0].path == str(conflict),
        )
        check("missing source", mod.sync_conflict_items(root / "nope") == [])


def test_project_conflicts():
    with tempfile.TemporaryDirectory() as tmpdir:
        root = Path(tmpdir)
        real = root / "real"
        repo = real / "repo"
        (repo / ".git" / "refs").mkdir(parents=True)
        conflict = repo / "README.sync-conflict-20260101-ABC.md"
        conflict.write_text("x")
        git_conflict = repo / ".git" / "refs" / "main.sync-conflict-20260101-ABC"
        git_conflict.write_text("x")
        for heavy in (
            "node_modules",
            ".venv",
            "vendor",
            "site",
            "dist",
            "__pycache__",
            ".mypy_cache",
            ".ruff_cache",
            ".stversions",
        ):
            directory = repo / heavy
            directory.mkdir()
            (directory / "cached.sync-conflict-20260101-ABC").write_text("x")
        link = root / "Projects"
        os.symlink(real, link)

        def fake_run(command):
            return ""

        originals = (mod.PROJECTS_ROOT, mod.UNMANAGED_DIRS, mod.run)
        mod.PROJECTS_ROOT = link
        mod.UNMANAGED_DIRS = ()
        mod.run = fake_run
        try:
            items = mod.project_conflict_items()
            collected = mod.collect()
        finally:
            mod.PROJECTS_ROOT, mod.UNMANAGED_DIRS, mod.run = originals
        paths = {item.path for item in items}
        check("project conflict found", str(conflict) in paths)
        check("git conflict included", str(git_conflict) in paths)
        check("heavy directories pruned", len(items) == 2, paths)
        check(
            "project conflicts classified",
            all(item.kind == "sync-conflict" for item in items),
        )
        check(
            "projects root resolved",
            all(Path(item.path).is_relative_to(real.resolve()) for item in items),
        )
        check(
            "collect includes project conflicts",
            {item.path for item in collected} == paths,
            [item.path for item in collected],
        )
        check(
            "missing projects root",
            mod.project_conflict_items(root / "nope") == [],
        )


def test_fingerprint():
    first = mod.Item("update", "/h/a", " M")
    second = mod.Item("unmanaged", "/h/b")
    check(
        "order independent",
        mod.fingerprint([first, second]) == mod.fingerprint([second, first]),
    )
    check(
        "kind changes the digest",
        mod.fingerprint([first]) != mod.fingerprint([mod.Item("local", "/h/a", " M")]),
    )
    check(
        "path changes the digest",
        mod.fingerprint([first]) != mod.fingerprint([mod.Item("update", "/h/c", " M")]),
    )


def test_bar_payload():
    clean = json.loads(mod.bar_payload([], "waybar"))
    check("waybar clean is empty", clean["text"] == "" and clean["class"] == "clean")
    conflict = [
        mod.Item("conflict", "/h/a", "MM"),
        mod.Item("update", "/h/b", " M"),
    ]
    payload = json.loads(mod.bar_payload(conflict, "waybar"))
    check("waybar count", payload["text"].endswith("2"), payload["text"])
    check("waybar severity", payload["class"] == "error")
    update = [mod.Item("update", "/h/b", " M")]
    check(
        "waybar update class",
        json.loads(mod.bar_payload(update, "waybar"))["class"] == "update",
    )
    local = [mod.Item("local", "/h/a", "M ")]
    check("waybar local warning", mod.severity_of(local) == "warning")
    check("polybar clean", mod.bar_payload([], "polybar") == "")
    check("polybar count", mod.bar_payload(update, "polybar").endswith("1"))


def test_notice_text():
    items = [mod.Item("update", f"/h/f{i}", " M") for i in range(7)]
    summary, body = mod.notice_text(items)
    check("summary has the count", "7" in summary)
    check(
        "body truncates to five entries",
        "and 2 more" in body and body.count("\n") == 6,
        body,
    )


def test_notify():
    calls = []
    original = (
        mod.dnd_enabled,
        mod.notifier_available,
        mod.close_notice,
        mod.run_notify,
    )

    def fake_run_notify(command):
        calls.append(command)
        return "7"

    mod.dnd_enabled = lambda: False
    mod.notifier_available = lambda: True
    mod.close_notice = lambda notice_id: calls.append(["close", notice_id])
    mod.run_notify = fake_run_notify
    try:
        drift = [mod.Item("update", "/h/a", " M")]
        state = mod.notify(drift, {})
        check("notify records the id", state["notice_id"] == 7)
        check(
            "notify stores the hash",
            state["notified_hash"] == mod.fingerprint(drift),
        )
        before = len(calls)
        state = mod.notify(drift, state)
        check("unchanged drift is silent", len(calls) == before)
        state = mod.notify([], state)
        check("resolved drift closes the notice", calls[-1][0] == "close")
        check("resolved drift clears the id", state["notice_id"] is None)
        state = mod.notify(drift, state)
        check("new drift notifies again", state["notice_id"] == 7)
    finally:
        (
            mod.dnd_enabled,
            mod.notifier_available,
            mod.close_notice,
            mod.run_notify,
        ) = original


def test_state_round_trip():
    state = {
        "items": [mod.asdict(mod.Item("local", "/h/a", "M "))],
        "hash": "x",
    }
    check("items restored", mod.state_items(state) == [mod.Item("local", "/h/a", "M ")])
    check("bad rows skipped", mod.state_items({"items": [{"kind": 1}, "x"]}) == [])
    check("bad items field", mod.state_items({"items": "nope"}) == [])


def test_display_path():
    check(
        "home is shortened",
        mod.display_path(str(mod.HOME / ".bashrc")) == "~/.bashrc",
    )
    check("outside path kept", mod.display_path("/etc/hosts") == "/etc/hosts")


def test_choose_commands():
    calls = []
    original = (mod.shutil.which, mod.subprocess.run)

    class Result:
        returncode = 1
        stdout = ""

    def fake_run(command, **_kwargs):
        calls.append(command)
        return Result()

    try:
        mod.shutil.which = lambda name: "/usr/bin/fuzzel" if name == "fuzzel" else None
        mod.subprocess.run = fake_run
        mod.choose(["a"], "p")
        check("fuzzel prompt gets one trailing space", calls[-1][3] == "p ")
        mod.shutil.which = lambda name: "/usr/bin/rofi" if name == "rofi" else None
        mod.choose(["a"], "p")
        check("rofi hides the empty icon column", "-no-show-icons" in calls[-1])
        check("rofi prompt is unchanged", calls[-1][-1] == "p")
    finally:
        mod.shutil.which, mod.subprocess.run = original


def test_ui_icon():
    data = tomllib.loads((_HERE.parents[2] / ".chezmoidata.toml").read_text())
    check(
        "drift icon matches the shared ui glyph",
        mod.PROMPT_ICON == data["ui"]["search_icon"],
    )


def main():
    test_parse_status()
    test_unmanaged()
    test_sync_conflicts()
    test_project_conflicts()
    test_fingerprint()
    test_bar_payload()
    test_notice_text()
    test_notify()
    test_state_round_trip()
    test_display_path()
    test_choose_commands()
    test_ui_icon()
    if _failures:
        print(f"{_failures} failure(s)")
        return 1
    print("all tests passed")
    return 0


if __name__ == "__main__":
    sys.exit(main())
