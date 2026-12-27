"""Unit tests for scripts/patch-groups-check.py.

python3 -I scripts/patch_groups_check_test.py
"""

import importlib.util
import pathlib
import unittest

_SPEC = importlib.util.spec_from_file_location(
    "patch_groups_check", pathlib.Path(__file__).with_name("patch-groups-check.py")
)
check = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(check)

SERIES = """\
0001-always.patch
# @feature: containers
0002-panel.patch
# @feature: kekkai
# @platform: linux,macos
0003-jail.patch
# @feature: kyomei-kekkai
0004-account.patch
# @feature: browser-extension
0005-page.patch
"""


def ebuild(*blocks: tuple[str, str]) -> str:
    out = ['IUSE="+containers +kekkai\n\t+kyomei browser-extension"', "src_prepare() {"]
    for condition, patches in blocks:
        listed = [f'\t\t"${{FILESDIR}}/{patch}"' for patch in patches.split()]
        out += [f"\tif {condition}; then"] if condition else []
        out += ["\tPATCHES+=(", "\t\t# 0009 is a comment", *listed, "\t)"]
        out += ["\tfi"] if condition else []
    return "\n".join([*out, "}"])


class Groups(unittest.TestCase):
    def test_every_patch_under_its_group(self) -> None:
        text = ebuild(
            ("", "0001-always.patch"),
            ("use containers", "0002-panel.patch"),
            ("use kekkai", "0003-jail.patch"),
            ("use kyomei && use kekkai", "0004-account.patch"),
            ("use browser-extension", "0005-page.patch"),
        )
        self.assertEqual(check.differences(SERIES, text), [])

    def test_a_group_written_into_the_block_before_it(self) -> None:
        text = ebuild(
            ("", "0001-always.patch"),
            ("use containers", "0002-panel.patch 0003-jail.patch"),
            ("use kyomei && use kekkai", "0004-account.patch"),
            ("use browser-extension", "0005-page.patch"),
        )
        self.assertEqual(
            check.differences(SERIES, text), ["0003: the series has it under kekkai, the ebuild under containers"]
        )

    def test_a_patch_nobody_guards_and_one_guarded_for_nothing(self) -> None:
        text = ebuild(("use kekkai", "0001-always.patch"), ("", "0002-panel.patch"))
        self.assertEqual(
            check.differences(SERIES, text),
            [
                "0001: the series has it under always, the ebuild under kekkai",
                "0002: the series has it under containers, the ebuild under always",
            ],
        )

    def test_another_order_is_named_where_it_starts(self) -> None:
        text = ebuild(("use kekkai", "0003-jail.patch"), ("use containers", "0002-panel.patch"))
        self.assertEqual(check.differences(SERIES, text), ["the order differs from 0003 on; the series has 0002 there"])

    def test_a_line_after_an_array_that_is_closed(self) -> None:
        text = """\
IUSE="kekkai"
	if use kekkai; then
		PATCHES+=( "${FILESDIR}/0003-jail.patch" )
		"${FILESDIR}/0001-always.patch"
	fi
"""
        self.assertEqual(check.differences(SERIES, text), ["0001: named in the ebuild, but outside PATCHES"])

    def test_a_condition_that_is_no_plain_use_is_not_taken_for_one(self) -> None:
        text = ebuild(("! use kekkai", "0003-jail.patch"))
        self.assertEqual(len(check.differences(SERIES, text)), 1)


if __name__ == "__main__":
    unittest.main()
