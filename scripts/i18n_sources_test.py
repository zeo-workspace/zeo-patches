"""Unit tests for scripts/i18n_sources.py: which files are read, and as what.

python3 -I scripts/i18n_sources_test.py
"""

import pathlib
import sys
import tempfile
import textwrap
import unittest

# `python3 -I` leaves the suite's own folder out of the search.
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import i18n_sources  # noqa: E402


class SourcesTest(unittest.TestCase):
    def read(self, code: str, file: str = "editor/src/view.rs") -> str:
        """What the patterns get of a tree with this one file: "" when it is none they read."""
        tree = pathlib.Path(self.enterContext(tempfile.TemporaryDirectory()))
        path = tree / "crates" / file
        path.parent.mkdir(parents=True)
        path.write_text(textwrap.dedent(code), encoding="utf-8")
        return "".join(i18n_sources.source_of(rs) for _rel, rs in i18n_sources.rust_files(tree))

    def test_code_after_an_inline_test_module_is_still_read(self):
        # Measured 2026-12-04: thread_view.rs has a `#[cfg(test)] mod … { }` at line 614 of
        # 19,446, and everything after it was cut -- "All items completed" among the rest.
        read = self.read(
            """
            fn top() { Label::new("Before The Tests"); }

            #[cfg(test)]
            mod numbered_tests {
                fn t() { Label::new("Inside A Test"); let s = "}"; }
                fn u() { assert!(ok, "a message that wraps \\
                     over a line"); let c = '{'; }
            }

            fn render() { Label::new("All items completed"); }

            #[cfg(test)]
            mod tests {
                fn t() { Label::new("Only In A Test"); }
            }
            """
        )
        self.assertIn("Before The Tests", read)
        self.assertIn("All items completed", read)
        self.assertNotIn("Inside A Test", read)
        self.assertNotIn("Only In A Test", read)

    def test_a_public_test_module_is_left_out(self):
        read = self.read(
            """
            fn render() { Label::new("Kept Here"); }

            #[cfg(test)]
            pub(crate) mod tests {
                fn t() { Label::new("Hidden papaya reasoning."); }
            }
            """
        )
        self.assertIn("Kept Here", read)
        self.assertNotIn("Hidden papaya reasoning.", read)

    def test_a_test_module_behind_more_attributes_is_left_out(self):
        # remote_server's tcp.rs (Zed 0f009536): `#[cfg(test)]`, then a multi-line
        # `#[expect(..., reason = "...")]`, then `mod tests`. The cut wanted `mod` on the
        # very next line, so the module's strings were reported as untranslated UI.
        read = self.read(
            """
            fn render() { Label::new("Kept Here"); }

            #[cfg(test)]
            #[expect(
                clippy::disallowed_methods,
                reason = "These tests drive real sockets and processes with smol::block_on"
            )]
            #[allow(dead_code)]
            mod tests {
                fn t() { Label::new("Hidden mango reasoning."); }
            }
            """
        )
        self.assertIn("Kept Here", read)
        self.assertNotIn("Hidden mango reasoning.", read)
        self.assertNotIn("These tests drive real sockets", read)

    def test_a_character_written_as_an_escape_is_read_as_itself(self):
        # 0096's "Edit Description\u{2026}" was half English in fifteen languages for this reason.
        read = self.read(
            r"""
            const EDIT: &str = "Edit Description\u{2026}";
            const ZERO: &str = "Zero\u{200b}width";
            const NONE: &str = "Not an \\u{2026} escape";
            """
        )
        self.assertIn('"Edit Description\u2026"', read)
        self.assertIn(r'"Zero\u{200b}width"', read)
        self.assertIn(r'"Not an \\u{2026} escape"', read)

    def test_a_text_that_goes_on_in_the_next_line_is_read_whole(self):
        # Some 80 sentences of the interface were in no language for it until 2026-12-23.
        read = self.read(
            r"""
            fn render() {
                Label::new(
                    "The agent waits for you, \
                     and nothing runs \
                     until you answer.",
                );
                let path = "C:\\";
                // A comment that ends in a backslash \
                Label::new("After It");
            }
            """
        )
        self.assertIn('"The agent waits for you, and nothing runs until you answer."', read)
        self.assertIn(r'let path = "C:\\";', read)
        # What follows keeps its line, which is where a report sends the reader.
        self.assertEqual(read[: read.index("After It")].count("\n"), 9)

    def test_what_the_gallery_says_of_a_component_is_left_out(self):
        read = self.read(
            """
            impl Component for Chip {
                fn description() -> &'static str {
                    "A small label for tags."
                }
                fn preview() -> AnyElement { Label::new("Sample") }
            }
            impl Skill {
                fn description(&self) -> &'static str { "Reads the web." }
            }
            """
        )
        self.assertNotIn("A small label for tags.", read)
        self.assertIn("Sample", read)
        self.assertIn("Reads the web.", read)

    def test_programs_without_a_window_galleries_and_tests_are_not_read(self):
        code = 'fn f() { Label::new("Cancel"); }'
        self.assertIn("Cancel", self.read(code))
        for file in (
            "eval_cli/src/view.rs",
            "zeo_i18n/src/view.rs",
            "component_preview/src/view.rs",
            "component/src/component.rs",
            "editor/src/view_tests.rs",
            "editor/tests/view.rs",
            "zed/src/visual_test_runner.rs",
        ):
            self.assertEqual(self.read(code, file), "", file)


if __name__ == "__main__":
    unittest.main()
