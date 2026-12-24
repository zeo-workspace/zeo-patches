"""The texts that reach the screen by a detour, for i18n-extract.py.

That script reads the literal handed straight to a constructor (`Button::new("save", "Save")`)
and any literal that reads as prose. A short text that takes a detour has neither mark:

    let label = if staged { "Unstage" } else { "Stage" };
    Button::new("stage", label)

About 170 words stayed English in the other fifteen languages for that reason until
2026-12-23. This module goes back from what a constructor is given to the literals it can be:

  * a variable of the same function, through `let`, `for` and a closure's parameter;
  * a constant, or a field's value, of the same crate;
  * a function of the same crate that returns text;
  * a parameter, through the calls of its function in the same crate;
  * what `Display` writes for a variant of an enum of the same crate;
  * a function whose text other crates show, by its name (`tab_content_text`).

The source is read with regular expressions, not with a compiler, so what comes back also
holds what is not text: the id beside a label in a tuple, a git command. The caller keeps what
`reads_as_text` and what the reviewed list, i18n-reviewed.txt, does not refuse. In Zeo's own
code the mark that i18n-check.py knows, `i18n: not text`, says the same beside the literal.
"""

import collections
import dataclasses
import pathlib
import re

from i18n_sources import NOT_A_BRACE

STRING = r'"((?:[^"\\\n]|\\.)*)"'
LITERAL = re.compile(STRING)
# What shows its argument through the catalog, and which argument that is.
FIRST = (
    "Label Headline ListHeader ListSubHeader SectionHeader LoadingLabel SpinnerLabel Chip ButtonLink"
    " ToggleButtonSimple ToggleButtonWithIcon ContextMenuEntry ContextMenuSubmenu ListBulletItem"
    " StatusToast MessageNotification PromptButton"
)
SECOND = "Button Toast ConfiguredApiCard DropdownMenu TreeViewItem"
SHOWS = re.compile(
    rf"\b(?P<first>(?:{'|'.join(FIRST.split())})::(?:new|ok|cancel)"
    r"|Tooltip::(?:text|simple|new|for_action|for_action_in|for_action_title|for_action_title_in)"
    r"|KeybindingHint::with_(?:prefix|suffix)|zeo_text::translate)\s*\("
    rf"|\b(?P<second>(?:{'|'.join(SECOND.split())})::new)\s*\("
    # An id, then the label and the description.
    r"|\b(?P<labels>SwitchField::new)\s*\("
    r"|\b(?P<every>Tooltip::(?:with_meta|verbatim_with_meta|with_verbatim_meta)(?:_in)?)\s*\("
    r"|\.(?P<method>label|tooltip_label|selected_label|button_label|dismiss_label"
    r"|primary_action_label|secondary_action_label|title|description|headline|header|meta|suffix"
    r"|entry|toggleable_entry|submenu(?:_with_icon|_with_colored_icon)?|link(?:_with_handler)?"
    r"|action(?:_checked(?:_with_disabled)?)?|placeholder_text|set_placeholder_text|prompt"
    r"|primary_message|secondary_message|more_info_message)\s*\("
)
# `.header("Accept", "application/json")` belongs to an HTTP request, and it has two.
ONLY_ARGUMENT = {"header"}
EVERY_ARGUMENT = {"entry", "prompt", "placeholder_text", "set_placeholder_text"}
# Another crate shows what these return: the workspace a tab's title, the picker its placeholder.
SHOWN_ELSEWHERE = {
    "label",
    "primary_message",
    "tab_content_text",
    "tab_tooltip_text",
    "icon_tooltip",
    "placeholder_text",
    "no_matches_text",
}
# A call that shows none of its literals: a log, a check, an id, a search in a text.
SHOWS_NOTHING = re.compile(
    r"\b(?:format|write|writeln|println|panic|assert|assert_eq|debug_assert|unreachable|bail|anyhow"
    r"|ensure|matches|t|concat|include_str|env)!\s*\(|\blog::\w+!\s*\("
    r"|\.(?:expect|context|with_context|debug_selector|id|group|group_hover|key_context"
    r"|strip_prefix|strip_suffix|starts_with|ends_with|contains|split|split_once|join|replace|get"
    r"|push_str|trim_start_matches|trim_end_matches|eq_ignore_ascii_case|key_binding|icon"
    r"|child|children)\s*\(|\bElementId::\w+\s*\(|\bKeyBinding::\w+\s*\("
)
TEXTUAL = re.compile(r"\bstr\b|\bString\b|SharedString|Cow<|impl Into<")
FUNCTION = re.compile(r"\bfn\s+(\w+)\s*(?:<[^>{(]*>)?\s*\(")
CLOSURE = re.compile(r"\blet\s+([a-z_]\w*)\s*=\s*(?:move\s+)?\|([^|]*)\|[^{;]*(?=\{)")
DISPLAY = re.compile(r"\bimpl\s+(?:std::)?(?:fmt::)?Display\s+for\s+(\w+)\s*(?=\{)")
WRITTEN = re.compile(r"\b([A-Z]\w*)(?:::[A-Z]\w*)?\s*\.to_string\(\)")
NOT_TEXT_MARK = "i18n: not text"
REVIEWED = pathlib.Path(__file__).with_name("i18n-reviewed.txt")
CONSTANT = re.compile(r"\b(?:const|static)\s+([A-Z][A-Z0-9_]*)\s*:\s*[^=;]*=\s*([^;]*);")
FIELD = re.compile(r"\b([a-z_]\w*):\s*(?:Some\()?\s*" + STRING)
BINDING = re.compile(
    r"\blet\s+(?:mut\s+)?(?P<let>\((?:[^()]|\([^()]*\))*\)|[a-z_]\w*)\s*(?::[^=;]*)?=(?!=)"
    r"|\bfor\s+(?P<for>\((?:[^()]|\([^()]*\))*\)|[a-z_]\w*)\s+in\b"
    r"|\((?:move\s+)?\|(?P<closure>[^|\n]*)\|"
)
NAME = re.compile(r"(?<![.\w])([a-z_]\w*)\b(?!\s*(?:\(|::|!))")
KEYWORDS = set(
    "if else match let self cx window move true false in for ref mut return as while loop".split()
)
# Names that say nothing about what they return, whatever crate they are in.
COMMON = set(
    "into clone to_string to_owned as_str as_ref unwrap_or unwrap_or_default map map_or then some"
    " then_some read update new from get color size when child render iter next fmt default len".split()
)
DEEPEST = 3
# Drawn as it is: `.child("Thinking")`, `.child(format!("Show {} more", n))`, a `StyledText` of it,
# `"No message".into_any()`.
AS_TEXT = r"\(\s*(?:SharedString::(?:from|new_static)\(\s*)?(?:format!\(\s*)?" + STRING
BARE = re.compile(
    rf"(?:\.child|\bStyledText::new){AS_TEXT}"
    rf"|{STRING}(?:\.(?:into|to_string)\(\))?\.into_any(?:_element)?\(\)"
)
# Shows a name, with the letters of it that were searched for, and never asks the catalog.
NAMES = re.compile(r"\bHighlightedLabel::(?:new|from_ranges)\s*\(")
TRANSLATE = re.compile(r"\btranslate\s*\(")
# The head of a table, one text for each column, and a variable: `.child(message)`.
TABLE_HEAD = re.compile(r"\.header\(\s*vec!\[")
DRAWN = re.compile(r"\.child\(\s*([a-z_]\w*)(?:\.(?:clone|into|to_string)\(\))*\s*\)")
CALL = re.compile(r"([\w!]+)\s*\(")
# What a value that is only a text may call. An element, whose first literal is its id, calls more.
CONVERSIONS = set("new_static from into to_string to_owned clone format! Some".split())


