"""Check that the series' Cargo.lock already carries every dependency edge cargo resolves.

    python3 -I scripts/lock-edges-check.py <Cargo.lock as patched> <Cargo.lock after cargo ran>

Why: test.sh rewrites the tree for offline vendored crates (git dependencies become paths), so
the lock legitimately changes there and cargo cannot run --locked. The release build does run
--locked, and on 2026-11-29 a patch that added `chrono` to settings_ui's [dependencies] passed
the whole suite (cargo added the edge silently) and failed only the zeo-bin build: the series
must carry the edge in its own Cargo.lock hunk.

What is compared: for every package that has no `source` in either lock -- the workspace's own
crates -- the set of dependency NAMES. Versions and sources are dropped, because the offline
rewrite turns `calloop 0.14.3 (git+https://...)` into `calloop 0.14.3`; a name that appears
after cargo ran and not before is an edge the series is missing. Packages only in one lock are
checked only for a crate the series' lock does not name at all (a patch's new crate without its
lock entry); the rewritten git crates are named there, with their git source.

Exit: 0 every edge carried · 1 missing or extra edges, listed · 2 usage or an unreadable lock.
"""

import sys
import tomllib

USAGE = "usage: lock-edges-check.py <Cargo.lock as patched> <Cargo.lock after cargo ran>"


def workspace_edges(lock: dict) -> dict[str, set[str]]:
    """Dependency names of each package without a `source`, keyed by package name."""
    edges: dict[str, set[str]] = {}
    for package in lock.get("package", []):
        if "source" in package:
            continue
        names = {entry.split(" ", 1)[0] for entry in package.get("dependencies", [])}
        edges[package["name"]] = names
    return edges


def compare(before: dict, after: dict) -> list[str]:
    """One line per workspace package whose edges differ, sorted. A package without a source
    after cargo ran and absent from the series' lock under any source is a crate a patch added
    without its Cargo.lock entry (a rewritten git crate is in the series' lock, with its source)."""
    old, new = workspace_edges(before), workspace_edges(after)
    known = {package["name"] for package in before.get("package", [])}
    problems = [
        f"{name}: a new crate with no entry in the series' Cargo.lock"
        for name in sorted(new.keys() - known)
    ]
    for name in sorted(old.keys() & new.keys()):
        missing = sorted(new[name] - old[name])
        extra = sorted(old[name] - new[name])
        if missing:
            problems.append(f"{name}: cargo added {', '.join(missing)} -- the series' Cargo.lock lacks the edge")
        if extra:
            problems.append(f"{name}: cargo dropped {', '.join(extra)} -- the series' Cargo.lock keeps a stale edge")
    return problems


def load(path: str) -> dict:
    with open(path, "rb") as handle:
        return tomllib.load(handle)


def main(argv: list[str]) -> int:
    if len(argv) != 3:
        print(USAGE, file=sys.stderr)
        return 2
    try:
        before, after = load(argv[1]), load(argv[2])
    except (OSError, tomllib.TOMLDecodeError) as error:
        print(f"lock-edges-check: cannot read a lock: {error}", file=sys.stderr)
        return 2
    problems = compare(before, after)
    for line in problems:
        print(line)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
