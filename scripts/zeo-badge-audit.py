#!/usr/bin/env python3
"""Lists the settings Zeo added that the settings window shows without the "Zeo" badge.

The badge (patch 0172, `crates/settings_ui/src/zeo_badge.rs`) is kept by hand, because nothing in
a setting says who added it, so a patch that adds a setting to one of Zed's pages and forgets the
badge list goes unnoticed: on 2026-12-07 the audit behind 0295 found `ui_language` and the three
`smooth_scroll.*` rows unbadged. The crate's own test cannot catch that -- it cannot see Zed
without the series. This script can: it reads the prepared tree's baseline commit (Zed as
packaged) next to its HEAD (the whole series applied).

A setting counts as Zeo's when one of its keys appears nowhere in Zed's `settings_content` or
`settings_ui` at the baseline (`smooth_scroll.wheel` is Zeo's though `wheel` is a word Zed uses);
that filter keeps out Zed's own keys that `default.json` simply
omits (`languages.$(language).*`, `terminal.font_family`, ...). Badged means: in
ZEO_SETTING_PATHS, under one of ZEO_SETTING_ROOTS, or a page link whose title is in
ZEO_PAGE_TITLES.

Usage: scripts/zeo-badge-audit.py <prepared tree>   (exit 0 clean, 1 unbadged, 2 environment)
"""

import glob
import os
import re
import subprocess
import sys

USAGE = "Usage: scripts/zeo-badge-audit.py <prepared tree>"
KEY = re.compile(r'json_path:\s*Some\("([^"]+)"\)')


def git(tree, *args):
    return subprocess.run(
        ["git", "-C", tree, *args], check=True, capture_output=True, text=True
    ).stdout


def badge_lists(tree):
    with open(os.path.join(tree, "crates/settings_ui/src/zeo_badge.rs")) as f:
        text = f.read()

    def const(name):
        m = re.search(rf"const {name}: &\[&str\] = &\[(.*?)\];", text, re.DOTALL)
        return set(re.findall(r'"([^"]+)"', m.group(1))) if m else set()

    return (
        const("ZEO_SETTING_PATHS"),
        const("ZEO_SETTING_ROOTS"),
        const("ZEO_PAGE_TITLES"),
    )


def window_paths(tree):
    """(json_path, page link title or None) for every row and link of the settings window."""
    found = []
    for path in glob.glob(
        os.path.join(tree, "crates/settings_ui/src/**/*.rs"), recursive=True
    ):
        if path.endswith("_tests.rs"):
            continue
        with open(path) as f:
            lines = f.read().splitlines()
        for i, line in enumerate(lines):
            m = KEY.search(line)
            if not m:
                continue
            before = "\n".join(lines[max(0, i - 4) : i])
            link = None
            if "SubPageLink(SubPageLink" in before:
                t = re.findall(r'title: "([^"]+)"', before)
                link = t[-1] if t else ""
            found.append((m.group(1), link))
    return found


def main():
    if len(sys.argv) != 2:
        print(USAGE, file=sys.stderr)
        return 2
    tree = sys.argv[1]
    try:
        base = git(tree, "rev-list", "--max-parents=0", "HEAD").split()[-1]
        zed = git(
            tree,
            "grep",
            "-h",
            "-o",
            r"\b[a-z_][a-z0-9_]*\b",
            base,
            "--",
            "crates/settings_content",
            "crates/settings_ui",
        )
    except (subprocess.CalledProcessError, IndexError, FileNotFoundError) as err:
        print(
            f"zeo-badge-audit: cannot read the tree's baseline: {err}", file=sys.stderr
        )
        return 2
    zed_words = set(zed.split())
    paths, roots, pages = badge_lists(tree)
    missing = []
    for json_path, link in sorted(set(window_paths(tree))):
        keys = [k for k in json_path.split(".") if re.fullmatch(r"[a-z_][a-z0-9_]*", k)]
        if all(k in zed_words for k in keys):
            continue
        badged = (
            json_path in paths
            or any(json_path == r or json_path.startswith(r + ".") for r in roots)
            or (link is not None and link in pages)
        )
        if not badged:
            missing.append(
                json_path + (f"  (page link {link!r})" if link is not None else "")
            )
    for line in missing:
        print(f"UNBADGED {line}")
    print(f"zeo-badge-audit: {len(missing)} Zeo setting(s) without the badge")
    return 1 if missing else 0


if __name__ == "__main__":
    sys.exit(main())