@dataclasses.dataclass(frozen=True)
class Function:
    name: str
    parameters: tuple[str, ...]
    returns: str
    start: int
    end: int
    path: pathlib.PurePath


def closing(text: str, start: int) -> int:
    """The index after the bracket that closes the one at `start`."""
    depth, at = 0, start
    while at < len(text):
        skip = NOT_A_BRACE.match(text, at)
        if skip:
            at = skip.end()
            continue
        depth += (text[at] in "([{") - (text[at] in ")]}")
        at += 1
        if not depth:
            return at
    return len(text)


def arguments(text: str, start: int) -> list[str]:
    """What stands between the commas of the call whose bracket is at `start`."""
    end = closing(text, start)
    found, at, last = [], start + 1, start + 1
    while at < end:
        skip = NOT_A_BRACE.match(text, at)
        if skip:
            at = skip.end()
        elif text[at] in "([{":
            at = closing(text, at)
        else:
            if text[at] == "," or at == end - 1:
                found.append(text[last:at].strip())
                last = at + 1
            at += 1
    return found


def statement(text: str, start: int, until: str = ";") -> str:
    """From `start` to the end of the expression there."""
    at = start
    while at < len(text) and text[at] not in until and text[at] not in ")]}":
        skip = NOT_A_BRACE.match(text, at)
        if skip:
            at = skip.end()
        elif text[at] in "([{":
            at = closing(text, at)
        else:
            at += 1
    return text[start:at]


