"""Unit tests for scripts/lock-edges-check.py, on temporary files only.

python3 -I scripts/lock_edges_check_test.py
"""

import importlib.util
import pathlib
import subprocess
import sys
import tempfile
import textwrap
import unittest

_SPEC = importlib.util.spec_from_file_location(
    "lock_edges_check", pathlib.Path(__file__).with_name("lock-edges-check.py")
)
lock_edges_check = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(lock_edges_check)

# The series' lock: a workspace crate, a registry crate, and a git crate the offline rewrite
# turns into a path.
SERIES = textwrap.dedent(
    """\
    version = 4

    [[package]]
    name = "settings_ui"
    version = "0.1.0"
    dependencies = [
     "calloop 0.14.3 (git+https://github.com/zed-industries/calloop?rev=3759371f#3759371f)",
     "serde",
    ]

    [[package]]
    name = "serde"
    version = "1.0.228"
    source = "registry+https://github.com/rust-lang/crates.io-index"

    [[package]]
    name = "chrono"
    version = "0.4.42"
    source = "registry+https://github.com/rust-lang/crates.io-index"

    [[package]]
    name = "calloop"
    version = "0.14.3"
    source = "git+https://github.com/zed-industries/calloop?rev=3759371f#3759371f"
    """
)

# What cargo writes in test.sh's rewritten tree when the series is right: the git crate lost
# its source and the edge lost its "(git+...)" suffix, nothing else.
REWRITTEN = SERIES.replace(
    ' "calloop 0.14.3 (git+https://github.com/zed-industries/calloop?rev=3759371f#3759371f)",',
    ' "calloop 0.14.3",',
).replace(
    'source = "git+https://github.com/zed-industries/calloop?rev=3759371f#3759371f"\n', ""
)


def parse(text: str) -> dict:
    return lock_edges_check.tomllib.loads(text)


class CompareTest(unittest.TestCase):
    def test_the_offline_rewrite_alone_is_not_a_problem(self):
        self.assertEqual(lock_edges_check.compare(parse(SERIES), parse(REWRITTEN)), [])

    def test_an_edge_cargo_adds_is_reported(self):
        # 2026-11-29: 0219 added chrono to settings_ui's [dependencies] without the lock edge.
        after = REWRITTEN.replace(' "serde",', ' "chrono",\n "serde",')
        problems = lock_edges_check.compare(parse(SERIES), parse(after))
        self.assertEqual(len(problems), 1)
        self.assertIn("settings_ui: cargo added chrono", problems[0])

    def test_an_edge_cargo_drops_is_reported(self):
        after = REWRITTEN.replace(' "serde",\n', "")
        problems = lock_edges_check.compare(parse(SERIES), parse(after))
        self.assertEqual(len(problems), 1)
        self.assertIn("settings_ui: cargo dropped serde", problems[0])

    def test_a_new_crate_without_a_lock_entry_is_reported(self):
        after = REWRITTEN + '\n[[package]]\nname = "story_panel"\nversion = "0.1.0"\n'
        problems = lock_edges_check.compare(parse(SERIES), parse(after))
        self.assertEqual(problems, ["story_panel: a new crate with no entry in the series' Cargo.lock"])

    def test_registry_crates_are_not_compared(self):
        after = REWRITTEN.replace(
            'name = "serde"\nversion = "1.0.228"\n',
            'name = "serde"\nversion = "1.0.228"\ndependencies = [\n "serde_derive",\n]\n',
        )
        self.assertEqual(lock_edges_check.compare(parse(SERIES), parse(after)), [])


class CliTest(unittest.TestCase):
    def run_cli(self, *args):
        script = pathlib.Path(__file__).with_name("lock-edges-check.py")
        return subprocess.run(
            [sys.executable, "-I", str(script), *args], capture_output=True, text=True, check=False
        )

    def test_exit_codes(self):
        with tempfile.TemporaryDirectory() as tmp:
            series = pathlib.Path(tmp, "series.lock")
            good = pathlib.Path(tmp, "good.lock")
            bad = pathlib.Path(tmp, "bad.lock")
            series.write_text(SERIES)
            good.write_text(REWRITTEN)
            bad.write_text(REWRITTEN.replace(' "serde",', ' "chrono",\n "serde",'))
            self.assertEqual(self.run_cli(str(series), str(good)).returncode, 0)
            result = self.run_cli(str(series), str(bad))
            self.assertEqual(result.returncode, 1)
            self.assertIn("cargo added chrono", result.stdout)
            self.assertEqual(self.run_cli(str(series)).returncode, 2)
            self.assertEqual(self.run_cli(str(series), str(pathlib.Path(tmp, "absent"))).returncode, 2)


if __name__ == "__main__":
    unittest.main(verbosity=1)
