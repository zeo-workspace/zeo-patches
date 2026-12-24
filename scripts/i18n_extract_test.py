"""Unit tests for scripts/i18n-extract.py, on temporary trees only.

python3 -I scripts/i18n_extract_test.py
"""

import importlib.util
import pathlib
import tempfile
import textwrap
import unittest

_SPEC = importlib.util.spec_from_file_location(
    "i18n_extract", pathlib.Path(__file__).with_name("i18n-extract.py")
)
i18n_extract = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(i18n_extract)

CODE = r'''
fn render() {
    Label::new("Cancel");
    Button::new("save-button", "Save All");
    Tooltip::text("Toggle the panel");
    let note = "This setting needs a restart.";
    Label::new("Hello {name}");
    log::info!("Starting the server now");
    Label::new(format!("{} files", n));
    let id = "open-recent"; // a key, not text
}

#[cfg(test)]
mod tests {
    fn t() { Label::new("Only In A Test"); }
}
'''


class ExtractTest(unittest.TestCase):
    def tree(self, code, crate="editor", listed=""):
        """A tree of one file, and the reviewed list that goes with it."""
        root = pathlib.Path(self.enterContext(tempfile.TemporaryDirectory()))
        src = root / "crates" / crate / "src"
        src.mkdir(parents=True)
        (src / "view.rs").write_text(textwrap.dedent(code))
        (root / "reviewed.txt").write_text(textwrap.dedent(listed))
        return root, root / "reviewed.txt"

    def collect(self, code=CODE, crate="editor", listed=""):
        root, reviewed = self.tree(code, crate, listed)
        return {text for text, _ in i18n_extract.collect(root, reviewed).values()}

    def test_ids_match_core_text_rs(self):
        # The same reference vectors core_text_tests.rs asserts in Rust.
        self.assertEqual(i18n_extract.fnv1a64(""), 0xCBF29CE484222325)
        self.assertEqual(i18n_extract.fnv1a64("foobar"), 0x85944171F73967E8)
        self.assertEqual(i18n_extract.core_id("a"), "zed-af63dc4c8601ec8c")

    def test_constructor_literals_and_prose_are_collected(self):
        found = self.collect()
        self.assertTrue(
            {"Cancel", "Save All", "Toggle the panel", "This setting needs a restart."} <= found
        )

    def test_menus_settings_titles_and_placeholders_are_collected(self):
        code = """
        fn menus() {
            menu.entry("Cut", None, cut);
            MenuItem::action("Open Recent", OpenRecent);
            Menu { name: "File".into(), items: vec![] };
            SettingsPageItem::SectionHeader("Interface");
            SettingItem { title: "Interface Language", description: "Pick one." };
            editor.set_placeholder_text("Execute a command…", window, cx);
            let hint = "Coming from Neovim? Use our Vim Mode";
        }
        """
        found = self.collect(code)
        for text in ("Cut", "Open Recent", "File", "Interface", "Interface Language",
                     "Pick one.", "Execute a command…", "Coming from Neovim? Use our Vim Mode"):
            self.assertIn(text, found)

    def test_a_call_split_over_lines_is_collected(self):
        # Measured 2026-12-04: 144 multi-line menu calls, "Amend" and "Signoff" among them,
        # were missed while the extractor matched one line at a time.
        code = """
        fn menu() {
            menu.entry(
                "Amend",
                None,
                amend,
            )
            .toggleable_entry(
                "Signoff",
                signoff,
            );
            Button::new(
                "reset",
                "Reset to Defaults",
            );
            // menu.entry(
            //     "Commented Out",
        }
        """
        found = self.collect(code)
        self.assertTrue({"Amend", "Signoff", "Reset to Defaults"} <= found)
        self.assertNotIn("Commented Out", found)

    def test_submenus_links_toasts_and_headlines_are_collected(self):
        code = """
        fn surfaces() {
            menu.submenu("Layout", build);
            menu.action_checked("Wrap", Box::new(Wrap), on);
            menu.action_disabled_when(busy, "Retry", Box::new(Retry));
            menu.link("Docs", Box::new(OpenDocs));
            Callout::new().description("Saved");
            ModalHeader::new().headline("Rename");
            Toast::new(id, "Copied");
            StatusToast::new("Pushed", cx, |this, _| this);
            MessageNotification::new("Offline", cx);
        }
        """
        found = self.collect(code)
        self.assertTrue(
            {"Layout", "Wrap", "Docs", "Saved", "Rename", "Copied", "Pushed", "Offline"} <= found
        )

    def test_an_http_header_name_is_not_a_menu_header(self):
        code = """
        fn request() {
            builder.header("Accept", "application/json");
            menu.header("Recent");
        }
        """
        found = self.collect(code)
        self.assertIn("Recent", found)
        self.assertNotIn("Accept", found)

    def test_braces_logs_keys_and_tests_are_left_out(self):
        found = self.collect()
        for text in ("Hello {name}", "Starting the server now", "open-recent", "Only In A Test"):
            self.assertNotIn(text, found)

    def test_attribute_reasons_and_test_only_failures_are_not_text(self):
        code = """
        #[expect(
            clippy::large_enum_variant,
            reason = "Boxing the variant costs an allocation per frame."
        )]
        enum E { A }

        fn f() -> anyhow::Result<()> {
            let err = parse("x").expect_err("The parser must reject a lone x.");
            anyhow::ensure!(n > 0, "The count must be positive.");
            ensure!(n > 0, "The count must stay positive.");
            Label::new("Kept Too");
            Ok(())
        }
        """
        found = self.collect(code)
        self.assertIn("Kept Too", found)
        for text in ("Boxing the variant costs an allocation per frame.",
                     "The parser must reject a lone x.", "The count must be positive.",
                     "The count must stay positive."):
            self.assertNotIn(text, found)

    def test_action_names_are_humanized_like_the_palette(self):
        # The vectors of command_palette.rs's test_humanize_action_name.
        h = i18n_extract.humanize_action_name
        self.assertEqual(h("editor::GoToDefinition"), "editor: go to definition")
        self.assertEqual(h("go_to_line::Deploy"), "go to line: deploy")
        self.assertEqual(h("agent::OpenGlobalAGENTS.mdRules"), "agent: open global AGENTS.md rules")
        self.assertEqual(h("editor::OpenURL"), "editor: open URL")
        self.assertEqual(h("editor::OpenURLParser"), "editor: open URL parser")

    def test_declared_actions_contribute_their_action_part(self):
        code = """
        actions!(
            editor,
            [
                /// Goes there.
                GoToDefinition,
                #[action(deprecated_aliases = ["editor::OldName"])]
                OpenURL,
                #[action(name = "FoldAtLevel_1")]
                FoldAtLevel1,
                GoToDefinitionSplit,
            ]
        );

        #[derive(Clone)]
        #[action(namespace = git)]
        pub struct StageAll;
        """
        found = self.collect(code)
        self.assertTrue({"go to definition", "open URL", "fold at level 1", "go to definition split",
                         "stage all"} <= found)

    def test_title_case_follows_heck(self):
        t = i18n_extract.heck_title_case
        self.assertEqual(t("System"), "System")
        self.assertEqual(t("OnLastWindowClosed"), "On Last Window Closed")
        self.assertEqual(t("HTTPServer"), "Http Server")
        self.assertEqual(t("Add to Existing Window"), "Add To Existing Window")

    def test_enum_dropdown_values_are_collected(self):
        code = """
        #[derive(Clone, Copy, strum::VariantArray, strum::VariantNames)]
        pub enum ThemeAppearanceMode {
            /// Light.
            Light,
            Dark,
            #[strum(serialize = "Follow the System")]
            System,
            Custom(u32),
        }
        """
        found = self.collect(code, crate="settings_content")
        self.assertTrue({"Light", "Dark", "Follow The System", "Custom"} <= found)

    def test_an_enum_named_after_the_variants_of_another_is_collected(self):
        # `When to save` of the settings: its four choices were in no language until 2026-12-23.
        code = """
        #[derive(Clone, Debug, strum::EnumDiscriminants)]
        #[strum_discriminants(derive(strum::VariantArray, strum::VariantNames, strum::FromRepr))]
        pub enum AutosaveSetting {
            Off,
            AfterDelay { milliseconds: u64 },
            OnFocusChange,
        }
        """
        self.assertLessEqual({"Off", "After Delay", "On Focus Change"}, self.collect(code))

    def test_an_enum_label_shown_verbatim_is_collected_as_written(self):
        # A dropdown with `should_do_titlecase: Some(false)` shows the strum label as written
        # (base_keymap, line_ending, the sub-threads mode), so both forms are collected.
        code = """
        #[derive(Clone, Copy, strum::VariantArray, strum::VariantNames)]
        pub enum SubThreadsSidebarMode {
            #[strum(serialize = "Hidden (Sub-threads Panel Only)")]
            Hidden,
            #[strum(serialize = "Enforce CRLF")]
            Crlf,
            #[strum(serialize = "Follow The System")]
            System,
        }
        """
        found = self.collect(code, crate="settings_content")
        self.assertTrue(
            {"Hidden (Sub-threads Panel Only)", "Hidden Sub Threads Panel Only",
             "Enforce CRLF", "Enforce Crlf", "Follow The System"} <= found,
            found,
        )

    def test_run_time_text_is_collected_as_a_template(self):
        t = i18n_extract.format_template
        self.assertEqual(t("About {}"), "About %1")
        self.assertEqual(t("Discard {changes} to {count} files?"), "Discard %1 to %2 files?")
        # With a quote, a formatted value, a percent sign: 45 sentences until 2026-12-23.
        self.assertEqual(t(r'Branch \"{name}\" is not merged.'), r'Branch \"%1\" is not merged.')
        self.assertEqual(t("Could not open the log: {error:#}"), "Could not open the log: %1")
        self.assertEqual(t("Zoom {percentage}%"), "Zoom %1%")
        for raw in ("agent-thread-{:?}", "source_branch%5D={} and more", "a {{b}} of {c}", r"a\tb {}"):
            self.assertIsNone(t(raw), raw)
        for raw in ("{}", "{:?} items", "{}%", "plain text", "{name}.rs", "Error: {e:#}"):
            self.assertIsNone(t(raw), raw)
        code = """
        fn render() {
            Label::new(format!("Quit {}", app_name));
            log::info!("{}", format!("Starting {}", x));
        }
        """
        found = self.collect(code)
        self.assertIn("Quit %1", found)
        self.assertNotIn("Starting %1", found)

    def test_a_call_with_its_text_on_the_next_line_is_a_template(self):
        # rustfmt breaks a long call there, and 261 sentences stayed English for it until
        # 2026-12-23.
        code = """
        fn render() {
            Label::new(format!(
                "Failed to restore {} workspaces. Check logs for details.",
                count
            ));
            let id = format!(
                "row-{}",
                index
            );
            log::warn!(
                "{}", format!(
                "Skipping the folder {}",
                name
            ));
        }
        """
        found = self.collect(code)
        self.assertIn("Failed to restore %1 workspaces. Check logs for details.", found)
        self.assertNotIn("row-%1", found)

    def test_a_template_under_the_call_that_only_feeds_an_error_is_left_out(self):
        code = """
        fn open() -> Result<()> {
            File::open(&path).with_context(|| {
                format!("Failed to open the grammar at {}", path)
            })?;
            log::error!("not opened");
            let shown = format!("Couldn't open {}", name);
        }
        """
        self.assertEqual(self.collect(code), {"Couldn't open %1"})

    def test_the_reviewed_list_refuses_and_adds(self):
        code = """
        fn render() { Label::new("Vulkan"); Label::new("Save"); }
        """
        listed = """\
        # Names.
        - Vulkan
        - 3 is not found at all

        # Put together at run time.
        + editor: %1 Comments
        """
        self.assertEqual(self.collect(code, listed=listed), {"Save", "%1 Comments"})
        with self.assertRaisesRegex(ValueError, "neither a comment nor a text: Vulkan"):
            self.collect(code, listed="Vulkan\n")

    def test_each_line_of_a_text_is_an_entry(self):
        code = r"""
        fn render() {
            let hint = "Limits Reached\nTry a narrower search";
            Label::new(hint);
        }
        """
        found = self.collect(code)
        self.assertLessEqual({"Limits Reached", "Try a narrower search"}, found)

    def test_what_the_code_hands_to_the_catalog_need_not_read_as_text(self):
        found = self.collect(
            """
            const RULES: &str =
                "`rm -rf` commands are always blocked.";
            const UNUSED: &str = "`ls` is no text of the interface";
            fn render() {
                ui::zeo_text::translate("<no name>".into());
                ui::zeo_text::translate(SharedString::new_static("(create)"));
                markdown(&ui::zeo_text::translate(RULES.into()), cx);
                StyledText::new("<null>");
            }
            """
        )
        self.assertEqual(found, {"<no name>", "(create)", "`rm -rf` commands are always blocked."})

    def test_a_text_no_catalog_reaches_is_named_with_its_place(self):
        code = """
        fn render() {
            div().child("Thinking").child(format!("Show {} more", n)).child(name)
                // .child("In a comment")
                .child(ui::zeo_text::translate("Loading".into()))
                .child("tab");
        }
        """
        root, reviewed = self.tree(code, listed="- tab\n")
        self.assertEqual(
            i18n_extract.out_of_reach(root, reviewed),
            [
                "crates/editor/src/view.rs:3: Thinking",
                "crates/editor/src/view.rs:3: Show %1 more",
            ],
        )

    def test_the_other_ways_to_draw_a_text_as_it_is_are_named_too(self):
        code = """
        fn render() {
            let message = match style {
                Style::Split if narrow => "Too narrow for two columns".into(),
                _ => SharedString::from("Split"),
            };
            let button = h_flex().id("an-id").child("Open");
            let shown = if name == "main" { "Main branch" } else { name };
            div().child(message).child(button).child(shown.clone());
            table.header(vec!["", "Action", "Source"]);
            request.header("Accept", "application/json");
            details.unwrap_or("No commit message".into_any());
            StyledText::new(format!("{label} (create)"));
        }
        """
        root, reviewed = self.tree(code)
        self.assertEqual(
            [line.removeprefix("crates/editor/src/view.rs:") for line in i18n_extract.out_of_reach(root, reviewed)],
            [
                "4: Too narrow for two columns",
                "5: Split",
                "7: Open",
                "8: Main branch",
                "10: Action",
                "10: Source",
                "12: No commit message",
                "13: %1 (create)",
            ],
        )

    def test_a_word_of_the_interface_among_names_is_named(self):
        code = """
        fn render_match() {
            let (label, positions) = if here {
                ("open this directory".to_string(), vec![])
            } else {
                (candidate.name.clone(), positions)
            };
            let made = format!("Create File: {}", name);
            let known = name.unwrap_or_else(|| ui::zeo_text::translate("No project".into()));
            HighlightedLabel::new(label, positions);
            HighlightedLabel::new(made, vec![]);
            HighlightedLabel::new(known, vec![]);
        }
        """
        root, reviewed = self.tree(code)
        self.assertEqual(
            i18n_extract.out_of_reach(root, reviewed),
            [
                "crates/editor/src/view.rs:10: open this directory",
                "crates/editor/src/view.rs:11: Create File: %1",
            ],
        )

    def test_an_action_of_a_macro_and_one_with_a_list_beside_it_are_found(self):
        code = """
        #[action(namespace = pane)]
        #[serde(deny_unknown_fields)]
        #[action(deprecated_aliases = ["pane::CloseInactiveItems"])]
        pub struct CloseOtherItems {}

        macro_rules! split_structs {
            ($($name:ident => $doc:literal),*) => {$(
                #[action(namespace = pane)]
                pub struct $name { pub mode: SplitMode }
            )*};
        }
        split_structs!(SplitLeft => "Splits the pane to the left.", SplitUp => "Splits it upward.");
        """
        self.assertLessEqual({"close other items", "split left", "split up"}, self.collect(code))

    def test_rendered_file_round_trips_through_the_check(self):
        root = pathlib.Path(self.enterContext(tempfile.TemporaryDirectory()))
        (root / "crates/editor/src").mkdir(parents=True)
        (root / "crates/editor/src/view.rs").write_text('fn f() { Label::new("Cancel"); }\n')
        (root / "crates/zeo_i18n/locales/en-US").mkdir(parents=True)
        out = root / i18n_extract.OUT
        nothing_listed = root / "reviewed.txt"
        nothing_listed.write_text("")
        found = i18n_extract.collect(root, nothing_listed)
        out.write_text(i18n_extract.render(found), encoding="utf-8")
        self.assertIn(f"{i18n_extract.core_id('Cancel')} = Cancel", out.read_text())


if __name__ == "__main__":
    unittest.main()