def literals_at(expression: str) -> list[tuple[str, int]]:
    """The literals of an expression that can be its value, each with its place: not the pattern
    of an arm, not one side of a comparison, not what a call that shows nothing is given."""
    found, at = [], 0
    while at < len(expression):
        nothing = SHOWS_NOTHING.match(expression, at)
        literal = None if nothing else LITERAL.match(expression, at)
        if nothing:
            at = closing(expression, nothing.end() - 1)
        elif literal:
            before, after = expression[:at].rstrip(), expression[literal.end() :].lstrip()
            if not after.startswith(("=>", "|", "==", "!=")) and not before.endswith(("==", "!=")):
                found.append((literal.group(1), at))
            at = literal.end()
        elif expression.startswith("//", at):
            at = expression.find("\n", at) if "\n" in expression[at:] else len(expression)
        else:
            at += 1
    return found


def shown_literals(expression: str) -> list[str]:
    return [literal for literal, _at in literals_at(expression)]


class Crate:
    """One crate's sources, and where each of its literals can go."""

    def __init__(self, sources: dict[pathlib.PurePath, str], near: bool = False):
        self.sources = sources
        # Only through the variables of the same function.
        self.near = near
        self.functions: dict[str, list[Function]] = collections.defaultdict(list)
        self.inside: dict[pathlib.PurePath, list[Function]] = collections.defaultdict(list)
        self.constants: dict[str, list[str]] = collections.defaultdict(list)
        self.fields: dict[str, list[str]] = collections.defaultdict(list)
        self.displays: dict[str, list[str]] = collections.defaultdict(list)
        # (function, which argument) whose text a constructor in it shows.
        self.shown_parameters: set[tuple[str, int]] = set()
        self.found: dict[str, set[str]] = collections.defaultdict(set)
        for path, text in sources.items():
            self.read(path, text)

    def read(self, path: pathlib.PurePath, text: str) -> None:
        for match in FUNCTION.finditer(text):
            after = closing(text, match.end() - 1)
            body, no_body = text.find("{", after), text.find(";", after)
            if body < 0 or 0 <= no_body < body:
                continue
            parameters = tuple(arguments(text, match.end() - 1))
            function = Function(
                match[1], parameters, text[after:body], body, closing(text, body), path
            )
            self.functions[function.name].append(function)
            self.inside[path].append(function)
        for match in CLOSURE.finditer(text):
            end = closing(text, match.end())
            parameters = tuple(parameter.strip() for parameter in match[2].split(","))
            closure = Function(match[1], parameters, "", match.end(), end, path)
            self.functions[closure.name].append(closure)
            self.inside[path].append(closure)
        for match in DISPLAY.finditer(text):
            body = text[match.end() : closing(text, match.end())]
            self.displays[match[1]] += shown_literals(body)
        for match in CONSTANT.finditer(text):
            self.constants[match[1]].append(match[2])
        for match in FIELD.finditer(text):
            self.fields[match[1]].append(match[2])

    def around(self, path: pathlib.PurePath, at: int) -> list[Function]:
        return [function for function in self.inside[path] if function.start <= at < function.end]

    def function_at(self, path: pathlib.PurePath, at: int) -> Function | None:
        return max(self.around(path, at), key=lambda function: function.start, default=None)

    def literals(self, expression: str, path: pathlib.PurePath, at: int, depth: int = 0) -> list[str]:
        """Every literal `expression`, which stands at `at`, can be."""
        found = shown_literals(expression)
        if depth > DEEPEST:
            return found
        bare = LITERAL.sub('""', expression)
        if self.near:
            return found + self.values_in(bare, path, at, depth)
        for match in re.finditer(r"\b([A-Z][A-Z0-9_]{2,})\b(?!::|\()", bare):
            for value in self.constants.get(match[1], []):
                found += shown_literals(value)
        for match in re.finditer(r"(?:\b|\.)([a-z_]\w*)\s*\(", bare):
            for function in self.functions.get(match[1], []) if match[1] not in COMMON else []:
                if TEXTUAL.search(function.returns):
                    found += shown_literals(self.sources[function.path][function.start : function.end])
        for match in re.finditer(r"\.([a-z_]\w*)\b(?!\s*\()", bare):
            found += self.fields.get(match[1], [])
        for match in WRITTEN.finditer(bare):
            found += self.displays.get(match[1], [])
        return found + self.values_in(bare, path, at, depth)

    def values_in(self, bare: str, path: pathlib.PurePath, at: int, depth: int) -> list[str]:
        """What the variables of an expression, given without its literals, can hold."""
        function = self.function_at(path, at)
        names = [name for name in NAME.findall(bare) if name not in KEYWORDS] if function else []
        return [text for name in names for text in self.values_of(name, function, at, depth)]

    def values_of(self, name: str, function: Function, at: int, depth: int) -> list[str]:
        """What the variable or the parameter `name` can hold at `at`."""
        text, word = self.sources[function.path], re.compile(rf"\b{re.escape(name)}\b")
        bindings = [
            match
            for match in BINDING.finditer(text, function.start, at)
            if word.search(match["let"] or match["for"] or match["closure"] or "")
        ]
        if bindings:
            last = bindings[-1]
            if last["closure"] is not None:
                # `[(a, "Label")].map(|(a, label)| ...)`: what the method is called on.
                start = max(text.rfind(end, function.start, last.start()) for end in ";{")
                value = text[start + 1 : last.start()]
            else:
                start = last.end()
                value = statement(text, start, "{" if last["for"] else ";")
            return self.literals(value, function.path, start, depth + 1)
        parameters = function.parameters
        if not any(re.match(rf"(?:mut\s+)?{re.escape(name)}\s*:", p) for p in parameters):
            # A closure sees what the function around it has.
            outside = [f for f in self.around(function.path, function.start - 1) if f != function]
            around = max(outside, key=lambda f: f.start, default=None)
            return self.values_of(name, around, function.start, depth) if around else []
        has_self = bool(parameters) and re.match(r"&?(?:'\w+\s+)?(?:mut\s+)?self\b", parameters[0])
        for index, parameter in enumerate(parameters):
            named = re.match(rf"(?:mut\s+)?{re.escape(name)}\s*:", parameter)
            if named and TEXTUAL.search(parameter) and function.name not in COMMON:
                self.shown_parameters.add((function.name, index - bool(has_self)))
        return []

    def note(self, expression: str, path: pathlib.PurePath, at: int) -> None:
        line = self.sources[path].count("\n", 0, at) + 1
        for literal in filter(None, self.literals(expression, path, at)):
            self.found[literal].add(f"{path}:{line}")

    def collect(self) -> dict[str, set[str]]:
        for path, text in self.sources.items():
            for match in SHOWS.finditer(text):
                if any(f.name == "preview" for f in self.around(path, match.start())):
                    # The sample of a component, for the gallery that only a developer opens.
                    continue
                given = arguments(text, match.end() - 1)
                if match["second"] or match["labels"]:
                    given = given[1 : 3 if match["labels"] else 2]
                elif match["method"] in ONLY_ARGUMENT and len(given) > 1:
                    given = []
                elif match["first"] or match["method"] and match["method"] not in EVERY_ARGUMENT:
                    given = given[:1]
                for argument in given:
                    self.note(argument, path, match.start())
        for name in SHOWN_ELSEWHERE:
            for function in self.functions.get(name, []):
                body = self.sources[function.path][function.start : function.end]
                self.note(body, function.path, function.start)
        self.follow_parameters()
        return self.found

    def follow_parameters(self) -> None:
        followed: set[tuple[str, int]] = set()
        # A parameter can come from a parameter: again until nothing new shows up.
        while self.shown_parameters - followed:
            pending = self.shown_parameters - followed
            followed |= pending
            names = "|".join(sorted({re.escape(name) for name, _ in pending}))
            call = re.compile(rf"(?<!fn )\b({names})\s*(?:::<[^>]*>)?\(")
            for path, text in self.sources.items():
                for match in call.finditer(text):
                    given = arguments(text, match.end() - 1)
                    for index in sorted(i for name, i in pending if name == match[1]):
                        if 0 <= index < len(given):
                            self.note(given[index], path, match.start())


