"""Unit tests for scripts/i18n_indirect.py: one per detour a text takes to the screen.

python3 -I scripts/i18n_indirect_test.py
"""

import pathlib
import sys
import textwrap
import unittest

# `python3 -I` leaves the suite's own folder out of the search.
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import i18n_indirect  # noqa: E402


class DetourTest(unittest.TestCase):
    def shown(self, *files: str, crate: str = "git_ui") -> set[str]:
        sources = {
            pathlib.PurePath("crates", crate, "src", f"file_{index}.rs"): textwrap.dedent(code)
            for index, code in enumerate(files)
        }
        return set(i18n_indirect.indirect_texts(sources))

    def test_a_variable_with_two_values(self):
        code = """
        fn render() {
            let label = if staged { "Unstage" } else { "Stage" };
            Button::new("stage", label);
        }
        """
        self.assertEqual(self.shown(code), {"Unstage", "Stage"})

    def test_the_last_value_before_the_call_counts(self):
        code = """
        fn render() {
            let label = "Never Shown";
            let label = match kind { Kind::Pull => "Pull", Kind::Push => "Push" };
            Label::new(label);
        }
        fn other() { let label = "Elsewhere"; }
        """
        self.assertEqual(self.shown(code), {"Pull", "Push"})

    def test_a_loop_and_a_closure(self):
        code = """
        fn render() {
            for (id, label) in [("a", "Changes"), ("b", "History")] { Label::new(label); }
            let tabs = ["Files", "Tree"].into_iter().map(|name| Label::new(name));
        }
        """
        self.assertLessEqual({"Changes", "History", "Files", "Tree"}, self.shown(code))

    def test_a_constant_and_a_field(self):
        code = """
        const EMPTY: &str = "Nothing Here";
        fn new() -> Self { Self { heading: "Pinned", id: "x" } }
        fn render(&self) { Label::new(EMPTY); Label::new(self.heading); }
        """
        self.assertEqual(self.shown(code), {"Nothing Here", "Pinned"})

    def test_a_function_that_returns_text(self):
        code = """
        fn title(&self) -> &'static str { match self { A => "Tracked", B => "Untracked" } }
        fn count(&self) -> usize { let id = "Not Text"; 1 }
        fn render(&self) { Label::new(self.title()); Label::new(self.count()); }
        """
        self.assertEqual(self.shown(code), {"Tracked", "Untracked"})

    def test_a_parameter_through_the_calls_of_another_file(self):
        shows = """
        fn row(id: &str, label: &'static str) -> AnyElement { Label::new(label) }
        fn outer(text: SharedString) { row("outer-row", text) }
        """
        calls = """
        fn render() { row("first-row", "Commits"); outer("Stashes".into()); }
        """
        self.assertEqual(self.shown(shows, calls), {"Commits", "Stashes"})

    def test_a_closure_that_is_called_by_its_name(self):
        code = """
        fn render() {
            let section = |label: &'static str, count: usize| { Label::new(label) };
            section("MCP servers", 3);
        }
        """
        self.assertEqual(self.shown(code), {"MCP servers"})

    def test_what_display_writes(self):
        code = """
        impl std::fmt::Display for Scope {
            fn fmt(&self, f: &mut Formatter) -> Result {
                match self { Self::All => f.write_str("Everything"), Self::One => write!(f, "One") }
            }
        }
        fn render() { Label::new(Scope::All.to_string()); }
        """
        self.assertIn("Everything", self.shown(code))

    def test_text_another_crate_shows(self):
        code = """
        fn tab_content_text(&self) -> SharedString { "Welcome".into() }
        fn something_else(&self) -> SharedString { "Nobody asks".into() }
        """
        self.assertEqual(self.shown(code), {"Welcome"})

    def test_what_is_compared_searched_or_logged_is_not_shown(self):
        code = """
        fn render() {
            let label = if mode == "Insert" { "Typing" } else { name.replace("Old", "New") };
            log::info!("Drawing");
            Label::new(label).debug_selector(|| "Selector".into());
        }
        """
        self.assertEqual(self.shown(code), {"Typing"})

    def test_the_mark_in_zeos_own_code(self):
        code = """
        fn render() {
            Label::new("TextMate"); // i18n: not text
            // i18n: not text: a name
            Label::new("Emacs");
            Label::new("Shown");
        }
        """
        self.assertEqual(self.shown(code), {"Shown"})

    def test_a_switch_shows_its_label_and_its_description(self):
        code = """
        fn render() {
            SwitchField::new("the-id", Some("Word Wrap"), Some("Long lines".into()), state, toggle);
        }
        """
        self.assertEqual(self.shown(code), {"Word Wrap", "Long lines"})

    def test_a_label_behind_an_id(self):
        code = """
        fn render() {
            DropdownMenu::new("The Id", "Pick One", menu);
            TreeViewItem::new("Another Id", name.unwrap_or("Untitled"));
        }
        """
        self.assertEqual(self.shown(code), {"Pick One", "Untitled"})

    def test_what_stands_beside_the_main_text(self):
        code = """
        fn render() {
            KeybindingHint::with_prefix("Next page:", binding, color).suffix("to go on");
            Tooltip::new(title).meta(if here { "Click to open" } else { "Not here" });
            AlertModal::new("The Id").dismiss_label("Keep it off");
            menu.action_checked("Show Hidden", action, checked);
            menu.submenu_with_icon("More Of It", IconName::Dash, build);
        }
        """
        self.assertEqual(
            self.shown(code),
            {"Next page:", "to go on", "Click to open", "Not here", "Keep it off"}
            | {"Show Hidden", "More Of It"},
        )

    def test_the_sample_of_a_component_is_not_shown(self):
        code = """
        fn preview(_: &mut Window) -> AnyElement { Label::new("Sample") }
        """
        self.assertEqual(self.shown(code), set())


class ReadsAsTextTest(unittest.TestCase):
    def test_words_of_a_person(self):
        for text in ("Changes", "Don't Save", "MCP servers", "(no match)", "any host", "1 file"):
            self.assertTrue(i18n_indirect.reads_as_text(text), text)

    def test_ids_paths_and_code(self):
        for text in ("stage", "row-1", "src/main.rs", "agent::Stop", "--flag", "a_b", "HEAD", "{x} y"):
            self.assertFalse(i18n_indirect.reads_as_text(text), text)


if __name__ == "__main__":
    unittest.main()
