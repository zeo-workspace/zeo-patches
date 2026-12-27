#!/usr/bin/env python3
"""patch-groups-check.py <series> <ebuild>: each patch sits under the USE condition its group names.

check-sync.sh compared the two lists by name only. In 0.66.0 and 0.67.0 the kekkai group that follows the containers
group had been written inside `if use containers`: the lists agreed, the default flags built, and USE="kekkai
-containers" built a jail without twenty of its patches. The order is compared too, since a patch's context comes
from the ones before it. A name outside `PATCHES+=( )` counts as not applied: 0.50.0 had 0299 on the line after an
array that closed on its own line.

A group `a-b` that is not one flag of the ebuild's IUSE is both flags. Exit: 0 agrees, 1 differs, 2 cannot be read.
"""

import re
import sys
from pathlib import Path

LISTED = re.compile(r'"\$\{FILESDIR\}/(\d{4}-[^"]+\.patch)"')
CONDITION = re.compile(r"if (use [\w+-]+(?: && use [\w+-]+)*); then$")


def groups(series: str) -> dict[str, str]:
    group, found = "", {}
    for line in series.splitlines():
        line = line.strip()
        if opened := re.match(r"#\s*@feature:\s*(\S+)", line):
            group = opened[1]
        elif line and not line.startswith("#"):
            found[line] = group
    return found


def conditions(ebuild: str) -> dict[str, frozenset[str]]:
    """What has to be on for each patch. A condition that is no plain `use` counts as itself."""
    open_blocks: list[frozenset[str]] = []
    found = {}
    in_array = False
    for line in ebuild.splitlines():
        line = line.strip()
        if line.startswith("#"):
            continue
        in_array = in_array or line.startswith("PATCHES+=(")
        if plain := CONDITION.match(line):
            open_blocks.append(frozenset(re.findall(r"use ([\w+-]+)", plain[1])))
        elif re.match(r"if\b.*\bthen$", line):
            open_blocks.append(frozenset({line}))
        elif line == "fi" and open_blocks:
            open_blocks.pop()
        for patch in LISTED.findall(line):
            if in_array:
                found[patch] = frozenset().union(*open_blocks)
        in_array = in_array and not line.endswith(")")
    return found


def flags_of(group: str, iuse: set[str]) -> frozenset[str]:
    if not group or group in iuse:
        return frozenset({group} - {""})
    for at in range(len(group)):
        if group[at] == "-" and {group[:at], group[at + 1 :]} <= iuse:
            return frozenset({group[:at], group[at + 1 :]})
    return frozenset({group})


def differences(series: str, ebuild: str) -> list[str]:
    declared = re.search(r'^IUSE="([^"]*)"', ebuild, re.MULTILINE)
    iuse = {flag.lstrip("+-") for flag in declared[1].split()} if declared else set()
    wanted, have = groups(series), conditions(ebuild)
    said = []
    for patch, group in wanted.items():
        flags = flags_of(group, iuse)
        if patch not in have and patch in ebuild:
            said.append(f"{patch[:4]}: named in the ebuild, but outside PATCHES")
        if patch in have and have[patch] != flags:
            shown = [" and ".join(sorted(each)) or "always" for each in (flags, have[patch])]
            said.append(f"{patch[:4]}: the series has it under {shown[0]}, the ebuild under {shown[1]}")
    both = [patch for patch in wanted if patch in have]
    for ours, theirs in zip(both, (patch for patch in have if patch in wanted)):
        if ours != theirs:
            said.append(f"the order differs from {theirs[:4]} on; the series has {ours[:4]} there")
            break
    return said


def main() -> int:
    if len(sys.argv) != 3:
        print(__doc__, file=sys.stderr)
        return 2
    try:
        series, ebuild = (Path(name).read_text(encoding="utf-8") for name in sys.argv[1:])
    except OSError as error:
        print(f"patch-groups-check.py: {error}", file=sys.stderr)
        return 2
    said = differences(series, ebuild)
    print("\n".join(said) if said else f"{len(groups(series))} patches, each under its group's flags and in order")
    return 1 if said else 0


if __name__ == "__main__":
    sys.exit(main())