def indirect_texts(sources: dict[pathlib.PurePath, str]) -> dict[str, tuple[str, set[str]]]:
    """Each literal as written -> (the crate it was found in first, `file:line` of each place).

    `sources` are the files of the tree by their path in it, without their test modules."""
    crates: dict[str, dict[pathlib.PurePath, str]] = collections.defaultdict(dict)
    for path, text in sources.items():
        crates[path.parts[1]][path] = without_marked(text)
    found: dict[str, tuple[str, set[str]]] = {}
    for name in sorted(crates):
        for literal, places in Crate(crates[name]).collect().items():
            found.setdefault(literal, (name, set()))[1].update(places)
    return found


def reviewed(path: pathlib.Path) -> tuple[set[str], dict[str, str]]:
    """What somebody read: the literals that are no text of the interface, and the texts of the
    interface no literal holds, each with its crate."""
    none, shown = set(), {}
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("- "):
            none.add(line[2:])
        elif line.startswith("+ "):
            crate, text = line[2:].split(": ", 1)
            shown[text] = crate
        elif line and not line.startswith("#"):
            raise ValueError(f"{path.name}: neither a comment nor a text: {line}")
    return none, shown


def without_marked(text: str) -> str:
    """The source without the literals that carry the mark, on their line or the one before."""
    lines, before = text.splitlines(), ""
    for index, line in enumerate(lines):
        if NOT_TEXT_MARK in line or NOT_TEXT_MARK in before:
            lines[index] = LITERAL.sub('""', line)
        before = line
    return "\n".join(lines)


