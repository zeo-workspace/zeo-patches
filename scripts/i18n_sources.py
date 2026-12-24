"""Which Rust files i18n-extract.py reads, and as what.

Tests, the galleries of components and the programs without a window have no text of the
interface. A character written as an escape (`\\u{2026}`) is read as the character.
"""

import pathlib
import re

# What can hold a brace that is not one: strings (raw ones too), char literals, comments.
NOT_A_BRACE = re.compile(
    # An escape may be a line continuation (`\` then a newline): `\\[\s\S]`, not `\\.`, or a
    # string that wraps flips the quote parity for the rest of the file (acp_thread.rs).
    r'r(#*)"[\s\S]*?"\1|"(?:[^"\\]|\\[\s\S])*"|\'(?:\\[\s\S]|[^\\\'\n])\'|//[^\n]*|/\*[\s\S]*?\*/'
)
# Programs of the command line, tests and measurements: none of them has a window.
WITHOUT_WINDOW = set(
    "ui_macros benchmarks collab edit_prediction_cli edit_prediction_metrics eval_cli eval_utils"
    " extension_cli http_proxy remote_server sandbox_linux sandbox_linux_test streaming_diff"
    " zeo_browser_host ztracing".split()
)
# zeo_i18n has its own catalog; the component galleries show sample text nobody translates; a
# program of the command line and a measurement have no window.
SKIP_CRATES = {"zeo_i18n", "component", "component_preview", "picker_preview"} | WITHOUT_WINDOW

# An inline test module: `#[cfg(test)]`, maybe more attributes over several lines (remote_server's
# tcp.rs puts a multi-line `#[expect(..., reason = "...")]` there), then `mod name {`.
TEST_MODULE = re.compile(
    # Each repetition takes exactly one line -- a blank one, or an attribute to its line's end --
    # and never a newline it could also have left to its neighbour: with `\s*` on both sides of
    # the line break a run of blank lines had exponentially many readings (CodeQL py/redos).
    r"^#\[cfg\(test\)\][ \t]*\n(?:[ \t]*(?:#\[(?:[^\[\]]|\[[^\[\]]*\])*\][ \t]*)?\n)*"
    r"[ \t]*(?:pub(?:\([^)]*\))?\s+)?mod \w+\s*\{",
    re.M,
)
# `Component::description`: what the gallery says of a component, to who writes the program.
OF_THE_GALLERY = re.compile(r"\bfn description\(\) -> [^{;]*\{")


def strip_test_modules(text: str) -> str:
    """The file without the bodies of its inline test modules.

    Until 2026-12-04 the file was cut at the first such module, on the belief that tests sit
    at a file's end; thread_view.rs has one at line 614 of 19,446, so almost all of the agent
    panel's text never reached the catalog. Each module is now removed to its closing brace,
    and the code after it is scanned like the rest. A module whose brace never closes is cut to
    the end, as before.
    """
    return without_blocks(text, TEST_MODULE)


def without_blocks(text: str, opening: re.Pattern) -> str:
    """The file without each block that `opening` starts; it matches to the block's `{`."""
    out = []
    position = 0
    while True:
        match = opening.search(text, position)
        if not match:
            out.append(text[position:])
            return "".join(out)
        out.append(text[position : match.start()])
        depth, scan = 1, match.end()
        while depth and scan < len(text):
            skip = NOT_A_BRACE.match(text, scan)
            if skip:
                scan = skip.end()
                continue
            char = text[scan]
            depth += {"{": 1, "}": -1}.get(char, 0)
            scan += 1
        if depth:
            return "".join(out)
        # Keep the line count, so a later match still knows the line it starts on.
        out.append("\n" * text.count("\n", match.start(), scan))
        position = scan


def on_one_line(text: str) -> str:
    """The source with each text that goes on in the next line (`\\` at the end of this one) on the
    line it starts on, as it is read. What follows it keeps its line."""

    def joined(token: re.Match) -> str:
        lines = token[0].count("\n") if token[0].startswith('"') else 0
        return re.sub(r"(?<!\\)((?:\\\\)*)\\\n\s*", r"\1", token[0]) + "\n" * lines if lines else token[0]

    return NOT_A_BRACE.sub(joined, text)


def source_of(rs: pathlib.Path) -> str:
    """The file as the patterns read it: without its test modules and the words of the gallery, each
    text on one line, and with the character in the place of its escape
    (`"Edit Description\\u{2026}"`), whose braces would pass for a value's."""
    text = strip_test_modules(rs.read_text(encoding="utf-8", errors="replace"))
    text = on_one_line(without_blocks(text, OF_THE_GALLERY))

    def character(escape: re.Match) -> str:
        read = chr(int(escape[1], 16))
        return read if read.isprintable() and not read.isascii() else escape[0]

    return re.sub(r"(?<!\\)\\u\{([0-9A-Fa-f]{1,5})\}", character, text)


def in_folder_of_tests(rel: pathlib.PurePath) -> bool:
    """A folder of tests, or of whole files that an evaluation gives to a model."""
    folders = rel.parts[:-1]
    return any(part.endswith("_tests") or part in ("evals", "fixtures") for part in folders)


def rust_files(tree: pathlib.Path):
    for rs in sorted((tree / "crates").rglob("*.rs")):
        rel = rs.relative_to(tree)
        parts = rel.parts
        if parts[1] in SKIP_CRATES or "tests" in parts or rs.name.endswith("_tests.rs"):
            continue
        # visual_test_runner.rs: the zed crate's macOS screenshot-test binary; its fixtures
        # ("Main worktree with everything") are scenarios, not UI (2026-12-04).
        if rs.name in ("tests.rs", "test.rs", "preview.rs", "visual_test_runner.rs") or (
            "test_support" in rs.name or "test_helper" in rs.name
        ):
            continue
        yield rel, rs


def sources_of(tree: pathlib.Path) -> dict[pathlib.PurePath, str]:
    """The files the second reading takes. `ui` has the components, and each shows what another
    crate hands it."""
    return {
        rel: source_of(rs)
        for rel, rs in rust_files(tree)
        if not in_folder_of_tests(rel) and rel.parts[1] != "ui"
    }