def drawn_values(text: str):
    """The literals, by their place, of each variable that is drawn and holds nothing but text."""
    for match in DRAWN.finditer(text):
        # The function around it starts at the last `fn` before; a closure is a part of it.
        function = max(text.rfind("fn ", 0, match.start()), 0)
        name = rf"\blet\s+(?:mut\s+)?{re.escape(match[1])}\s*(?::[^=;]*)?=(?!=)"
        bindings = list(re.finditer(name, text[function : match.start()]))
        if not bindings:
            continue
        start = function + bindings[-1].end()
        value = statement(text, start)
        if set(CALL.findall(LITERAL.sub('""', value))) <= CONVERSIONS:
            # What `format!` is given shows as well, here.
            for literal, at in literals_at(value.replace("format!(", " " * 7 + "(")):
                yield literal, start + at


def named_texts(path: pathlib.PurePath, text: str):
    """(literal, its line) of each text of the interface's own among the names that a list marks
    the searched letters of: `HighlightedLabel::new(if here { "open this directory" } ...)`."""
    asked = [(match.start(), closing(text, match.end() - 1)) for match in TRANSLATE.finditer(text)]
    for start, end in reversed(asked):
        text = text[:start] + re.sub(r"[^\n]", " ", text[start:end]) + text[end:]
    if not NAMES.search(text):
        return
    # What `format!` is given shows as well, here.
    file = Crate({path: text.replace("format!(", " " * 7 + "(")}, near=True)
    for match in NAMES.finditer(text):
        for given in arguments(file.sources[path], match.end() - 1)[:1]:
            for literal in dict.fromkeys(file.literals(given, path, match.start())):
                if reads_as_text(re.sub(r"\{[^}]*\}", "", literal)):
                    yield literal, text.count("\n", 0, match.start()) + 1


def bare_texts(text: str):
    """(literal, its line) of each text that an element of this file gets as it is."""
    found = {(match[match.lastindex], match.start()) for match in BARE.finditer(text)}
    for match in TABLE_HEAD.finditer(text):
        head = text[match.end() - 1 : closing(text, match.end() - 1)]
        found |= {(title[1], match.end() - 1 + title.start()) for title in LITERAL.finditer(head)}
    found |= set(drawn_values(text))
    for literal, at in sorted(found, key=lambda pair: pair[1]):
        start = text.rfind("\n", 0, at) + 1
        if text[start:at].lstrip().startswith("//"):
            continue
        placeholders = "".join(re.findall(r"\{[^}]*\}", literal))
        if re.search(r"[A-Za-z]{3,}", re.sub(r"\{[^}]*\}", "", literal)) and ":" not in placeholders:
            yield literal, text.count("\n", 0, at) + 1


def reads_as_text(text: str) -> bool:
    """Whether a person could be meant to read it: a capitalised word, or several words. An id,
    a path, a key and a command have neither."""
    first = text.lstrip("(0123456789 ")
    if not first[:1].isalpha() or re.search(r"[_{}<>=\\]|::|--|^\S+/\S+$", text):
        return False
    return first[0].isupper() and any(c.islower() for c in first) or " " in text.strip()
