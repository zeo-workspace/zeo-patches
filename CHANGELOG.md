# Changelog

All notable changes to the `zed-patches` repository are documented in this file:
the downstream patch **series** (which patches exist, which were added, retired,
split or renumbered, and which packaged version the series targets) and the
**tooling** under `scripts/` and `release/`.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
This repository has no version of its own and does not follow Semantic Versioning:
a section is keyed by the packaged version (`PVR`) the repository held at the time —
Zeo's, such as `0.2.1_p20261008`, since 2026-10-01, and `app-editors/zed`'s before.
Where the repository carries a `v<PVR>` tag, the heading says *tagged*; the others
say *untagged*. A tag marks the commit that holds `patches/<PF>/`; the first six
were created after the fact, on 2026-10-03, when `zeo-bin` moved to GitHub releases.

How it is kept: open entries under `[Unreleased]` as changes land, and rename the
section to the `PVR` when the package is cut. A tooling change goes in the section
of the series the repository held when it landed; the two that were prerequisites
of the next cut (the retarget to `app-editors/zeo`, and story 026's changelog gate)
are filed with that cut. **A patch's reasoning lives in its format-patch header**,
above the `---`, which `refresh.sh` carries forward byte for byte — not here. **What
a user sees lives in [`zeo/CHANGELOG.md`](../zeo/CHANGELOG.md)**; an entry here only
names the patch, its `USE` condition and the Zeo version that records it. This file
is for the maintainer: what changed in the series and in the tools, and what to do
differently because of it.

Before 2026-10-01 the series targeted `app-editors/zed-<PV>` snapshots, one
directory per `PF`, often several a day. Those sections are grouped by Zed minor
version, as a range of `PF`s dated by the last commit in the range; refresh-only
bumps inside a range are summarised rather than listed one by one.

## [Unreleased]

Next free number: `0685`.

## [0.69.0_p20261222] — 2027-01-01

635 patches (`0679`-`0684` new) on Zed `f8d55a03`, as 0.68.0.

### Series

- `0679` -- new (`claude-agent-acp-plus`, after `0675`, the only patch that touches the same files): one window
  for the projects that ask azukari at the same time. It shows something new only with `app-crypt/azukari` 0.5.0,
  which is asked for its version first, so the ebuild's minimum stays at 0.4.0.
- `0680` -- new (`claude-agent-acp-plus`, after `0679`), operator's rule of 2026-12-30 (parity item 310): a thread
  left in bypass reopens in bypass only when its agent runs in the jail. Outside it opens in the agent's own mode; the
  record keeps the bypass until another mode is chosen. Codex (`agent-full-access`) and Gemini (`yolo`) follow it too;
  the jail runs neither, so they never get it back by themselves. `0324` (`kekkai`) tells it where the agent runs.
- `0681` -- new (`claude-agent-acp-plus`, after `0680`): the first prompt of a thread waits, ten seconds at most, for
  the answers to the mode and options Zeo gives it: the record of a reopened thread, the defaults of a new one. The
  tui refuses a mode once a turn starts.
- `0324` -- outside the jail the bypass default of Codex and Gemini is dropped too. **The rule itself did not hold:**
  the connection read its defaults from the settings again as it opened, which brought a dropped bypass back outside
  the jail and lost Start in Bypass inside it. It is applied to that reading now, and to a connection over ACP
  version 2, which reads them by itself.
- `0682` -- new, ungrouped, after `0481`: `zbus` 5.19.2 and 6.10.0 and `zvariant` 5.15.2 in the lock (item 321:
  RUSTSEC-2026-0724, -0740, -0741). **The ebuild's `CRATES` change with it**, four of them new, `libc` among the
  others. The crates are a day old: the seven-day wait is waived in this workspace.
- `0683` -- new (`claude-agent-acp-plus`, after `0681`): `session/fork` carries the `_meta` of `session/new`. A
  sub-thread's agent ran without `strictMcpConfig` and without Zeo's skills, and started the plugins' own MCP servers.
  `0251` (`kekkai`) adds the jail's two arguments to it, so it changed too.
- `0684` -- new (`azukari`, after `0676`): a running MCP server starts again when one of its secrets has another value
  in azukari (`value_since_s`, 0.4.0 and later). One watch of azukari's folder for all projects, beside `0677`'s own.
- `0450` -- `session/rewind` over ACP v1 has its own messages, which the ACP crate drops from version 1 in 5.10.0
  (item 313). The JSON is the same, and the crate stays at 5.9.0.
- `0070` -- header only: the tui no longer lists `session/fork` (item 308).
- `0146`, `0152`, `0298`, `0552`, `0673` -- regenerated for the lines above; what they change is the same.

## [0.68.0_p20261222] — 2026-12-27

Series `zeo-0.68.0_p20261222` on Zed `f8d55a03`, GPUI `ae352876`, as 0.67.0: 629 patches, the 0.67.0
series, nothing dropped, plus 16: `0663`-`0678`. Next free number: `0679`. **Needs `app-crypt/azukari` 0.4.0
(`0675`-`0678`), and the two go out together:** azukari 0.4 does not read the `secret://` that 0.67.0 writes,
and this series does not write it. The ebuild asks for `sys-apps/kekkai` 3.10.2-r1 (`0677`).

### Series

- `0666` -- new, ungrouped, after `0614`: `App::open_url` is the one place that decides what a link may open.
  The reading of an address moved from `0614`'s crate to `util`, and `0485` and `0634` meet other lines.
- `0668`, `0669` -- new, ungrouped, after `0652`: texts that never asked the catalog, and 546 more in each of
  the sixteen catalogs. `0256`, `0365` and `0415` no longer take away or add texts that the extraction of their
  time saw wrongly.
- `0670` -- new, ungrouped, after `0459`: the five ports of a kernel. **A defect of Zed's own, with no issue
  there** (searched on 2026-12-23); drop it when Zed holds the ports together.
- `0671` -- new (`kyomei`, after `0657`): the state of an account's login. `0658` uses it.
- `0663`-`0665` -- new (`containers`, after `0656`).
- `0667` -- new (`kekkai`, after `0647`): three more metadata addresses. The report is public and fixed in ai-jail
  3.10.2 (`GHSA-g9fx-fm25-7pqp`), so nothing holds it back any more.
- `0672` -- new (`claude-agent-acp-plus`, after `0653`), Zed discussion #65983: a double click in the project panel
  opens a binary file in the system's app. Off by default.
- `0673` -- new (`claude-agent-acp-plus`, after `0672`), Zed discussion #68452: the prompt an agent suggests, in the
  empty composer. Off by default. **Shows nothing with a Plus adapter that does not send one:** the adapter's half is
  the local branch `feat/prompt-suggestions` (`25b031c`), and needs an adapter release after 0.45.1.
  It also corrects **a defect of Zed's own**, seen on screen only: an editor that grows with its text did not wrap a
  placeholder set later (`AutoHeightLayoutKey`). Drop that hunk when Zed holds the placeholder in the key.
- `0674` -- new (`devtools-panel`, after `0609`), Zed discussion #66551: `zeo --threads`, `--thread` and `--send`. It
  sits in that group because it extends the list of clients `0063` made; without that `USE` the command is not there.
- Corrected in place: `0182`, `0313`, `0658` (a text each), `0590` (an unused `mut` on Windows), `0614`.
- Corrected for macOS, where 0.67.0 did not compile (first run on a Mac, 2026-12-24): `0058` (a method of
  `gpui::AppContext`, not imported), `0052` (two tests of the socket), `0315` (`mac_only_instance.rs` did not know the
  Zeo channel: the next error, which the Mac had not reached), `0067` (`Unlicense` in the accepted licences, so
  `script/bundle-mac` passes cargo-about). `0063` and `0674` move by lines only.
- Corrected again for macOS, after the first Mac that compiled and linked all of Zeo (2026-12-25): `0315` (`cargo bundle`
  packaged the first binary by name, `zed-visual-test-runner`, which the build never makes). Two tests of what macOS does
  not allow run on Linux alone: `0057` (a folder whose name is not UTF-8), `0551` (a path of 4000 bytes). `0211` moves by
  lines only.
- `0675` -- new (`claude-agent-acp-plus`, after `0673`): the crates `zeo_azukari` (azukari's client: its commands and
  the seat where it asks its questions) and `secret_questions` (the window that shows them, and the question before a
  secret is pasted into a message). For an agent in a jail the question shows the program inside and where the jail
  sends the value; kekkai's options, forty and more, open with a button. An agent that did not start because the
  operator said no says so in its panel. A pasted secret may go to the project's jailed agent too. In that group
  because `azukari` and `kekkai` use both crates, each without the other.
- `0676` -- new (`azukari`, after `0488`): an MCP server's references are `[azukari:VARIABLE:id]`. An entry with
  `secret://` does not start, and says which command moves it. One whose secret was not released says which and why.
- `0677` -- new (`kekkai`, last of the group): the Secrets page, a jail's secrets and an extension's are azukari's.
  The crate `secret_vault` goes; `oo7` stays in the lock file and in `CRATES`, because GPUI uses it. Its hunks in
  `Cargo.lock` and two sources have one or two lines of context: the usual three include lines only a build with
  `kyomei` has.
  An agent in a jail keeps the value it was started with, so its panel asks for a restart when azukari has another one
  or other hosts; the crate `agent_sandbox` watches the safe's folder for that, and never asks for the password.
  A bar in the thread says so too, and when a secret was chosen or taken away since the agent started: it names the
  variables and has the button that restarts it.
  **A yes to some of the secrets starts the agent with those only when kekkai has `--secret-if-set`** (3.10.2-r1).
  With an older kekkai it is all or nothing, as Zeo reads from `kekkai --help`.
- `0678` -- new (`azukari-kekkai`, last): a key in plain text moves into azukari's safe, which asks first.
- **The group `azukari-kekkai` (`0271`, `0299`, `0302`, `0304`, `0480`, `0567`) moved to the end of the series**,
  after `0677`, which writes the page they change. The ebuild's `PATCHES+=()` has to move with it.
- Rewritten for those four, with no change in what they do: `0058`, `0162`, `0223`, `0253` (the lock file, or the
  lines around), `0256` (two element names that were in the catalog as texts), `0271`, `0480`; `0398` holds azukari's
  row of `companions`.

### Tooling

- **`check-sync.sh` also compares where the ebuild has each patch** (`patch-groups-check.py`): the USE condition its
  group names, and the order. It compared names only. In 0.66.0 and 0.67.0 the ebuild has the `kekkai` group that
  follows the `containers` group (`0548`-`0553`; in 0.67.0 also `0595`, `0632`-`0638`, `0646`-`0649`, `0654`, `0662`)
  inside `if use containers`. With the default flags nothing changes. `USE="kekkai -containers"` builds a jail without
  them, and `USE="containers -kekkai"` stops at the first. The ebuild of 0.68.0 has them where they belong.
- **`darwin-check.sh` reaches every crate, the `zed` binary included, and cargo's exit status decides.** Three build
  scripts want Apple's SDK and were left to fail. Cargo never starts what depends on them and does not name it, so the
  check said "held back: none" while `devtools_bridge`, `agent_ui`, `sidebar` and others had not been looked at. They get
  stand-ins now (`scripts/darwin-sdk-stub/coreaudio.h`, empty WebRTC ninja files, a `cmake` that does nothing), a crate
  that was not reached fails the run by name, and the test code of `agent_sandbox` and `devtools_bridge`, which the Mac
  runs, is checked too. It also works on a desktop whose cargo config names `sccache`.
- `release/macos/build.sh` gives the tests a `.git` at the root of the source, by which they find Zed's assets: 237 of
  the 239 failures on that Mac were this.
- `build-in-container.sh` no longer writes `Unlicense` into Zed's list: `0067` carries it.
- `test.sh` lists `secret_questions` and `zeo_azukari`, and no `secret_vault`: it is the first crate that one patch
  of the series makes and a later one deletes, and the run stopped there. `darwin-check.sh` needs no exception for it
  any more.
- **`i18n-extract.py` finds the texts that take a detour.** It saw a text written where it is drawn, and one
  that reads as a sentence; about 300 short ones ("Changes", "Pinned", "Don't Save") came through a
  variable, a constant, a field or a function, and stayed English in fifteen languages. `i18n_indirect.py`
  follows those, `i18n_sources.py` says which files are read (no tests, no program without a window, no
  words of the component gallery) and reads `\u{2026}` as the character. A text of several lines gives an
  entry for each.
- **And the sentences whose code does not look like one.** Four forms, about 150 texts, found by writing down
  every text a debug build drew in 29 scenes and reading what the catalog had not answered: a literal that
  goes on in the next line (`\` at the end of this one); a template with a quote or a formatted value
  (`Branch \"{}\" is not fully merged`, `Could not open the log: {error:#}`); an enum named after the
  variants of another (`strum_discriminants`); an action that a macro of its own declares. A template under
  `.with_context(|| {` only feeds an error, and is left out.
- **`i18n-reviewed.txt`, written by hand:** a literal that is no text of the interface, and a text of the
  interface that no literal holds ("1 hour ago"). `check-strings.sh` is exact now: 0 new, 0 gone and 0 bare,
  or it exits 1 and names each. "bare" is a text an element draws as it is, where the catalog has no say:
  pass it through `ui::zeo_text::translate`. **Read its list at every bump.**

### Evidence

On the build host, 2026-12-27:

- The whole suite, 12940 tests: all but one pass. That one is Zed's `test_extension_store_with_test_extension`, which wants
  rustup and passes in the run made for it. One more passed its 60 s limit beside another build and passes by itself.
- With groups left out, the same one apart: without `containers` 12852, without `azukari` 12890, without `kyomei` 12718,
  without `kekkai` and what needs it 11537, without any optional group 10689. macOS's selection, on Linux: 2579.
- The 320 selections of USE that the ebuild allows apply. Clippy passes on the 74 crates this version touches.
- A real `emerge` of the ebuild with kekkai 3.10.2-r1 and azukari 0.4.0: 627 patches with these flags, none with fuzz.
- The binary of that package on a virtual screen: a safe made, a key moved out of the settings, released to its server;
  and forty first openings.

Not tried: macOS and Windows builds of this series, and a conversation with an agent that is logged in.

## [0.67.0_p20261222] — 2026-12-23

Zeo `0.67.0` on Zed `f8d55a03`, as `0.66.0`; GPUI stays at `ae352876`. Series
`zeo-0.67.0_p20261222`, 613 patches: the 0.66.0 series, nothing dropped, plus 84: `0570`-`0574`,
`0580`-`0590`, `0592`-`0595`, `0597`-`0610`, `0612`-`0658`, `0660`-`0662`. `0575`-`0579`, `0591`,
`0596`, `0611` and `0659` were never used.

### Series

- Ports of open PRs of Zed, each read line by line before it entered (what was read, and what we do
  differently, is in the header): `0580` (#68421; #68375 is the same change), `0581` (#68102), `0582`
  (#67518), `0583` (#62499), `0584` (#68351), `0587` (#66456), `0592` (#66590), `0597` (#68427), `0600`
  (#65594), `0601` (#68133), `0602` (#68405), `0603` (#67300), `0612` (first half of #65991), `0617`
  (#66179), `0618` (#65673), `0619` (#68354), `0620` (#59746), `0621` (#60725), `0622` (#66552), `0623`
  (#60143), `0624` (#68005), `0630` (#65046); and `0640`, GPUI #715, merged after our GPUI. **Drop each one
  when Zed carries it.** `0585` does what #66988 asks in another way.
- Corrections of our own for issues of Zed that have no PR we could take: `0588` (#64697), `0589` (#66217),
  `0598` (#65026), `0599` (#59279), `0613` (#13838), `0614` (#67786), `0615` (#59909, #64742), `0616`
  (#57036), `0626` (#64561), `0627` (#56592), `0628` (#64231), `0629` (#65581), `0631` (#68325). Look whether
  Zed closed the issue at each bump.
- `0580`-`0590` -- new, ungrouped, after `0561`: git. `0590` closes a hole of ours: `0497` and the
  checkpoints copied `.git/index` through a link that a jailed agent can put in its place.
- `0592`-`0594` -- new, ungrouped, after `0590`: the git panel by repository. `0595` (`kekkai`, after
  `0553`): `0407`'s warning in the section of its repository.
- `0612`-`0631` and `0660` -- new, ungrouped, after `0594`: editor, terminal, Markdown, window. **`0660`
  repairs `0284`** (Zed #66837): it touches the lines `0284` added, and has to stay, rewritten, when
  `0284` goes, because Zed's PR has the defect.
- `0639`-`0645`, `0650`, `0651` -- new, ungrouped, after `0660`: notebooks.
- `0599`, `0602`, `0603`, `0606` -- new, ungrouped, after `0651`. `0603` and `0606` are one defect in
  two places: Linux calls the file of a running program that was replaced "name (deleted)".
- `0597`, `0598`, `0600`, `0601`, `0604`, `0605` -- new (`claude-agent-acp-plus`, after `0564`): the
  approve keys, the queue, the focus. `0607`, `0608`, `0610` -- the same group: the limit of threads per
  project, and a thread archived while it is open. `0609` (`devtools-panel`, after `0476`).
- `0570` -- new (plus, after `0610`); `0571`-`0574` (`containers`, after `0489`): the containers beside the
  conversation. The group needs the plus group, as before.
- `0632`-`0638`, `0649`, `0648`, `0662` -- new (`kekkai`, after `0647`): an exposed project waits for its
  review. **`project::zeo_review_pause` is the one place that says which folders wait;** a new way to start
  a program of the project has to ask there. `0662` is the kernels: opening a notebook, or a Python file,
  ran the project's Python.
- `0646`, `0647` -- new (`kekkai`, after `0595`): a private host as a local port, `--forward-host`. **It
  needs `kekkai` 3.10.0-r1**; with an older one the switch is greyed out and says so.
- `0652`-`0658` -- new, `0652` ungrouped, the others in the group of what they change: `0195` and `0261`
  translated any text a label was given, the user's names too. **From here on a label, button, tooltip
  or menu entry whose text is not Zeo's own takes the `verbatim` twin of its constructor.** The stand-in
  for a missing name goes through `ui::zeo_text::translate` where it is chosen.
- `0661` -- new, ungrouped, after `0660`: the buttons of a diff's toolbar.
- Gates, on bentoo-lab, all passed: full suite 12796, GPUI's own tests 854, without kyomei 12575,
  without containers 12712, without kekkai 11429, every optional group off 10594. One test of Zed,
  `test_extension_store_with_test_extension`, builds an extension with rustup, which the suite does
  not find there, and was run by itself. Clippy is clean over the 58 crates touched, tests included;
  the type check for macOS passes; each of the 320 USE selections applies; the scripts' self-test,
  130.

### Tooling

- `darwin-check.sh` runs again: GPUI `ae352876` keeps Metal in a crate of its own.
- `release/macos/build.sh`: a failed test no longer ends the run. Everything after it is still built and
  tested, and the run fails at its end with the names.
- `selftest.sh` passes in a container too: a fixture of the protocol check used process 1 as one that
  cannot be read, and in a container it is the caller's own.

## [0.66.0_p20261222] — 2026-12-23

Zeo `0.66.0` on Zed `f8d55a03` (from `424843ec`); GPUI stays at `ae352876`. Series
`zeo-0.66.0_p20261222`, 529 patches: the 0.65.0 series, nothing dropped, plus 64: `0490`-`0503`,
`0506`-`0514`, `0520`-`0532`, `0538`-`0545`, `0548`-`0554`, `0556`-`0564`, `0566`-`0569`.

### Series

- Rebase: `refresh.sh` carried the series without a conflict; three upstream commits, none in the
  editor.
- Ports from Zed and GPUI, each read line by line before it entered (what was read, and what we do
  differently, is in the header): `0496` (Zed #68252), `0498` (first half of #63406), `0500`
  (#68487), `0501` (#63347), `0503` (#68468), `0506` (#65827), `0512` (#68454), `0513` (#68451),
  `0520` (#68023), `0521` (GPUI #494), `0522` (GPUI #362), `0523`-`0525` (GPUI `86601094a`,
  `3adaec0ef`, `4d6992de2`), `0531` (#66535), `0556` (#68371). **Drop each one when Zed carries it.**
- `0490`-`0495` -- new: tabs left unused close by themselves (Zed discussion #68126), off by default.
  `0490`-`0493` ungrouped; `0494`, the Settings rows, in `claude-agent-acp-plus` after `0485`; `0495`
  in `claude-code-ide` after `0477`.
- `0496`-`0503` -- new, ungrouped, after `0493`: git. `0497` (Zed #52265), `0499` (#61904) and `0502` are
  ours. `0503` is last and can be left out alone: it makes the project scan the repositories inside
  ignored folders, up to 4,096 folders, and logs what it cost ("first scan of … took N ms").
- `0506`-`0514` -- new, ungrouped, except `0508` (tests for `0277`, right after it, in `kekkai`):
  settings that stop reloading, a login shell without an end, what a language server overwrites,
  who dies first when memory runs out.
- `0520`-`0527` -- new, ungrouped: the GPUI ports above, and our `0526` (no control characters typed
  into a terminal with a file's name) and `0527`.
- `0528`-`0531` -- new (`claude-agent-acp-plus`, after `0448`): old threads, dead agents, the queue.
  `0532`, tests only, after `0478` (`kyomei`).
- `0538`-`0541` -- new (plus, after `0531`): the question before archiving, the keys of the predicted
  word, their catalogs. `0542`-`0544` (`kyomei`, after `0454`): the active account on screen and in
  the swap's policy. `0545` (`kyomei-kekkai`, after `0479`): the same from a jail, tests only.
- `0548`-`0553` -- new (`kekkai`, after `0489`'s group): the question before an agent Zeo cannot jail, EXPOSED
  PROJECT, the two lists of the jail page (`--allow-private-host`, `--deny-path`). **Security:** `0552`
  refuses a jailed agent the ACP requests Zeo carried out on the host (`fs/read_text_file`,
  `fs/write_text_file`, `terminal/create`); `0553` spells the `.env` masks so that kekkai does not read
  a folder's name as a pattern. `0554`, tests only, after `0479`.
- `0562` -- new, ungrouped, after `0566`: `assets/hooks/wait-for-github-actions.sh`, the script a Claude
  Code hook runs (`asyncRewake`), with its bats beside it. `0563` and `0564` (plus, after `0541`): the
  Hooks view's ready-made hooks, which install it, and their catalog.
- `0556`-`0561` -- new, ungrouped, after `0562`: notebooks.
- `0566` -- new, ungrouped, after `0527`: two systemd drop-ins, for the units KDE and GNOME start Zeo
  in. Text files: the ebuild, `zeo-bin` and the portable packages install them.
- `0567` -- new (`azukari-kekkai`, after `0480`): the look for plain keys (`0299`, `0302`) no longer needs a
  file system when it has nothing to move. Tests of other crates failed on it, all of Vim's.
- `0568`, `0569` -- new (plus, after `0448`): the search of the Settings window compares the text on screen
  besides the English one; three labels that a pattern left half in English, in the catalogs.
- Gates, on bentoo-lab, all passed: full suite 12310, GPUI's own tests 844, without kyomei 12091,
  without kekkai 11512, without any optional group 10326; clippy clean, tests included, in the 27
  crates touched; each of the 320 USE selections applies. Three tests needed something first, and no
  shipped code did: `extension_store_test` hid from the full run (the lab project's cargo home has no
  rustup) and ran apart, 54 of 54; `test_tool_authorization` depended on the order of the scheduler,
  and now holds over 100 orders; `0529`'s test called a helper of `devtools-bridge`, and did not
  compile without it. It changed after the other runs, and was seen to fail without its fix again.

### Tooling

- `test.sh` also tests `terminal` and `terminal_view`, which `0492` changes, `git_ui` and `git_ui_core`,
  and `vim`, which no patch touches: its tests could not start from 0.50.0 to 0.65.0 and nothing said
  so (`0567`).
- `release/portable/`: the packages stage and list `0566`'s drop-ins.
- The ebuilds: `app-editors/zeo` always needs `dev-vcs/git`; USE `spell` (on) and `jupyter` (off) only
  bring programs in; `assets/licenses.md` is written when the source is prepared.

## [0.65.0_p20261220] — 2026-12-22

Zeo `0.65.0` on Zed `424843ec`, as 0.64.1. Series `zeo-0.65.0_p20261220`, 465 patches: the 0.64.1
series, nothing dropped, plus `0482`-`0484` and `0487`-`0489`.

### Series

- `0482`, `0483` -- new, ungrouped, after `0481`: `hooks.json`, the hooks only the native agent runs,
  the setting `agent.claude_code_hooks` that leaves Claude Code's out, and their catalogs. `0484`
  (`claude-agent-acp-plus`, after `0445`): that setting's row.
- `0487` -- new, ungrouped, after `0486`: an ACP v2 session starts with an MCP server named by a bare
  program (`npx`, `uvx`). `0488` (`azukari`, after `0311`): a server whose env holds `secret://`
  references is started through azukari in an external agent too.
- `0306` -- the stand-in server of `remote_server`'s stdio tests keeps its output open. It closed it,
  which `0306` reads as an exit, so `test_remote_context_server_receives_env_over_stdin` failed
  now and then. Nothing Zeo runs changed.
- `0489` -- new, in a group of its own (`containers`, `USE=containers`, on by default): the
  Containers panel. `test.sh` tests its crate, `containers_panel`.

## [0.64.1_p20261220] — 2026-12-21

Zeo `0.64.1` on Zed `424843ec` (from `82c2690b`); GPUI stays at `ae352876`. Series
`zeo-0.64.1_p20261220`, 459 patches -- the 0.64.0 series, nothing dropped, plus `0463`-`0467`,
`0470`-`0481`, `0485`, `0486`. `0468`, `0469` and `0482`-`0484` are not used here.

### Series

- Rebase: three upstream commits, and `refresh.sh` carried the series without a conflict.
- `0463`-`0465` -- new: files in a folder a jail writes are opened once and checked (one helper,
  `private_file`); what a jail adds to the Claude folder is moved aside; Zeo's git runs no program
  that a repository a jailed agent can write names.
- `0466`, `0467`, `0470`-`0476` -- new: read-only folders a jail would not keep, the trust of a
  root `.git`, "which files does a jailed agent write" asked in `project` without the jail, a
  login's own launch, the form of an allowed host, `.env` masks for every folder, one Stop Agent
  question, references in an extension server's settings, the question before a dev server.
- `0477`-`0480` -- new: the Claude Code server's clients, starts that wait for kyomei, the account
  of a jailed folder, a key moved to the vault.
- `0481` -- new: `serde_json` 1.0.157 and `wasmtime` 48.0.12. `Cargo.lock` differs from Zed's by
  these; drop the patch when Zed carries them.
- `0485` -- new (after `0445`): the browser list and `open_links_in_private_window`, a key of the
  user's settings only. Its Windows half compiles only in `scripts/release-windows.sh`.
- `0486` -- new (catalog, last): Zed's `search.focus_results_on_confirm` in sixteen languages.
- Changed in older patches: `0022`, `0098`, `0147`, `0177`, `0221`, `0223`, `0237`, `0239`, `0251`,
  `0259`, `0277`, `0298`, `0391`, `0398`, `0413`, `0415`. `0454` was regenerated in context only,
  because `0485` now comes before it. The other patches changed only in offsets, index lines and
  context.
- `companions`: kekkai >= 3.10.0 (`0207`) and kyomei >= 0.10.1 (`0478`), in both ebuilds.
- Gates, on bentoo-lab: full suite 10794 passed on the final series. The variants and clippy ran
  before the last two layout edits (`0472`, `0473`): without kekkai 10082, without kyomei 10599,
  without voice 10518, all passed. The Windows build compiled `0485`'s registry code.

### Tooling

- `rebrand/` -- six strings of Zeo's own that name Zed on purpose join the list.
- `.lab.toml`: builder image `20261221-4c5da67d166b`, built from a local overlay snapshot; rebuild
  it from the published overlay after the release.

## [0.64.0_p20261218] — 2026-12-19

Zeo `0.64.0` on Zed `82c2690b` (from `7de85334`); GPUI stays at `ae352876`. Series
`zeo-0.64.0_p20261218`, 440 patches -- the 0.63.0 series, nothing dropped, plus `0418`-`0436`,
`0440`-`0462`.

### Series

- Rebase: `refresh.sh` carried the series with no reordering. Three patches were resolved by
  hand after Zed #67002, which reads a Jupyter kernel's environment from the local Python
  environment; each header gains an "Adapted to 82c2690b" paragraph:
  - `0330` -- the project's environment is resolved before upstream's new `command()` and its
    kernelspec probe, and passed through both.
  - `0401` -- the safe-path prelude covers both of upstream's probes.
  - `0415` -- in a jailed project the new probe runs inside the jail, never on the host.
- `0418`-`0424` -- new (plus): the history card on Up only from the start of the draft and on
  Ctrl-Up from anywhere; the Drill In view on a double click; corrections last in the composer's
  menu, with the suggestion card and strip removed (supersedes `0361`'s strip and `0385`'s card;
  `agent.spell_check_suggestion_strip` is accepted and ignored); the grey text completes the word
  being typed. Catalogs `0420`, `0424`.
- `0425`-`0431` -- new (plus): the spell checker in five more fields through one entry point,
  `attach_spelling`; the /btw card's menu; the dictionaries from four letters; a completed word
  rests; the sidebar's Rename. Catalogs `0427`, `0429`.
- `0432`-`0436` -- new (plus): sub-threads one level deep, held by the store's `set_parent`; the
  one-time move of older grandchildren, with its undo, in a database domain of its own, taking
  their Agent Tasks items along; sub-threads follow a pin; Drill In is the thread list,
  filtered. Catalog `0436`.
- `0440`-`0443` -- new (ungrouped, after `0412`): the git panel's line-count orders (#68292),
  `open_links_with` (#24435), the tab border tokens (#46803), the catalog of `0440`.
- `0444`, `0445`, `0448` (plus), `0446` (devtools-panel), `0447` (voice), `0449` (kekkai), `0454`
  (kyomei) -- new: the "Zeo edit" badge and the navbar's badges, a test that fails on a row of
  Zeo's without one, the rows of the settings that lived in settings.json only, the /btw card
  floating on an empty thread. A new Zeo setting needs its row and its badge from here on.
- `0450`-`0453`, `0455`, `0456` -- new (plus): `session/rewind` over ACP v1, the question about
  the files, the sub-thread where the agent cannot rewind in place, "Rewind to Here" with the
  same answers. Catalog `0453`.
- `0457`, `0459`, `0460` (ungrouped), `0458`, `0461` (plus) -- new fixes: a cleared field of the
  Settings window, a closed notebook's kernel, Escape and translation in prompts, the spelling
  marks of a sent message, Fork and Rewind only where the end of the turn is certain.
- `0462` -- new (ungrouped, before `0398`, its first user): `settings::ZEO_TEST_BUILD`, true only
  in a test build. A lookup of a program on `PATH`, or of a fixed folder of the operator's, asks
  it first; a new one has to as well.
- Changed in older patches:
  - `0217`, `0223`, `0235`, `0270`, `0393`, `0398` -- no test finds the operator's ssh-agent
    folder, kyomei, kekkai, azukari, kekkai policies or companions (`0462`).
  - `0057`, `0181`, `0182`, `0243`, `0392`, `0395`, `0407` -- their prompts name the cancel button
    by kind, for `0460`.
  - `0401` -- a kernelspec with an option before `-m` gets the safe module path too.
  - `0415` -- ipykernel starts inside kekkai; a kernel that dies at start says why; "not checked"
    beside "not installed"; no ipykernel install from outside a jailed project's jail; the
    jailed interpreter probes of one project run one at a time.
  - `0256` -- follows `0445` in the catalogs.
  - The other patches changed only in offsets, index lines and context.
- Ebuild: `claude-agent-acp-plus` >= 0.45.0, the first with `session/rewind` (operator,
  2026-12-19). The `companions` row stays at 0.41.0 (`0222`): with an older one Zeo works, and an
  edited message opens a sub-thread.
- Gates, on the operator's host: full suite 10620 passed on the final series. The variants ran
  before the last change to `0415` (its probes' turn): without kekkai 9975, without kyomei 10449,
  without voice 10344, all passed.

### Tooling

- `scripts/test.sh` also runs `ui_prompt`'s tests, which `0460` turns on.
- `scripts/zeo-badge-audit.py --write-zed-items` writes the list of what Zed's own Settings window
  holds (`zed_window_items.txt`, part of `0444`) from the tree's baseline. Run it at a bump, when
  the badge test names a setting that is new in Zed.
- `rebrand/` -- the three sentences of Zed #68336 about Zed's hosted models keep "Zed"; one
  string upstream removed (#68344) leaves the list.
- `.lab.toml`: builder image `20261219-3138a8345d4c`, built from a local overlay snapshot;
  rebuild it from the published overlay after the release.

## [0.63.0_p20261216] — 2026-12-18

Zeo `0.63.0` on the same Zed snapshot `7de85334` (GPUI `ae352876`): series
`zeo-0.63.0_p20261216`, 398 patches -- the 0.62.0 series plus `0391`-`0417`. The ebuild makes
USE `claude-agent-acp-plus` required (operator, 2026-12-18).

### Series

- `0391`-`0397` -- new (§6.79, §6.82): `0391` claude_home relink (plus group), `0392` the rename
  prompt (plus), `0393` the jail's records (kekkai), `0394` kyomei `restore --host`, `switch
  --json`, `move-dir` (kyomei; the two commands are new in kyomei 0.10.0, and an older kyomei
  degrades to a named failure), `0395` Switch Account on a `~/.claude` project (kyomei),
  `0396`/`0397` their catalogs.
- `companions`: `app-crypt/kyomei` rises from 0.9.0 (`0375`) to 0.10.0 (`0394`), for `restore
  --host` and `move-dir` (operator, 2026-12-18); `0398` carries the new table, and the ebuild
  requires `>=app-crypt/kyomei-0.10.0` under USE `kyomei`. Lab, full suite: 10349/10349.
- `0398` (ungrouped), `0399` (kekkai), `0400` (kyomei), `0406` (ungrouped) -- new (§6.83 step
  4): the companions table compiled into `project::zeo_companions`, the upgrade panel for an old
  Plus/TUI, kekkai's and kyomei's below-floor sentences, their catalog.
- `0401`, `0402` (ungrouped), `0403`-`0405` (kekkai) -- new: security audit §6.61, area 3,
  findings 1-4.
- `0407`, `0408` -- new (kekkai): Trust This .git, Cancel first; its catalog.
- `0409` (ungrouped), `0410` (plus) -- new: the long settings breadcrumb; 0172 refreshed onto
  0409.
- `0411`, `0412` (ungrouped), `0413`-`0415` (kekkai), `0416` (kyomei-kekkai, the group's last),
  `0417` (kekkai, right after `0414`) -- new: the §6.61 gaps the operator closed on 2026-12-18.
- USE-selection fixes, each with a byte-identical end tree for the full series: `0049`'s
  `#[cfg(test)]` on `set_pinned_collapsed` moved into `0103`; `0024` takes ACP v2's `SessionId`
  (`0040` follows); `0337` takes smol and `thread_view`'s visibility from `0058`/`0067`, `0389`
  takes `conversation_view_for` from `0063`; `0040` takes `before()`'s generic deadline from
  `0052`. `0068` stays ungrouped (moving it cascades into six patches). `0218` refreshed onto
  `0415` (fuzz 0); `0376` onto `0415`.
- Gates (bentoo-lab): every USE selection green -- 244/244 USE combinations at fuzz 0; full
  suite 10348 passed; `--without=kekkai` 9733; `--without=kyomei` 10187;
  `--without=claude-agent-acp-plus` and every flag that needs it (94 patches) 7114/7114;
  `-epic -voice -browser-extension -devtools-panel` 9598/9598; `-devtools-bridge` 9338/9339
  (upstream's timing test, passed alone).

### Tooling

- `companions-breaks` and `check-companions.sh --breaks`: a companion version that breaks an
  older Zeo must block it in its ebuild (§6.83 step 3); `check-sync.sh` runs it as relation 6's
  second half. The table has no rows.

## [0.62.0_p20261216] — 2026-12-17

Zeo `0.62.0` on Zed `7de85334` and GPUI `ae352876` (from `3eac46f5` + `66c3bc71`): series
`zeo-0.62.0_p20261216`, 371 patches -- the 0.61.0 series minus `0286`, plus `0380`-`0390`. The
hub's `docs/BUMP-7de85334-REPORT.md` holds the rebase, its decisions and every gate.

### Series

- Rebase: `bump.sh` stopped in the refresh at `0314`, so the series went the cherry-pick route
  and every patch was regenerated from that chain; 34 headers gain a "Rebased onto Zed
  7de85334" paragraph, the rest are byte for byte above the `---`.
  - `0286` -- dropped: GPUI `ae352876` carries the same X11 file-drop fix (#533).
  - `0113` -- `rewind_session` becomes `rewind_to_new_session`, beside upstream's ACP v2
    `rewind_session` (#68307).
  - `0127` -- re-authored on the rewritten Windows installer (#68180).
  - `0070` -- re-adds `create_agent_thread_with_server_for_external_session` (deleted upstream in
    #68302) as Zeo's own; the stub's `supports_fork_session` reads 0070's opt-in.
  - `0314` -- regenerated by `gpui-in-tree.sh`; `0335`'s `Cargo.lock` block moved to cargo's
    sorted place, so `--locked` no longer rewrites the lock.
  - `0025`, `0256`, `0365` -- the three user-visible strings of upstream's Windows updater and
    Explorer menu say Zeo, in every catalog; the other new "Zed" literals are accepted into
    `rebrand/`.
  - `0343` -- the agent crate's tests run with an empty `CLAUDE_CONFIG_DIR` and `HOME`, so the
    host's Claude hooks no longer fail 4 compaction tests.
- `USE=screen-capture` leaves the ebuild: upstream `daca364c5` made screen capture an
  unconditional crate, so the flag was a no-op.
- `0380` -- new (USE `kekkai`, the group's last): in-tree hooks read-only in a jail (parity 28,
  item 288), and a WARN `event=hooks_unsealed reason=git_dir_writable` per extra writable
  repository.
- `0002` -- changed: `close_tab` as extension 2.1.351 (item 282); its root `Cargo.toml` hunk no
  longer depends on `0335` (item 285), so USE combinations are 244/244 at fuzz 0.
- `0112`, `0113`, `0149` -- changed: fork and rewind at ACP v1 session cursors and
  `_claude/restoreFiles` (item 274); a rewind's fork that fails to load is closed in plus.
- `0381`-`0383` -- new (the claude-agent-acp-plus group's last): the Zeo-only settings filter,
  the spell check languages page, their catalog.
- `0384`-`0386` -- new: the Message History card (supersedes `0044`'s overwrite), the suggestion
  card and the grey ghost word (supersedes `0361`'s in-composer strip), their catalog.
- `0387`, `0388` -- new: the /btw card as a conversation, three ways in, its catalog.
- `0389`, `0390` -- new: the Sub-threads panel and `agent.threads_sidebar.sub_threads`, their
  catalog.
- Gates at `a9f8781`: `test.sh` 10258 passed, `--without=kekkai` 9674, USE combinations
  244/244, `verify.sh` 371/371, clippy the known warnings, the Windows rehearsal rc 0 (4
  Windows-only dead-code warnings, deferred by the operator).

### Tooling

- `scripts/i18n-extract.py` also collects an enum label shown as written
  (`should_do_titlecase` false), so 8 existing labels are translated; `i18n_extract_test.py`
  covers it.
- `.lab.toml`: builder image `20261217-73ead101c929`, built from a local overlay snapshot;
  rebuild it from the published overlay after the release.

## [0.61.0_p20261212] — 2026-12-16

Zeo `0.61.0` on the same Zed snapshot `3eac46f5`: series `zeo-0.61.0_p20261212`, 361 patches --
the 0.60.0 series plus seven. Needs `>=app-crypt/kyomei-0.9.0` under USE `kyomei`. The hub's
`docs/ACCOUNTS-SYNC-PROPOSAL.md` holds the design.

### Series

- `0373` -- new (USE `kyomei`, after 0372): zeo_kyomei reads kyomei's whole state
  (`activeAccount`, `disabled`, `folders`, `orphanedBindings`, `watchPaths`) and runs its new
  commands (`bind`, `switch`, `disable`/`enable`, `deliver` with no REF). `ListedAccounts` polls
  the watch paths' mtimes every 2 s.
- `0374` -- new (USE `kyomei` + `kekkai`, after 0367): the jail's fixtures carry `disabled`.
- `0375` -- new (USE `kyomei`): when kyomei keeps bindings, kyomei decides a project's account
  and launch delivers through `deliver --config-dir`. `migrate.rs` carries `claude_accounts`
  into kyomei once.
- `0376` -- new (USE `kyomei` + `kekkai`): the jail's account and its 0.33-0.37 fields follow
  0375.
- `0377` -- new (USE `kyomei`): the AI Accounts page gains the active line, Make Active,
  Disable/Enable, the holding count and the orphan banner (en-US and pt-BR strings).
- `0378` -- new (USE `kyomei`): `choose.rs` -- the agent menu and the usage-limit card bind
  through kyomei.
- `0379` -- new (USE `kyomei` + `kekkai`): the jail's account picker binds through kyomei.
- Lab, every group: zeo_kyomei, settings_ui, agent_sandbox and agent_ui pass 2523/2523 (the
  known agent_ui flake passes alone), and clippy is clean. With `--without=kekkai`: 2030/2030.
  After the 0377 wrap fix: settings_ui 203/203, clippy clean.
- Xvfb proof with a fake kyomei in the hub's `docs/assets/zeo-0373-0379-accounts-sync-2026-12-16/`.
  It found the active line clipped; 0377 now wraps it.

## [0.60.0_p20261212] — 2026-12-15

Zeo `0.60.0` on the same Zed snapshot `3eac46f5`: series `zeo-0.60.0_p20261212`, 354 patches --
the 0.59.2 series plus one.

### Series

- `0372` -- new (USE `kyomei`, at the end of its group, after 0368): 0255's swap warning.
  - One notice per account and window for the folders that ran out together; 34 at once on
    2026-12-15, one per folder.
  - The project named by its started root, else claude_home's marker beside the folder, else
    the parent directory -- not `<data>/projects/<name>-<hash>/claude`.
  - The announced episodes kept in `<data>/kyomei-swap-announced.json` (folder → kyomei's
    `exhaustedAt`), so a restart inside an episode is quiet.
  - The account whose window starts over first, from kyomei's cached usage, said as today /
    tomorrow / a date (three messages per catalog, plus the many-projects one).
  - zeo_kyomei gains the chrono edge (Cargo.toml and Cargo.lock).
  - Lab: zeo_kyomei + zeo_i18n with every group and with `--without=kekkai`; Xvfb proof in the
    hub's `docs/assets/zeo-0372-swap-notice-2026-12-15/`.

### Changed

- `release-windows.sh`: the guest build no longer dies with the host's session. A process
  started through ssh is in the session's job object, which Win32-OpenSSH kills on disconnect
  (measured 2026-12-15: a `Start-Process` child died with its session, a
  `Win32_Process.Create` one did not). The new `release/windows/build-detached.ps1` runs
  `build.ps1` started through WMI and writes `C:\zeo\run\{log,pid,rc}`; the host polls them,
  tolerates ten minutes of dropped polls, and on HUP/INT/TERM leaves the guest running.
  `release-windows.sh <PF> --attach` picks the same build up from any later session and does the
  host's checks, PROVENANCE and SHA256SUMS. Proved on the lab: the host script stopped
  mid-compile, the guest build kept going (rustc running, log growing) and `--attach` resumed
  it; `--attach` running through to the artefacts was not, the operator stopped that run.

## [0.59.2_p20261212] — 2026-12-15

Zeo `0.59.2` on the same Zed snapshot `3eac46f5`: series `zeo-0.59.2_p20261212`, 353 patches --
the 0.59.1 series plus two.

### Series

- `0370` -- new (ungrouped, after 0369): findings 5-8 of the review of 0342-0344.
  - The tool input a hook sees: `edits` sent as a JSON string, `.`/`..` resolved on the text,
    `~/` under home, and the terminal's `cd` as the payload's `cwd`.
  - `SubagentStop` instead of `Stop` at the end of a subagent's turn.
  - The project marker is read on the background, not on the UI thread per call.
  - The hook runs in its own process group: a timeout or a Stop kills what it started. The
    verdict follows the shell's exit, with a 1 s drain, so a background process holding a pipe
    cannot turn a deny into a pass.
  - The output is capped at 1 MiB per stream, and identical commands run once.
  - The mapping moved to `zeo_native_hooks_view.rs` (500-line rule).
  - Finding 9 (hooks outside a jail) is kept by decision; see the header.
- `0371` -- new (ungrouped, after 0370): the en-US catalog follows `0369`. The published
  0.59.1 series fails `i18n-extract.py --check` with 3 new strings (the hook ask prompt and its
  cancel message).

## [0.59.1_p20261212] — 2026-12-14

Zeo `0.59.1` on the same Zed snapshot `3eac46f5`: series `zeo-0.59.1_p20261212`, 351 patches --
the 0.59.0 series plus one.

### Series

- `0369` -- new (ungrouped, after 0344): the review of 0342-0344 (findings 1-4) -- a hook's `ask`
  prompts in `run_tool_with_native_hooks` for every tool, not only those that call `authorize`;
  a hook's `allow` answers a default `Confirm` but not an explicit `always_confirm` pattern;
  Stop races the PreToolUse hooks and the ask prompt; no hooks on a remote project.
  `NativeHookPermission::Ask` became `Approved`. Findings 5-9 are not in it.
- `0147` -- changed (`claude-agent-acp-plus`): carries the `agent_servers -> paths` edge of
  `Cargo.lock`, beside the dependency it adds. Only `0057` (`kekkai`) carried it, so a tree
  without the jail resolved a lock the series left short -- harmless so far (every `--locked`
  build ships kekkai, the others let cargo fill the edge in offline), found by
  `test.sh --without=kekkai`. `0057` loses the line, `0151` follows in context. The tree the
  whole series builds is byte for byte the same.

### Tooling

- `test.sh <PF> --without=<group>[,<group>...]` tests the series minus those groups and the
  combined groups that need them (`kyomei-kekkai` goes with `kekkai`), selected by the new
  `scripts/series-without.sh`. A full run applies every group at once, so it cannot see a group
  that needs another: `USE="kyomei -kekkai"` did not compile from 0.50.0 to 0.59.0 (fixed by
  `0368`) while the suite stayed green. Crates the selection lacks are skipped, the i18n id check
  is left to the full run, and the target defaults to `target-without-<groups>`. Selftest case
  `series_without` covers the selection.

Proof: verify.sh 351/351; bentoo-lab full suite 10084/10084 (28 skipped), `--without=kekkai`
9520/9520 (27 skipped), clippy clean on `agent`. Red probe: 0369 with fixes 2, 3 and the
deny-before-ask undone fails exactly its four tests (15/19 of the hooks tests pass).

## [0.59.0_p20261212] — 2026-12-14

Zeo `0.59.0` on the same Zed snapshot `3eac46f5`: series `zeo-0.59.0_p20261212`, 350 patches --
the 0.58.1 series plus six.

- `0342` -- new (ungrouped): `agent.zeo_extras` (default on), the switch for Zeo's extras on the
  native agent, and its label "Zed Agent (Plus)" while it is on. Only the label changes; the
  stored id stays "Zed Agent". `0322` changed in its menu hunk only: it now starts from 0342's
  label call, which sits before it in the series.
- `0343` -- new (ungrouped, on 0342): Claude Code's hooks for the native agent, read from Claude
  Code's own files -- PreToolUse with allow/deny/ask in the authorization loop, PostToolUse,
  Stop; project hooks only in a trusted worktree (zeo#1 step 3).
- `0344` -- new (ungrouped): the i18n catalog follows 0342/0343.
- `0366` -- new (`kyomei`, after 0294): kyomei 0.8.0's `teamAccounts` -- a team member's accounts
  -- listed on the AI Accounts page and in the agent menu, picked, delivered and held by their
  slot (`t4`). `Handed::holds` and `InPlace::Delivered` became reference strings: a team
  account's number is the coordinator's and collides with own accounts' numbers.
- `0367` -- new (`kyomei-kekkai`, after 0293): 0366's half for the jail's account picker and the
  two jail fixtures that build a `KyomeiAccount` (0292/0293's precedent).
- `0368` -- new (`kyomei`, after 0366): the kyomei group builds without the kekkai group, broken
  since 0.50.0 -- 0292's placeholder became a `&'static str` (0178, in kekkai, is what widens
  `with_placeholder`), and the page's tests make scratch dirs with std instead of `tempfile`
  (a dev-dependency only 0057 adds). Neither 0178 nor 0057 changed: both groups apply together
  on a full build, so the fix cannot repeat their hunks.

Proof: verify.sh 350/350, no offset; bentoo-lab full suite 10078/10078 (28 skipped) with all six, clippy
clean on the touched crates; the `-kekkai` selection (every group but kekkai, kyomei-kekkai,
azukari-kekkai) compiled on the lab and its 205 kyomei/settings tests passed -- it did not
compile before 0368; red probes for 0343 (six) and 0366 (three hostile tests); Xvfb proofs in the hub,
`docs/assets/agent-hooks-step3-native-2026-12-14/` and `docs/assets/zeo-0366-kyomei-team-2026-12-14/`.

Learned: a debug binary built on the lab runs here from an rsync of `/zp/test/src` only if the
copy has a `.git` (an empty directory will do) -- `util::dev_repo_root` walks up from the binary
to one to find the assets.

## [0.58.1_p20261212] — 2026-12-14

Zeo `0.58.1` on the same Zed snapshot `3eac46f5`: series `zeo-0.58.1_p20261212`, 344 patches --
the 0.58.0 series plus one.

- `0337`, `0339` -- changed (`claude-agent-acp-plus`): the Hooks view and the thread's warning
  called `agent_sandbox::launch` and `agent_jail_restart`, which only USE `kekkai` brings; the
  0.58.0 Windows release build failed on them (E0432/E0433), and so would any `-kekkai` build.
  They now take the project root and the Claude folder by `claude_home`'s rule for an agent
  outside a jail. `ebuild prepare` with `claude-agent-acp-plus` alone had passed: it applies, it
  does not compile.
- `0341` -- new (`kekkai`, last of the group): the launch record's Claude folder in front of that
  rule, for a jailed agent.
- Checked on bentoo-lab both ways: the Windows selection (257 patches, no kekkai) and the whole
  series, `zeo_hooks` + `hooks_modal` tests 21/21 and clippy on `agent_ui` clean in each.
- Recorded in Zeo `0.58.1`.

## [0.58.0_p20261212] — 2026-12-14

Zeo `0.58.0` on the same Zed snapshot `3eac46f5`: series `zeo-0.58.0_p20261212`, 343 patches --
the 0.57.0 series plus 31. `0341`-`0349` are held for the agent hooks' later steps and unused.

- `0326`-`0330` -- new, UNGROUPED: five Zed PRs for notebooks -- outputs kept on save (#63064),
  images that fit (#64349), SVG outputs (#62889), a cell-list scrollbar (#65469), the project's
  environment for a local kernel (#62422).
- `0331` -- new, UNGROUPED: the notebook editor on for everyone, `feature_flags.notebooks` to
  turn it off.
- `0332` -- new (`claude-agent-acp-plus`): 0328's strings in sixteen languages.
- `0333`, `0334` -- new (`claude-agent-acp-plus`): a tool card a Claude Code hook refused names
  the hook, and its strings.
- `0335` -- new (`claude-agent-acp-plus`): crate `zeo_hooks` -- edits through `claude edit-hook
  --json`, Zeo's own history of every write (a git repository under Zeo's data dir), the review
  mark. A remove carries a top-level `event`: the operator's probe found CLI 2.1.346 refuses one
  without it.
- `0336` -- new (`claude-agent-acp-plus`): the session's hooks from Plus's
  `_claude/hooks/listing`.
- `0337`, `0338` -- new (`claude-agent-acp-plus`): the Hooks view (list, add, edit, remove) and
  its 22 strings; `0256`'s en-US hunk context gained the line `0338` adds before it.
- `0339`, `0340` -- new (`claude-agent-acp-plus`): History and Restore, the thread's warning for
  unreviewed hooks, and their 8 strings.
- `0350`-`0365` -- new (`claude-agent-acp-plus`): the composer's spell check (`0350`-`0353`, crate
  `spell_check` on `spellbook 0.4.2`, a new `CRATES` entry), automatic accents (`0354`-`0357`),
  autocorrection (`0358`, `0359`), the suggestion strip and next-word prediction (`0360`-`0362`),
  and history ranking (`0363`-`0365`).
- Recorded in Zeo `0.58.0`.

## [0.57.0_p20261212] — 2026-12-12

Zeo `0.57.0` on the same Zed snapshot `3eac46f5`: series `zeo-0.57.0_p20261212`, 312 patches --
the 0.56.0 series plus five, drafted for 0.56.0 as `0319`-`0323` and renumbered when 0.56.0 shipped
with its own.

- `0321` -- new (`claude-agent-acp-plus`): "Copy From Here" / "Copy Through Here" in each entry's
  menu and "Copy Thread as Markdown" in the options menu (zed#58330).
- `0322` -- new (`claude-agent-acp-plus`): Shift-click in the + menu writes `default_agent`; the
  pin needs the menu's `end_slot_action` to render (zed#68087).
- `0323` -- new (ungrouped): `.gz`/`.zst`/`.bz2` open read-only as text, archives refused; a
  benchmark in the header shows plain-file loads unchanged (zed#56393).
- `0324` -- new (`kekkai`): `agent_sandbox` `start_in_bypass`, honoured only inside the jail
  (zed#57402).
- `0325` -- new (`claude-agent-acp-plus`): eight `zed-core` strings in sixteen languages, drafted
  without native review; without USE `claude-agent-acp-plus`, 0323's three refusals stay English.
- `0256` -- one hunk's context refreshed for 0325's catalog lines.

## [0.56.0_p20261212] — 2026-12-12

Zeo `0.56.0` on the same Zed snapshot `3eac46f5`: series `zeo-0.56.0_p20261212`, 307 patches --
the 0.55.0 series plus two, both at the end of the `claude-agent-acp-plus` group.

- `0319` -- new: upstream's "Fork Thread" entry (f556ceff8) is hidden where Zeo's fork from a turn
  (`0112`) is offered; one rule, `sub_thread::ForkOffer`, decides both.
- `0320` -- new: a forked sub-thread (`0112`, `0070`) carries the parent's messages as text to its
  "Inherited N messages" band, which opens them read-only; two new `zed-core` strings, drafted in
  fifteen languages without native review.
- `0052`, `0057`, `0223`, `0235`, `0253`, `0256`, `0290` -- regenerated for context only (`@@`/`index`
  lines), headers untouched.

## [0.55.0_p20261211] — 2026-12-11

Zeo `0.55.0` on Zed snapshot `3eac46f5` (was `1ca4abb3`, seventeen commits) with GPUI
`66c3bc71` (was `72729192`): series `zeo-0.55.0_p20261211`, 305 patches -- the 0.54.0 series
carried by cherry-pick, `0283` dropped, `0315`-`0318` (the macOS work below) registered in the
ebuild for the first time. The full account, conflict by conflict, is the hub's
`docs/BUMP-3eac46f-REPORT.md`.

- `0314` -- regenerated by `gpui-in-tree.sh`: GPUI renamed four packages (`gpui-macros`,
  `gpui_http_client`, `gpui_refineable`, `gpui_sum_tree`) and Zed's `Cargo.toml` names them with
  `package = ...`.
- `0283` -- dropped: zed PR #67928 is in GPUI `66c3bc71`, byte for byte.
- `0275`, `0284`, `0286`, `0318` -- follow GPUI's rename of `gpui_linux`/`gpui_macos` to
  `gpui_platform_linux`/`gpui_platform_macos`; `0274` imports `Instant` from `gpui_scheduler`.
- `0070`, `0112` -- upstream added `AgentConnection::supports_fork_session`/`fork_session`
  (f556ceff8); Zeo's duplicate `supports_fork_session` is gone (same capability), Zeo's
  thread-returning fork is `fork_session_thread`. `0073` keeps upstream's new "Fork Thread"
  entry inside the Current Thread block. `0146`/`0152` pass the launch id and proxies flag in
  upstream's new ACP v2 `fork_session`.
- `0149`, `0151`, `0214`, `0217` -- ACP SDK 5.8.0 removed `MCP_SERVER_UNAVAILABLE` and
  `MCP_BACKEND_FAILURE`; Zeo answers with `ErrorCode::RESOURCE_NOT_FOUND` and `INTERNAL_ERROR`,
  as the SDK does.
- `0057`, `0067` -- their crates' `Cargo.lock` entries name `gpui_http_client`.
- `0011`, `0087`, `0089`, `0099`, `0114`, `0067` -- context-only conflicts, recorded in their
  headers where something was chosen.
- `0256`, `0289` -- the sixteen `zed-core.ftl` follow the snapshot: 1 id gone, 5 new (four of
  them prose, drafted in fifteen languages).
- `0035`, `0036`, `0048`, `0049`, `0052`, `0057`, `0066`, `0067` -- GPUI's `#[gpui::test]` now
  installs `env_logger` before the test body (gpui #340), so each Zeo test log capture is
  installed from a `ctor` (a new dev-dependency of seven crates, with its `Cargo.lock` edge); in
  `agent_ui`, where upstream installs its own logger from a ctor, Zeo's captures register as sinks
  it forwards to. Tests only.
- `0010` -- upstream's system prompt now says "Continue"; one upstream test that this patch's
  non-persisting model pick reaches now reads the last occurrence. Tests only.
- `0316` -- `rustfmt`: a `mod` line moved to its sorted place.
- Tooling: `gpui-in-tree.sh` reads `package = ...`; `test.sh --gpui` tests
  `gpui_platform_linux`; `darwin-check.sh` points at `gpui_platform_apple`.

### Earlier, for the 0.54.0 binaries and macOS P0-P4

After the tag: for the 0.54.0 binaries, and the first step towards macOS (hub
`docs/ZEO-PLATFORMS-PROPOSAL.md`, P0). One patch changed; Linux behaves as before.

### Added

- `scripts/darwin-check.sh <PF>`: type-checks the crates the series touches for
  `aarch64-apple-darwin`, from Linux, on the tree `test.sh` leaves behind (`.lab.toml` redirects
  it to bentoo-lab). It uses rustup's prebuilt Darwin std, a C compiler and `ar` that write empty
  files, and a copy of the tree with `gpui_apple`'s `runtime_shaders` on and its stitched shader
  file stubbed. It links nothing, so a pass means "compiles for macOS", never "works". The
  `zed` binary, `voice_input` and the three SDK-only build scripts (`coreaudio-sys`,
  `webrtc-sys`, `whisper-rs-sys`) stay out of reach. First green run: 63 of 63 crates
  (bentoo-lab job `20261211-001712-a7b554`). No selftest case covers it.

### Changed

- macOS portability, P1 of the hub's platforms proposal: four patches amended, Linux and
  Windows unchanged, each header says why.
  - `0052` (`devtools-bridge`): the listener builds on macOS -- `getpeereid` for the peer check,
    `fcntl` for non-blocking and close-on-exec, a 104-byte `sun_path`, and `$TMPDIR` as the
    runtime dir (`RUNTIME_DIR_VAR`), every ownership and mode check kept.
  - `0058` (`browser-extension`): `zeo-browser-host` and the bridge's init build on macOS; the
    parent executable comes from `proc_pidpath`, and Chromium is recognised case-blind
    (`Chromium.app/Contents/MacOS/Chromium`). The manifest's macOS location is left to M2.
  - `0063` (`devtools-panel`): Chromium is also looked for in `Chromium.app` under
    `/Applications` and `~/Applications`; Edge is not, on macOS (measured on Windows only).
  - `0038` (`claude-agent-acp-plus`): the tray socket is under `$TMPDIR` on macOS.
  - `darwin-check.sh` no longer skips `devtools_bridge` or `zeo_browser_host`.
  The audit's `0066` row was wrong: its Linux gates are all on tests, so it needs nothing.
  Evidence (bentoo-lab): `verify.sh` 302/302; 549 tests of the touched crates passed (job
  `20261211-005756-dfee6b`); `darwin-check.sh` 65 of 65 crates; Red seen with the Chromium match
  made case-sensitive again; clippy on `devtools_bridge`, `zeo_browser_host`, `agent_ui` and
  `agent_sandbox` clean but for one warning in an untouched test file. Folded into the four
  patches with `rebase --autosquash` on the prepared tree; the tree is identical to the tested
  one. Nothing ran on a Mac; the overlay's copies are not synced.
- macOS packaging, P1 M2: **new patch `0315`** (unconditional, right after `0127`) packages
  the zeo channel as `Zeo.app` and `Zeo-<arch>.dmg` -- `bundle-zeo` metadata (`dev.zeo.Zeo`,
  `zeo://`, the Zeo PNGs, from which cargo-bundle makes the `.icns`), the `zeo` binary, Zeo's
  X.Y.Z version from `RELEASE_VERSION`, Info.plist strings saying Zeo, and none of Zed's
  provisioning profile, DMG terms, Sentry upload or macOS remote server. It also fixes two
  runtime defects a type-check cannot see: the CLI launched `Contents/MacOS/zed` and Install CLI
  linked `/usr/local/bin/zed`. `0058` gains `devtools_bridge::native_host_manifest`: on macOS
  Zeo writes the Chrome and Chromium native-messaging manifests at start, pointing at the
  `zeo-browser-host` that `bundle-mac` puts in `Contents/MacOS` (Linux keeps the package's
  system-wide copy). Fourteen other patches were regenerated with only their `index` lines and
  hunk offsets moved (`0221`, `0235` had kept stale offsets since the `0217` amendment).
  Evidence: `verify.sh` 303/303; `bundle-mac`'s version and Info.plist steps run on copies of
  the real files; on bentoo-lab 175 of 175 tests of `devtools_bridge`, `zeo_browser_host`, `cli` and `install_cli` passed (job `20261211-012951-2bed86`), clippy on the four adds no warning, `darwin-check.sh` 65 of 65 crates; Red seen with the browser-present check removed (only-present-browsers test failed). `bundle-mac` itself runs only on macOS: first proof at P4/P5.
- macOS P2, the jail's defaults: **new patches `0316` and `0317`** (USE `kekkai`, right after
  `0303`). kekkai's macOS build offers no limits and no host view, and both are on by default,
  so Zeo would have refused every jailed start on a Mac. Now, off Linux, a *default* the jail
  cannot apply is skipped -- `event=default_skipped`, `LaunchRecord.skipped_defaults`, no limit
  watchdog -- while a project that set it on itself is still refused; Linux is unchanged
  (`0316`, `agent_sandbox::platform_defaults`). `0317` names each skipped default in the lock's
  popover, in the warning colour, with two messages in all sixteen languages. `0218` was
  regenerated (hunk offsets only). Evidence: `verify.sh` 305/305; on bentoo-lab 798 of 798
  tests of `agent_sandbox`, `agent_servers`, `zeo_i18n` and `agent_ui`'s jail tests passed (job
  `20261211-020500-ceee87`), clippy on the three crates adds no warning, `darwin-check.sh`
  green; Red seen with the popover loop emptied (job `20261211-021304-b51134`). Only a non-Linux
  build takes the skip; its decision is unit-tested with the platform as a parameter.
- macOS P4, the build host: `scripts/release-macos.sh <PF> --kekkai <tree>` stages the input
  tarball of a macOS build -- the Zed tree with the macOS patch selection, the brand PNGs,
  kekkai's tree at its `series` branch, `release/macos/build.sh` and `build-inputs.lock`
  (WebRTC `webrtc-0001d84-4` pinned by sha256), `BUILD-ENV` as data -- and never publishes.
  `build.sh` runs on zeo's new `macos-build` workflow: it picks an Xcode 26 SDK, checks the
  inputs, installs cargo-bundle by commit (bundle-mac would install the branch unpinned) and
  cargo-about `--locked`, builds and tests kekkai, tests `agent_sandbox` and `devtools_bridge`,
  and runs `bundle-mac` (ad hoc signed, D4). The series' `kekkai` group is now
  `@platform: linux,macos`. `darwin-check.sh --platform macos` reverses the patches macOS does
  not ship in its copy, so the check covers that selection. Evidence: shellcheck and shfmt
  clean; the 0.54.0 tarball staged (34 MB, 277 patches, sha256 `1b00b24f…`); on bentoo-lab
  `darwin-check.sh --platform macos` 64 crates, no Rust error, 29 patches reversed (job
  `20261211-025415-c4126e`). Not run: `build.sh` and the workflow, which need a Mac runner.
- macOS P3, the tray's first phase: **new patch `0318`** (USE `claude-agent-acp-plus`, after
  `0295`). GPUI gains `set_dock_badge` (macOS: `NSApp.dockTile.badgeLabel`; the test platform
  records it), and on macOS the ending `0038` tells zeo-systray about also counts on the Dock
  badge and posts a Notification Center notification through upstream's
  `agent_ui::system_notifications` -- project and outcome, the thread title or task type as
  body. Activating it brings Zeo to the front; a Zeo window becoming active clears the badge.
  One message, `agent-tasks-dock-ended`, in all sixteen languages. Linux is unchanged. Eight
  later patches regenerated (index lines and offsets only). Evidence: `verify.sh` 306/306; on
  bentoo-lab 259 of 259 tests of `zeo_i18n` and `agent_ui`'s tasks card and tray passed (job
  `20261211-023600-7660f9`), clippy on `gpui` and `agent_ui` adds no warning,
  `darwin-check.sh` green with `gpui_macos` checked (job `20261211-022649-39844a`); Red seen
  with the count not incremented (job `20261211-024106-242d4e`). The AppKit call and the
  activation hook run only on a Mac: P5.
- `0217` (unconditional): the kill switch's pidfd is now behind `target_os = "linux"`. Its two
  syscalls sat behind `#[cfg(unix)]`, which Windows never compiled and macOS cannot;
  `darwin-check.sh` found them. On macOS the kill switch sends SIGTERM only, since a SIGKILL by
  bare pid is what review Z10 rules out. Header amended. Evidence: `verify.sh` 302/302; the three
  `control.rs` tests on bentoo-lab 3/3, Red seen with `open_pidfd` forced to fail; clippy on
  `agent_sandbox` clean. The overlay's copy is not synced yet.

- The release builds unpack GPUI before the series, as the ebuild does. `lib.sh` resolves
  `ZP_GPUI_COMMIT` and `ZP_GPUI_DISTFILE` from the ebuild's `GPUI_COMMIT` (both empty for an
  ebuild without one); `release-portable.sh` mounts the archive and `build-in-container.sh`
  unpacks it into `gpui/`; `lab.sh` sends it to the host; `release-windows.sh` unpacks it on the
  host side. Both PROVENANCE files name its commit and sha256. No selftest case covers this path;
  the 0.54.0 Linux and Windows builds are its proof.
- The portable build's AVX-512 gate exempts one module, `aes::backends::x86_vaes512`, matched by
  its path in the mangled name. aes 0.9.4 (new with Zed `1ca4abb3`) calls it only behind a
  run-time `cpufeatures` check, and its functions are `#[target_feature]`, so they are never
  inlined into unguarded code. The log counts the functions exempted (one in 0.54.0). Read the
  guard again when aes moves in `Cargo.lock`.
- `.lab.toml` pins the builder image `20261210-bcb9515bcad1`, whose tree carries
  `app-editors/zeo-0.54.0_p20261209`. Its first full suite on the lab: 9516 of 9517 passed;
  `remote_server`'s `test_remote_context_server_receives_env_over_stdin` failed once and passed
  twice alone.

## [0.54.0_p20261209] — 2026-12-10

Zeo `0.54.0` on Zed snapshot `1ca4abb3` (was `344bcda0`): series `zeo-0.54.0_p20261209`, 302
patches (301 carried by cherry-pick + `0314`). Upstream moved GPUI out of the Zed repository at
`2b464f8ca`; the series patches six of its crates, so GPUI is now unpacked inside the tree.

- `0314` -- new, first and ungrouped: the workspace reads GPUI from `gpui/` (path dependencies,
  `exclude = ["gpui"]`, no `source` in `Cargo.lock`). Its diff is generated.
- `0205`, `0274`, `0275`, `0283`, `0284`, `0286` -- now name `gpui/crates/...`.
- `0044`, `0070`, `0135`, `0146`, `0152`, `0162`, `0214` -- something was decided again in the
  rebase; each header gained a "Rebased onto Zed 1ca4abb3" paragraph saying what.
- `0067` -- voice input's start moved below `AgentRegistryStore::init_global`: upstream removed
  the line that kept it apart from `0057`'s, and 48 of the 244 valid USE combinations (those
  with `voice` and without `kekkai`) stopped applying.
- `0025` -- one new literal says Zeo (`extension_cli`).
- `0256`, `0289` -- the sixteen `zed-core.ftl` follow the snapshot: 367 ids gone, 10 new (five
  of them prose, drafted in fifteen languages).
- Twelve test files lost a call to `prompt_store::init`, which upstream removed.

### Added

- `scripts/gpui-in-tree.sh`: rewrites a prepared tree's `Cargo.toml` and `Cargo.lock` to read
  GPUI from `<tree>/gpui`. It is how `0314`'s diff is made; rerun it at every GPUI bump instead
  of resolving that patch's conflict by hand.
- `test.sh --gpui`: GPUI's own tests (`gpui`, `gpui_linux`) run from `<tree>/gpui` under GPUI's
  lock. The one phase with network -- GPUI's dev-dependencies are not among the crates the
  ebuild vendors, and cargo refuses to test a non-member from Zed's workspace.

### Changed

- `scripts/prepare-tree.sh` extracts the GPUI revision Zed's `Cargo.toml` pins (the distfile
  the ebuild's `GPUI_COMMIT` fetched) into `<tree>/gpui`, as part of the baseline.
- `scripts/test.sh` no longer lists `gpui` among the crates of the offline phase.
- Regenerating the ebuild's `CRATES`: run `pycargoebuild` on the patched tree
  (`<tree>/crates/zed`), never on the pristine archive -- on the pristine lock GPUI's nineteen
  crates appear as git crates, and the series' own crates are missing.

## [0.53.0_p20261206] — 2026-12-09

Zeo `0.53.0` on the same Zed snapshot `344bcda0`: series `zeo-0.53.0_p20261206`, 301 patches
(299 carried + `0312`, `0313`). Both were written in the dev tree on top of the whole series and
placed at their groups' positions (`0312` ungrouped after `0310`; `0313` in the kekkai group after
`0296`); `0271`'s body was regenerated for the context `0313` changes in the sixteen
`secrets.ftl`, its header unchanged. The series applied at fuzz 0 equals the dev tree.

- `0312` -- Appearance > Project Colours: the colour of `0300`/`0301` in the settings window.
- `0313` -- the secret form is a name, a value and added key/value pairs.

### Added

- `companions` and `scripts/check-companions.sh` (hub proposal §6.83): a table of the lowest
  version of each of the workspace's own packages a patch of the series works with, and a check
  that an ebuild's `RDEPEND` asks for at least that. `check-sync.sh` runs it as a sixth relation
  over `app-editors/zeo` and, once it exists for the version, `app-editors/zeo-bin`. Against the
  published 0.52.0 ebuilds it reports four packages short in `zeo` and three in `zeo-bin`
  (`claude-agent-acp-plus` at `>=0.26.0`; the TUI, kekkai and zeo-browser at any version); the
  ebuilds are corrected with the next Zeo release. A floor rises only when a patch needs it.

### Changed

- `scripts/check-protocol.sh`: against claude 2.1.340 the static clauses reported four DRIFT
  lines while the CLI still connected to `0002` (proven live: `MCP server "ide": Successfully
  connected (transport: ws-ide)`). The literals are still in the binary but only inside string
  tables -- the code that uses them is no longer readable as text. A CLI whose auth header never
  appears quoted is now reported `unreadable`, not drifted. New opt-in `--cli-probe` runs the real
  `claude --debug` against the running Zeo in a throwaway config directory (a copy of the lock, a
  `.claude.json` past onboarding and trust; no login, no prompt) and reads the connection from its
  debug log. Opt-in because it opens an IDE connection in the operator's editor. The handshake
  probe also drops the frame's NUL bytes bash warned about. Selftest 125/125.

## [0.52.0_p20261206] — 2026-12-09

Zeo `0.52.0` on the same Zed snapshot `344bcda0`: series `zeo-0.52.0_p20261206`, 299 patches
(292 carried + `0305`-`0311`). Each patch was written in the dev tree on top of the whole series,
then placed at its group's position with `lab-overlay-052/place.sh` (series up to the anchor, the
commit applied there, the rest re-applied at fuzz 0, the result checked equal to the dev tree's
HEAD): appended at the end, five of them sat in the `azukari-kekkai` group by accident, and two
needed `azukari` code. Module declarations moved out of the lists other patches edit
(`context_server_store.rs`'s top, `settings_ui/src/pages.rs`'s top and end) after `place.sh` showed
`0270`, `0057` and `0299` failing behind them. USE combinations: 244 valid, 0 failures. Gates per
patch on bentoo-lab with a Red probe, Xvfb proofs for `0305`, `0306` and `0308`/`0309`
(hub `docs/assets/zeo-launchpad-mcp-2026-12-09/`, `zeo-mcp-dead-server-2026-12-09/`,
`zeo-translation-files-2026-12-09/`), then the full series suite: 10164 passed, 29 skipped (job
`20261209-124405-6fcb05`), clippy clean on the five crates the batch touches.

### Added

- `0305` (unconditional, after `0301`): an empty launchpad is dropped when `Workspace::new_local`
  opens paths into its window (the CLI's route); upstream's `MultiWorkspace::open_project` already
  did, `activate` pinned it unreachable with its project's MCP servers. `activate` itself is
  untouched: upstream tests use worktree-less projects as ordinary workspaces.
- `0306` (unconditional, after `0305`): a stdio MCP client ends when its server's output closes
  (`Transport::output_ends_at_exit`, stdio only), and the store restarts a running local server
  whose process exited, once a minute at most, then leaves it in Error.
- `0308` (unconditional, after `0306`): `zeo_i18n` reads translations from
  `$XDG_DATA_HOME/zeo/translations/<tag>/` and `$XDG_DATA_DIRS/zeo/translations/`, overriding a
  shipped language phrase by phrase, polled every 2 s, last good catalog kept on a parse error.
  The proposal's `zeo/languages/` is Zed's language-server directory: moved by the operator.
  New dependencies `anyhow` and `paths` (Cargo.lock edges in the patch).
- `0309` (unconditional, after `0308`): Language › Translation Files (import, export template,
  remove) and the picker's "(user file)" mark; 19 strings in sixteen languages (fourteen drafts).
  The sub-page's title and description are Zed-core text: they enter `zed-core.ftl` at the next
  bump's `i18n-extract.py`.
- `0310` (unconditional, after `0309`): `ZeoServerError` in `project` (one source of Zeo's MCP
  reasons, `english()` byte-identical, `recognize()` back) and the MCP Servers page wording them;
  `mcp-errors.ftl` in sixteen languages. `agent_ui`'s configure modal stays English.
- `0307` (USE `azukari`, after `0270`): an entry whose command is already azukari is started as
  written, not wrapped twice.
- `0311` (USE `azukari`, after `0307`): `0270`'s two reasons built from `0310`'s `ZeoServerError`.

## [0.51.0_p20261206] — 2026-12-08

Zeo `0.51.0` on the same Zed snapshot `344bcda0`: series `zeo-0.51.0_p20261206`, 292 patches
(288 carried + `0301`-`0304`). Gates: each patch's crates on bentoo-lab with a Red probe, then the
full series suite once, 10133 passed (job `20261208-130226-2a9623`), and clippy clean on the five
crates the batch touches (`title_bar` needs `--features title_bar/test-support` alone: its lib
fails E0004 on `RemoteConnectionOptions::Mock` when a dev-dependency unifies `remote/test-support`
in -- upstream code). The "five Zed PRs" once noted for this release were already `0283`-`0287`
in 0.48.0.

### Added

- `0301` (unconditional, after `0300`): the project's colour from the command palette
  (`workspace: set project color`, a picker of the eight colours and None, the current one
  checked) and from a right click on the title bar's project name, whose tooltip now says so;
  0.50.0 offered it only in the sidebar's project menu (§6.73). Two strings in sixteen languages
  (native review owed). Xvfb proof: hub `docs/assets/zeo-project-colour-pickers-2026-12-08/`.
- `0302` (USE `azukari` and `kekkai`, after `0299`): 0299's move of a plain-text MCP key to the
  vault also runs once when Zeo starts. `settings.json` is read before 0299's observer exists, so
  0.50.0 reached a key already in the file only because another init updated the settings store
  (measured: within a second, so nothing was left behind); this makes it certain.
- `0303` (USE `kekkai`, after `0298`): `secret://` references in an extension's MCP server
  settings (`context_servers.<id>.settings`) are resolved from the vault by Zeo before the
  extension reads them -- only for a server the extension's own manifest declares, so one
  extension cannot read another's secrets (§6.74). A reference the vault cannot answer stays as
  written.
- `0304` (USE `azukari` and `kekkai`, after `0302`): a key left in plain text in a top-level field
  of an extension server's settings moves to the vault like an env key (0299), without needing
  azukari.

## [0.50.0_p20261206] — 2026-12-07

Zeo `0.50.0` on the same Zed snapshot `344bcda0`: series `zeo-0.50.0_p20261206`, 288 patches
(279 carried + `0292`-`0300`). The ebuild's USE `kyomei` now requires `>=app-crypt/kyomei-0.7.0`
(`kyomei add --setup-token`), and `REQUIRED_USE` gains `browser-extension? ( kekkai )`: `0058`'s
`agent_ui.rs` hunk is generated on top of the kekkai group and did not apply without it (32 USE
combinations, broken since well before this release; found by the USE-combination check).

### Added

- `0292` (USE `kyomei`, after `0290`): one-year setup tokens as an opt-in on the AI Accounts page
  (`claude_accounts.setup_tokens`, default off), a name asked before `kyomei add --setup-token
  --alias` runs in a workspace terminal, the long-lived row, ten strings in sixteen catalogs
  (native review of fifteen owed). `0063` and `0067` now apply 5 lines lower in `default.json`,
  at fuzz 0.
- `0293` (USE `kyomei` and `kekkai`, after `0291`): the jail group's test fixtures gain
  `KyomeiAccount.long_lived`.
- `0294` (USE `kyomei`, after `0292`): the context ring's five-hour arc takes kyomei's cached
  reading (`kyomei quota --json`, never `--refresh`) when it is newer than the adapter's push.
- `0295` (USE `claude-agent-acp-plus`, after `0288`): the Zeo badge covers `ui_language` and every
  setting under `smooth_scroll` (`ZEO_SETTING_ROOTS`); `scripts/zeo-badge-audit.py` is the guard
  against Zed at the packaged commit.
- `0296` (USE `kekkai`, after `0235`): the Secrets page names each secret's uses and lists the
  keyring's items made outside Zeo, read-only (`secret_vault::list_external`).
- `0297` (USE `kekkai`, after `0296`): `agent_sandbox.mask_env_files` (default on) masks the
  project's `.env` files with literal `--mask` paths from a bounded walk.
- `0298` (USE `kekkai`, after `0251`): Zeo imports the host's and the enabled plugins' MCP servers
  once, then `strictMcpConfig` for every session, and retires each project folder's copy to its
  backups.
- `0299` (USE `azukari` and `kekkai`, after `0271`): a plain-text key in an MCP server's `env`
  moves to the vault on any settings change, when azukari is on `PATH`.
- `0300` (unconditional, after `0289`): a colour per project (`project_colors`), on the title bar,
  the status bar and the sidebar; `workspace` now depends on `zeo_i18n`.

Gates (lab, each patch): its targeted tests and clippy on the crates it touches -- 0292/0293
621/621, 0294 545/545, 0295+0296 208/208, 0297 634/634, 0298 472/472, 0299 179/179, 0300 858/858
with `i18n-check` clean; red probes for 0292 and 0295. 244 USE combinations allowed by the new
`REQUIRED_USE` apply at fuzz 0. Full suite in the release commit's message.

## [0.49.0_p20261206] — 2026-12-07

Zeo `0.49.0` on the same Zed snapshot `344bcda0`: series `zeo-0.49.0_p20261206`, 279 patches
(277 carried + `0290`, `0291`). The directory was `zeo-0.48.0_p20261206` while the two were
written and renamed at the cut.

### Added

- `0290` (USE `kyomei`, after `0258`): a change of the project's kyomei account is delivered into
  the running adapter's folder (`zeo_kyomei::switch_in_place`) instead of restarting it;
  `DeliveredAccounts` keeps asked / folder / held account, read back from `kyomei list` every
  minute. Its tests never reach the host's kyomei: `zeo_kyomei::init_with` takes the switch's
  backend, and other crates' tests call `init_without_switching`.
- `0291` (USE `kyomei` and `kekkai`, after `0259`): a jailed start records its Claude folder, so
  `0290` switches a jail in place too.

Gates (lab): targeted 605/605; a red probe with the delivery switched off fails 4 of the 6 new
tests; clippy clean on `zeo_kyomei`, `agent_ui`, `agent_sandbox`, `settings_ui`; full suite
10090/10090; 168 USE sets with `kyomei` on apply at fuzz 0.

## [0.48.0_p20261206] — 2026-12-06

Zeo `0.48.0` on Zed snapshot `344bcda0` (was `c486b4eb`; 16 upstream commits, Zed still
`1.33.0`): series `zeo-0.48.0_p20261206`, 277 patches (265 carried + `0278`–`0289`). The
directory was `zeo-0.47.0_p20261206` through the carry and the eleven patches after it, and was
renamed at the cut: `0279`–`0289` add what a user sees, so the version is a minor.

The cut, with all 277: `verify.sh` 277/277 and `patch -F0` with no fuzz and no offset;
`check-sync.sh` in sync against a worktree on the overlay's `origin/master` carrying the new
ebuild; all 340 USE combinations apply (`0058`'s fuzz without `kekkai` as before);
`check-rebrand.sh` no drift; rustfmt clean on the 38 `.rs` files the eleven touch. On bentoo-lab
(job `20261206-223833-1cefee`) `test.sh` 10084 passed, 29 skipped, plus `terminal`,
`terminal_view`, `theme`, `svg_preview` and `gpui_linux` 294/294 (none is in `test.sh`'s crates)
and clippy `-D warnings` on 20 crates with only `0002`'s 5. `ebuild … clean prepare` passes with
the host's USE (275 patches), with `USE="-test -devtools-panel"` (273) and with `USE=test` (277);
`pkgcheck` reports only the two findings the published ebuild already has. The lock:
`cargo metadata --locked` on the full-series tree passes and leaves `Cargo.lock` as the series
wrote it. The build: the ebuild's `compile` phase on the desktop, as the user, 32 jobs — `cargo
build --release` of `zed`, `cli`, `zeo_browser_host` and `extension_cli` (9 min 41 s) and of
`remote_server` (6 min 58 s), `cli --version` answering `Zeo zeo 0.48.0_p20261206`, and
`lock-edges-check.py` between the prepared and the built tree's `Cargo.lock` finding no edge
cargo had to add.

The carry itself (266 patches, 265 + `0278`) went through `refresh.sh`, which stopped twice on
context: `0127` (zed #67922 moved `DownloadConpty` to the stable ConPTY) and `0214` (#67744
added two actions to `terminal_view`'s `actions!` list). Both were re-applied by hand onto the
new lines; no patch changes what it adds or removes, none dropped, every header kept byte for
byte. `CRATES` unchanged: `Cargo.lock` gains only the workspace crate `gpui_d3d11`. `verify.sh`
266/266, and
the series applies with `patch -F0` (no fuzz, no offset); all 340 USE combinations
`REQUIRED_USE` allows apply, and the fuzz 2 that `0052` and `0057` had needed since `0274`
went in ahead of them is gone (`0058`'s without `kekkai` stays). On bentoo-lab, those 266:
`test.sh` 10062/10062, 29 skipped, plus `terminal` and `terminal_view` 223/223 (not in `test.sh`'s
crates; `0214` changes both), clippy `-D warnings` on 13 crates with only `0002`'s 5 known
findings (job `20261206-183644-fa1719`); the release build (`lab.sh build`, `cargo --locked`)
passed; the Windows build in the lab's guest passed (`release-windows.sh`: zip and installer,
PE checks ok, `gpui_d3d11`'s build-time shaders compiled).

### Added

- `0278` (ungrouped, after `0275`): the catalog follows this snapshot — the terminal menu's
  "Open Output in Editor" and "Open Selection in Editor" (#67744) and their action names in
  en-US and the fifteen translations (Lara drafts aligned by hand, native review owed), six
  non-prose strings in en-US only, four gone ids dropped. en-US `zed-core.ftl` 8,139 → 8,145
  ids. `0235` and `0256` regenerated in context only.
- `0279` (`claude-agent-acp-plus`, at the group's end): what another thread said arrives as a
  Markdown quotation — Send to Parent's block and Summarize Session's New Thread, through
  `0070`'s `quote_excerpt`. On `0071` and `0189`, whose files only that group has.
- `0280` (ungrouped): the default icon theme knows more of the files Zed itself opens — a
  table of Zeo's own merged after Zed's, no new art. `theme` is not in `test.sh`'s crates.
- `0281` (ungrouped): `svg_preview.open_svg_files_in_preview` (off) opens an SVG in its
  preview, Markdown's mechanism; `svg::OpenSource` is the way back. `svg_preview` gains
  `settings` and `collections`, with their `Cargo.lock` edges, and loses `test = false`.
  Fixed on the way in: the `SettingsContent` literal of `settings/src/vscode_import.rs`
  lacked the new field (E0063). `svg_preview` is not in `test.sh`'s crates.
- `0282` (ungrouped): a thread's sidebar row shows one tag, its primary one, and a "+"; chosen
  in the Tags picker, stored in a sqlez domain of its own (`thread_primary_tag`). On `0048`
  and `0068`, both ungrouped. Fixed on the way in: a missing `use std::path::Path` in
  `thread_tags_picker_primary_tests.rs`, and `a_row_is_given_its_primary_tag_first` asked
  `chips_drawn_on` while two rows carried tags (the fixture answers for the first chips drawn).
- `0283` (ungrouped): zed PR #67928, an external file drop is not ignored after a key press.
  The PR's code unchanged.
- `0284` (ungrouped, no `@platform`, as `0275`): zed PR #66837, a shortcut on a dead key works
  on international layouts. The PR's code unchanged. `gpui_linux` is not in `test.sh`'s crates.
- `0285` (ungrouped): zed PR #67745, an external agent's thread keeps its unsent prompt across
  a restart. The PR's code unchanged; upstream lines only, so it sits before every group that
  changes `conversation_view.rs`.
- `0286` (ungrouped, no `@platform`, on `0284`): zed PR #66544, a file dropped from Nautilus
  lands on X11. The PR's code unchanged.
- `0287` (ungrouped, **before** `0270`): a local stdio MCP server inherits `PATH` and the
  toolchain homes, and nothing else, from the project's shell (the narrowed form of zed PR
  #60801). Written on top of `0270` and reshaped to stand without `USE=azukari`: it spells
  the `secret://` prefix itself (`SECRET_REFERENCE_PREFIX`) instead of importing
  `secret_refs::SECRET_SCHEME`, and its comments no longer say "the wrapper above".
- `0288` (`claude-agent-acp-plus`, after `0279`): one line, `0281`'s setting in `0172`'s
  `ZEO_SETTING_PATHS`. Split from `0281` because `zeo_badge.rs` exists only in that group.
- `0289` (ungrouped, last of the block): the catalog follows `0281` and `0282` — six strings
  in en-US and the fifteen translations (Lara drafts aligned by hand, native review owed).
  en-US `zed-core.ftl` 8,145 → 8,151 ids.

### Changed

- Regenerated on top of `0280`–`0289`, every header byte for byte: 85 patches in `@@` and
  `index` lines only (`0235` and `0256`, which `0289` moved, among them); `0067`, `0103`,
  `0123` and `0270` in context lines too (`0270`'s wrapper block now lands above `0287`'s
  merge, and its `mod secret_refs;` beside `mod tool_environment;`); `0096` adds one blank
  line fewer in `thread_organization.rs` (the line after the `pub mod` list is `0282`'s now).

- `0148`: a test, `request_raw_timeout_tells_the_server`, and a header paragraph. Upstream
  #67919 cancels a timed-out request on the server from inside the function `0148` turns into
  `send_request`, so `request_raw` (the MCP-over-ACP proxy of `0149`) does too; read against
  the proxy that is right, and the test holds it. No code change.
- `release/windows/build-inputs.lock`, `build.ps1`: ConPTY pinned at the stable
  `1.25.261109001` of `v1.25.3131.0` (was the `1.25.260710002` preview), the package
  `bundle-windows.ps1` asks for since #67922. With the old name `0127`'s guard would have
  missed the pinned file and the script downloaded its own. The zip's `conpty.dll` and both
  `OpenConsole.exe` are byte-identical to the pinned package's.
- `rebrand/zed-literals.txt`: one new literal accepted, `"Zed"` in the test module #67919
  added to `context_server/src/client.rs` (a fixture; the scanner does not take the file for
  a test).

### Notes

- **Not run with `0279`–`0289`: `lab.sh build` (the portable release build, `cargo --locked`)
  and the Windows build.** The figures for both in the carry's paragraph are the 266-patch
  series'; both belong to the `zeo-bin` and Windows releases, which come after this cut. Until
  then `0282`'s `sql!` and `0281`'s two `Cargo.lock` edges are unproven on Windows. Also owed:
  the Xvfb proofs of `0281` and `0282`, and a native review of `0278`'s and `0289`'s
  translations.
- **The ebuild's build is offline, not `--locked`.** The cargo eclass turns the git
  dependencies into paths, so `Cargo.lock` changes legitimately there and a missing edge would be
  added in silence, as in `test.sh`. In this build 85 `source =` lines went, and `wgpu-hal`, one
  of the rewritten crates, was resolved again onto `ordered-float` 4.6.0 where the lock names
  5.5.0 (both are in `CRATES`; no patch touches it, and the portable build keeps 5.5.0). What
  stands in for `--locked` at a cut without the portable build is the pair above: `cargo
  metadata --locked` on the series applied to the pristine source (network on, a `CARGO_HOME`
  of its own: 3 GB, 7 minutes), and `lock-edges-check.py` over the ebuild's `Cargo.lock` before
  and after.
- **A user-run `ebuild … compile` hands rustc to whichever sccache server answers its port.**
  `package.env` sets `RUSTC_WRAPPER=sccache` for `app-editors/zeo`, and the server, not cargo,
  runs rustc. The first attempt found a server a session pinned to 8 CPUs had started minutes
  before (any `cargo` call under `~/.cargo/config.toml` starts one): cargo ran 32 jobs in the
  unpinned `systemd-run --user` unit and every rustc ran on 8 CPUs outside it. With
  `SCCACHE_SERVER_PORT` of its own in the calling environment — it wins over `package.env` — the
  build starts its server inside the unit, at the unit's CPUs, and the unit's end stops it, which
  also avoids the orphan server holding a deleted `TMPDIR`. Measured there: 17 min wall clock,
  3 h 13 min CPU, 37.8 GB peak for the unit, the host's swap up by 1.3 GB.
- **The lab builder image was not rebuilt.** `zeo-builder-image.sh` waited two hours in the
  lab's queue behind another consumer and was stopped; `.lab.toml` still pins
  `20261205-dee577d8e482`, whose tree has no ebuild for this `PF`. The suite ran on that image
  with the ebuild handed in as a one-package repository (`lab-overlay-344b/` beside the main
  checkout, untracked, as `lab-overlay-0160` did). Until the image is rebuilt and pinned,
  `scripts/test.sh zeo-0.48.0_p20261206` through `lab` stops at "no ebuild" (the one-package
  repository there still names the ebuild `zeo-0.47.0_p20261206`).
- `check-strings.sh` reports 0 new and 0 gone and still exits 1: 56 ids sit under another
  `# crate` line than the extractor would write (5 of them moved from `gpui_windows` to
  `gpui_d3d11` in this range), which is the file's older order and is left alone so later
  patches' hunks keep their context.
- Not looked at in a running editor: the terminal's context menu now shows upstream's two
  entries above `0214`'s "Share with Agent".

## [0.47.0_p20261205] — 2026-12-05

Zeo `0.47.0` on Zed snapshot `c486b4eb` (was `2ef6b6b4`; 15 upstream commits): series
`zeo-0.47.0_p20261205`, 265 patches (259 carried + `0272`–`0277`). The carry (as
`zeo-0.46.0_p20261205`, renamed at the cut) went through `refresh.sh`, then four fixups for
upstream `3cf88a828` (managed resources: `Project::local/remote` and the registry npx agent take a
`ManagedResourceStore`), in the test code of `0046`, `0056`, `0057` and `0227`; none dropped, every
header kept byte for byte. `CRATES`: `rsa` 0.10.0, `pkcs1` 0.8.0, `crypto-primes` 0.7.2 added
(1475). Upstream's async window creation (`2593960ff`) needed no patch change. Lab builder image
rebuilt (see `.lab.toml`). On bentoo-lab: `test.sh` 10057/10057 (job `20261206-000602-9f443c`),
clippy `-D warnings` only `0002`'s 5 known findings; the browser/devtools contract tests 9/9
against zeo-browser and zeo-devtools 0.3.1's fixtures (job `20261206-002331-78a35c`).
`verify.sh` 265/265; all 340 USE combinations `REQUIRED_USE` allows apply.

### Added

- `0272` (ungrouped, after `0243`): upstream's `accessible_mode` also turns on AccessKit at
  startup (read from the user settings file, so a change needs a restart);
  `ZED_EXPERIMENTAL_A11Y` 1/0 still overrides. Placed at the end of the unconditional block, not
  of the file, which would have put it inside the azukari group; 38 later patches regenerated in
  context only.
- `0273` (ungrouped): the 42 strings this snapshot brought onto Zed's screens, en-US `zed-core.ftl`
  8,090 → 8,132 ids, Lara drafts in the fifteen translations (native review owed).
- `0274` (ungrouped): gpui `scroll_smoothing.rs` — wheel notches glide (120 ms) and touchpad
  flings coast on Linux/FreeBSD; setting `smooth_scroll { wheel, duration_ms, kinetic }`, on by
  default, off under reduce motion; debug-only `dev::InjectFling` for the Xvfb proof.
  `0275` (ungrouped): Wayland ends a finger scroll on `axis_stop` and binds the hold gesture.
- `0276` (`USE=browser-extension`, after `0084`): a permission request reaches the browser with
  the call's kind and raw input (8 KiB cap), only for a zeo-browser newer than 0.3.0 (0.3.0
  decodes strictly); a client not sent them is not offered Allow always and is refused it
  (`bad_request`, one WARN line).
- `0277` (`USE=kekkai`, after `0190`): for a jailed project, config the jail can write — nested
  `.zed` settings/tasks/debug, any `.vscode` tasks/launch — is held back by the settings
  observer and logged once; `0057`'s header lists the gap as closed.

### Changed

- `0190`: a refused git command is refused with `--git-dir`, which git reads ahead of `GIT_DIR`,
  so a project env naming the repository no longer undoes the refusal.
- `0270`: an MCP env name outside `[A-Za-z_][A-Za-z0-9_]*` refuses the start instead of reaching
  `azukari --env`.
- `0063`: the devtools panel's hello gains an optional `panel_version`; a panel newer than 0.3.0
  is sent the kind and raw input and keeps Allow always, an unversioned one stays as before.
- `0025`: three of `c486b4eb`'s new literals say Zeo (managed resources, Node check, the
  managed-resources notice); the four `ZedIndustries.Zed*` Windows channel ids are accepted in
  `rebrand/zed-literals.txt`.
- `0046`: its npm-path tests configure an impossible Node, so they fail fast again under
  managed resources ("Parking forbidden" before).
- `0058`: the host-manifest contract test compares the Chrome fixture only, as zeo-browser 0.3.0
  ships (it skips unless `ZEO_BROWSER_CONTRACT_DIR` is set, which hid it).
- `0269`: the catalog test's language list as rustfmt writes it.
- The checkout's directory is `zeo-patches/` (was `zed-patches/`, 2026-12-04), matching the
  repository. `scripts/lab.sh` syncs to `src/zeo-patches` on the lab, `selftest.sh` and
  `tests/lab-local.sh` build their fixture chain under that name, and the provenance text and
  `make-bin-release.sh`'s steps say `zeo-patches`. Kept: the baseline author
  `zed-patches@localhost` (in the patch headers), the i18n catalogue headers, `scripts/proofs/`.
  The lab's `lab` cache moved with it (`zeo-patches-f93ac89b`, 110 GB, warm). selftest 125/125.

## [0.46.0_p20261204] — 2026-12-04

Zeo `0.46.0` on Zed snapshot `2ef6b6b4` (was `a95b361b`; 45 upstream commits, Zed still
`1.33.0`): series `zeo-0.46.0_p20261204`, 259 patches (247 carried + `0260`–`0271`). The carry
(as `zeo-0.45.0_p20261204`, renamed at the cut) went through `refresh.sh` with no conflict and
nothing dropped. Of the three upstream commits that touch what the series
does, none replaces a patch: `08e8710` (rename syncs the title to the agent with
`session/set_title`, behind `acp-beta`; Claude Agent (Plus) does not implement it yet), `0b8441e`
(an `agents_sidebar::ImportThreads` action), `c11a2c0` (a removed project's workspace no longer
retained). `CRATES`: `taffy` 0.15.0 → 0.16.1. Lab builder image rebuilt from a scratch overlay
clone (see `.lab.toml`). On bentoo-lab: `test.sh` 9951/9951, 29 skipped, run again after the
fixes below with the same count; clippy `-D warnings` on the 16 crates where the upstream range
and the series meet: only `0002`'s 5 known findings; the release build (`lab.sh build`,
`cargo --locked`) passed, and so did the Windows build in the lab's guest (`release-windows.sh`,
zip and installer, PE checks ok). `verify.sh` 247/247; all 170 USE combinations `REQUIRED_USE` allows
apply.

### Added

- `0260` (`USE=claude-agent-acp-plus`, after `0222`): the plan card's eye hides its completed
  items (operator, 2026-12-04); the rule is `thread_view/plan_completed_filter.rs`, a pure
  function with its own tests. Adding it regenerated 23 later patches in context only. 248
  patches; 170/170 USE combinations apply.
- `0261` (ungrouped, after `0203`): `Headline::new` and `Callout::description` pass their text
  through `zeo_text::translate`, as `Label::new` does; tests install a sentinel translator.
- `0262` (ungrouped, catalog files only): en-US `zed-core.ftl` 7,693 → 8,090 ids (+427, -30), the
  eight shipped translations revised for the 427 and rid of the 30; also drops a stale
  `zed-9e13a7e570813ddf` (0256's old page description) that the fixed extractor exposed.
- `0263`–`0269` (ungrouped, new files only): ko, zh-TW, pl, tr, cs, uk, pt-PT — Zed's strings as
  Lara drafts written by `scripts/i18n-lara-draft.mjs`, Zeo's twelve screen files revised;
  `catalog_tests`' list of machine-translated languages gains each. 257 patches.
- New USE flag `azukari` (default on; `RDEPEND` on `app-crypt/azukari`), two groups at the end of
  the series: `azukari` with `0270` (`project`: a local MCP server whose env holds `secret://`
  references starts as `azukari --env NAME… -- <command>`; refused, naming the variables, when
  azukari is not on PATH; remote and jailed servers untouched) and `azukari-kekkai` with `0271`
  (`settings_ui`: the Secrets page's "in plain text" section over Zeo's settings, open
  projects' `.mcp.json` and `~/.claude.json`; messages in sixteen languages). 340/340 USE
  combinations apply. Test fixtures use low-entropy fake keys so `generic-api-key` stays quiet
  without an allowlist.
- `scripts/i18n-lara-draft.mjs`: drafts a language's `zed-core.ftl` with Lara (no_trace) without
  an agent, skipping ids no reviser ever translated and dropping drafts whose `%N` or backticked
  text changed. Credentials from the environment or the lara-translate MCP entry; never printed.

### Fixed

- `scripts/i18n-extract.py`, which had kept most of the agent panel out of the catalog: it cut each
  file at its first inline `#[cfg(test)] mod` (thread_view.rs at line 614 of 19,446) — now it
  removes only each test module's body, with strings, chars and comments skipped while counting
  braces (an escaped line break included); it matched constructors one line at a time — now over
  the whole file, so rustfmt-split calls count; it learnt `.submenu/.action_checked/.link/
  .description/.headline/.title`, `Toast`, `StatusToast`, `MessageNotification`; `.header(` only
  with a single argument (no HTTP header names); `visual_test_runner.rs` is skipped. Four new
  unit tests (18 in all).

### Changed

- `0025` also says Zeo in the two strings `08e8710` added ("Title saved in Zeo. …"), which
  `check-rebrand.sh` stopped on.
- rustfmt drift, there since before this bump, fixed in the patches that create the lines: the
  `mod` order in `agent_ui.rs` (`0238`, `0253`, with context resolved in `0193`/`0246`) and
  `git.rs` (`0190`), line widths in `0194`, `0195`, `0203`, an indent in `0239`. 49 patch bodies
  change in all (the rest in context and `index`/`@@` lines only); every header is unchanged.
- `scripts/selftest.sh`: the protocol case reads `check-protocol.sh`'s `DERIVED_AGAINST` instead of
  a copied CLI version, which had gone stale (2.1.316 vs 2.1.330).

### Notes

- `check-strings.sh`: 38 new strings the catalog lacks, input to the next translation round.

## [0.45.0_p20261202] — 2026-12-04

Zeo `0.45.0` on the same Zed snapshot `a95b361b`: series `zeo-0.45.0_p20261202`, 247 patches
(243 + 4): `0256`-`0258` in the kyomei group after `0255`, `0259` in the kyomei-kekkai group after
`0250`. On bentoo-lab: `test.sh` 9910/9910, 29 skipped; clippy `-D warnings` on the crates the
series touches: only `0002`'s 5 known findings. Red probes: `0257`'s re-apply disabled failed two
zeo_kyomei tests; `0259`'s policy call disabled failed both `jail_swap_launch_tests`. `verify.sh`
247/247. Xvfb proof of `0256`-`0258` with a debug build made on the lab (hub
`docs/assets/zeo-0256-0259-ai-accounts-2026-12-03/`), which found two defects fixed before the
release (see each patch's header).

- Added `0256` (`USE=kyomei`): the page is "AI Accounts (kyomei)", kyomei's strings name no single
  provider (nine locales), accounts under a provider header; keys stay `claude_accounts.*`.
- Added `0257` (`USE=kyomei`): the page's "Automatic Swap" section, and a change handed to kyomei
  at once for every folder whose policy moved.
- Added `0258` (`USE=kyomei`): the agent menu's "Automatic Swap for This Project" -- the default,
  off, or own thresholds (which open the page from the conversation's focus).
- Added `0259` (`USE="kyomei kekkai"`): a jailed start hands kyomei the project's swap policy, and
  the jail's folder joins the panel's re-apply.

### Notes

- `lab-overlay-0256/` is the round's scratch: a ::bentoo copy whose `app-editors/zeo` carries the
  0.45.0 series, `ZP_TEST_WORKDIR` still at the 0.43.0 PF's work dir (same CRATES).

## [0.44.0_p20261202] — 2026-12-03

Zeo `0.44.0` on the same Zed snapshot `a95b361b`: series `zeo-0.44.0_p20261202`, 243 patches
(239 + 4), all four in the kyomei group after `0249`. On bentoo-lab: `test.sh` 9897/9897, 29
skipped; clippy `-D warnings` on the crates the series touches: only `0002`'s 5 known findings;
Red probes for `0252`'s three rules each failed their test. `verify.sh` 243/243. Xvfb proof of
`0253`-`0255` with a debug build made on the lab (hub `docs/assets/zeo-0252-0255-kyomei-swap-2026-12-03/`).

- Added `0252` (`USE=kyomei`): one kyomei delivery per folder and account, never killed mid-write,
  a blocked one tried once more.
- Added `0253` (`USE=kyomei`): the agent menu's "Claude Accounts…" and "Account for This Project".
- Added `0254` (`USE=kyomei`): each account's plan and usage on the accounts page (kyomei 0.5.0's
  `quota --json`).
- Added `0255` (`USE=kyomei`): `claude_accounts.swap`/`projects_swap` handed to kyomei's `policy`
  at each start, and the exhausted warning. zeo_kyomei gains the `zed_actions` edge in Cargo.lock.

### Notes

- The lab's caches were emptied after 0.43.0: `lab-overlay-0252/run-test.sh` points
  `ZP_TEST_WORKDIR` at the 0.43.0 PF's own work dir, which `test.sh` unpacks.
- Not covered: a jailed project gets no swap policy (its delivery is `0218`'s, kyomei-kekkai).

## [0.43.0_p20261202] — 2026-12-02

Zeo `0.43.0` on Zed snapshot `a95b361b` (was `e09d1f01`; 16 upstream commits, Zed
`1.33.0`): series `zeo-0.43.0_p20261202`, 238 patches, carried by `refresh.sh` with no conflict —
46 patch bodies changed, only in `index`/`@@` lines, the `zed` package's `1.33.0` in context, and
the context `0218`/`0246` read in `zeo_kyomei/src/settings.rs`. `CRATES` unchanged (the lock only
gains a `ttf-parser` edge upstream). No rebrand drift. On bentoo-lab: `test.sh` 9880/9880, 29
skipped; clippy `-D warnings` on the 64 crates the series touches: only `0002`'s 5 known findings.
`verify.sh` 238/238; kyomei × kekkai combinations apply (238/228/188/181); `ebuild prepare` 236.

- Added `0251` (`USE=kekkai`, after `0244`): a jailed session of Zeo's Claude adapters gets
  `strictMcpConfig` in `_meta.claudeCode.options`, so the CLI in the jail loads only the MCP
  servers Zeo hands it (Zeo `0.43.0`). Series 239 patches; `verify.sh` 239/239; combinations
  without the test group 237/227/186/179; bentoo-lab `test.sh` 9882/9882, 29 skipped, clippy
  only `0002`'s 5.

### Notes

- `check-strings.sh` lists "Quick Look" (`project_panel`, macOS only) as the one new upstream
  string; the rest of its list is the catalog lagging the series, as before.

## [0.42.2_p20261201] — 2026-12-02

Zeo `0.42.2` on the same Zed snapshot `e09d1f01`: series `zeo-0.42.2_p20261201`, 238 patches
(235 + 3). Built and tested locally (the operator's call for this round, all cores): `test.sh`
9869/9869, clippy `-D warnings` clean on zeo_kyomei, agent_sandbox and agent_ui, `verify.sh`
238/238, the four kyomei × kekkai combinations apply (238/228/188/181); Xvfb proof in the hub,
`docs/assets/zeo-0249-account-quota-switch-2026-12-02/`. No binaries for this version.

### Added

- `0248` (USE `kyomei`, on `0246`) a new thread does not reuse an adapter started on an account its
  project no longer uses (`zeo_kyomei::DeliveredAccounts`, asked by
  `AgentConnectionStore::request_connection`); `account_delivered` logs `root=` and `dir=`.
- `0249` (USE `kyomei`, on `0248`) a usage-limit error (`errorKind` "rate_limit") offers another
  kyomei account; the choice becomes the project's and the agent restarts and resumes.
- `0250` (USE `kyomei` and `kekkai`, on `0247`) the jail's side of `0248`: a jailed start records
  its account, and the sandbox resolves a jailed project's account for zeo_kyomei.

### Notes

- `0249` reads `errorKind` from the error's text instead of adding a field to
  `ThreadError::Other`. The field was the first version, and it broke `0058` (browser-extension),
  which moves the matches on that variant and must apply with and without USE `kyomei`. Develop a
  group's patch in a tree with the series applied in order, not in the linear all-groups tree.
- `test.sh` needs `.git` to be a directory, so it ran through the prepared tree detached at the
  development commit, not through the development worktree.

## [0.42.1_p20261201] — 2026-12-02

Zeo `0.42.1` on the same Zed snapshot `e09d1f01`: series `zeo-0.42.1_p20261201`, 235 patches
(233 + 2). Built and tested on bentoo-lab (operator, 2026-12-02): `test.sh` 9860/9860, clippy
`-D warnings` clean on zeo_kyomei, agent_sandbox, agent_ui and settings_ui; Xvfb proof in the hub,
`docs/assets/zeo-0246-account-refusal-2026-12-02/`.

### Added

- `0246` (USE `kyomei`, on `0245`) an account failure refuses only Plus and the TUI (`claude-acp`
  keeps its own login), names an account the vault no longer holds (`unknown-account`), is logged
  and recorded per project so the thread offers another account, Claude Accounts, or -- unjailed --
  the native `~/.claude` login; an account no longer blocks `~/.claude` without the jail; removing
  an account clears the settings that still name it.
- `0247` (USE `kyomei` and `kekkai`, on `0218`) the jail's side: only the adapters get the account,
  a failure is named, logged and recorded as jailed (no native button), and the jail's
  `agent_sandbox.account` fields are cleared with the account.

### Notes

- The builder image's `::bentoo` stops at `zeo-0.40.0`, so the lab ran `test.sh` through a scratch
  `lab-overlay-0246/run-test.sh` that swaps in this package. `SKIP_TEST=1` there leaves
  `/zp/test/src` at the previous series: a build after it compiles stale source (cost one Xvfb
  round on 2026-12-02).
- Seen in the proof, not changed: the launch hook runs twice per thread start (two refusal lines).

## [0.42.0_p20261201] — 2026-12-02

Zeo `0.42.0` on Zed snapshot `e09d1f01` (27 commits after `9a112823`): series
`zeo-0.42.0_p20261201`, 233 patches (228 + 5). Built and tested on the host at 32 cores, one compile
at a time (operator, 2026-12-02).

### Added

- `0241` (UNGROUPED) under a test, `channels_with_threads` reads a scratch dir, never the
  operator's `<data dir>/db/0-<channel>/db.sqlite` (upstream code; the bump's test run touched
  `db/0-nightly`).
- `0242` (UNGROUPED, on `0237`) claude_home: every project asked before its first start; Migrate only
  with history, found by the transcripts' `cwd`; one shared source (links + the host plugins cache);
  subfolder/worktree keys, `file-history` and `history.jsonl` copied; copies on own threads;
  backups 0700; older folders measured.
- `0243` (UNGROUPED, on `0238`/`0242`) the question as verbs (Continue, Start, Migrate) with a "Run in a
  jail" switch; older folders in "Claude Folder..."; nine locales.
- `0244` (USE `kekkai`, on `0239`/`0242`) the jail maps the shared config read-only and saves the
  question's switch before the first start.
- `0245` (USE `kyomei`, on `0240`) a project's Claude folder is no longer seeded with copies.

### Changed

- The bump: `refresh.sh` stopped at `0016` (upstream deleted `MessageEditor::is_completions_menu_visible`
  and `trigger_completion_menu`); finished by cherry-picking the 228 commits onto the new baseline,
  `0016` resolved on context only. No patch's added or removed lines changed.
- The ebuild's `CRATES` follow upstream's `Cargo.lock`: `async-tar@0.7.0` from crates.io (no longer a
  git crate), `redox_syscall` 0.7.5 -> 0.9.5, `filetime@0.2.29` gone.

### Notes

- Gates on this host: `test.sh` 9856 passed / 29 skipped (final state), clippy only `0002`'s five
  known findings, `cargo build --locked -p zed`, verify 233/233, the four kekkai x kyomei USE
  combinations apply. `cargo fmt --check` keeps 19 findings that predate this round.
- Probes P1-P7 (claude 2.1.332) are recorded in the hub's `docs/CLAUDE-HOME-0.42-PLAN.md`.

## [0.41.0_p20261130] — 2026-12-01

Zeo `0.41.0`, same Zed snapshot `9a112823`: series `zeo-0.41.0_p20261130`, 228 patches (224 + 4).
One Claude folder per project, jailed or not -- the redesign of the history migration that
`0231`-`0234` attempted and 0.40.0 shipped without. Built and tested on the host at 30 cores, one
compile at a time (operator, 2026-12-01).

### Added

- `0237` (UNGROUPED) the `claude_home` crate: the project's folder, the marker that records the
  operator's answer, the never-overwriting copy and its conflicts. The launch hook `0223` created
  moves here, in `project`, and takes steps in order (`AgentLaunchHook::add`); `custom.rs` runs it.
- `0238` (UNGROUPED) agent_ui's question, diverged-copies and "Claude Folder..." modals.
- `0239` (USE `kekkai`) the jail runs with the project's folder (`--claude-dir`, with or without
  `--state-root`), claims the project, lists its old folders, retires `~/.claude-jailed`.
- `0240` (USE `kyomei`) the account's badge lands in the project's folder.
- `claude_home` joins `test.sh`'s `CRATES`.

### Changed

- `0223` no longer creates `zeo_launch_hook.rs` nor the call in `custom.rs` (both in `0237`) and
  adds its step with `add`.
- `0235`'s `probe_locate_prefers_the_setting_then_path` expects kekkai first, then ai-jail, from
  PATH: it failed on any machine with kekkai installed.
- The `agent_ui` `zeo_i18n` dependency is `0238`'s; the later pt-BR patch that also added it no
  longer does (a duplicate key would not parse).
- 52 later patches regenerated for context only.

### Notes

- Two tests of the first draft touched the operator's real data: launches with the real
  environment made 57 project folders under `~/.local/share/zeo/projects`, and `agent_sandbox::init`
  in a test moved `~/.claude-jailed` into the backups. Both undone the same minute; both guarded
  (`executor.is_test()`), and the guards are named in `0239`'s header.
- `test.sh` refuses a prepared tree whose `.git` is a file: a `git worktree` of another tree does
  not work as `ZP_WORKROOT`; a `git clone --shared` does.

## [0.40.0_p20261130] — 2026-12-01

Zeo `0.40.0`, new Zed snapshot `9a112823` (was `0f009536`; 39 upstream commits, 209
files): series `zeo-0.40.0_p20261130`, still 218 patches, same USE grouping. `refresh.sh` stopped
at `0010` (upstream's new `system_notifications` module beside `set_as_default` in `agent_ui.rs`),
so the series was carried by cherry-picking the tested commits onto the new baseline: six
import/`mod`-list conflicts, all context. Real changes:

- `0225`: Zed #66287 moved agent notifications to native desktop notifications and dropped
  `show_notification`'s `IconName` argument; the desktop channel calls it without one. Header note.
- Zed #67664 made `db::ALL_FILE_DB_FAILED` private: `0048`'s thread-organization store, `0035`'s task
  history and the patches built on them (`0056`, `0096`, `0103`, `0123`) read
  `db::file_db_failure().is_some()` instead, comments included -- rewritten in every snapshot, so
  each patch carries its own part.
- `0025`: two new upstream literals in the database-failure notice name the running application
  and say Zeo; the rest of the rebrand check's new entries (test-only identity, the Delta-plan
  notice) accepted in `rebrand/` after triage.
- `0051`: header and module doc no longer say the isolated Plus adapter authenticates with
  `ANTHROPIC_API_KEY`; new optional `ZEO_E2E_PLUS_CONFIG_DIR`.
- The rest regenerated (context and line numbers only).

Tooling: `test.sh --e2e-subscription=kyomei:<ref>` runs the Plus e2e suite on a kyomei account
(`kyomei deliver <ref>` into a private temporary config dir, `CLAUDE_CODE_OAUTH_TOKEN` unset);
`usage` prints the whole header. Not run: it spends the account's quota and is host-only.

Overlay: the ebuild changes only `EGIT_COMMIT` and the wgpu git revision (`cddb2f5d` ->
`40f4aac8`, 13 `GIT_CRATES`); `CRATES` unchanged. Full suite on bentoo-lab: 9761 passed, 29
skipped, 134 doctests; clippy only `0002`'s five; i18n-check 0; `verify.sh` 218/218;
apply-combo all / -kyomei / -ai-jail as before (fuzz only `0058` without `ai-jail`).

New patches of the round (asks of 2026-12-01; every one's reasoning, tests and restart semantics in
its header). The series grows from 218 to 224 (`0231`-`0234` dropped, see below); the group the
first five join was `ai-jail` until the rename below and is `kekkai` now:

- **`0227`** (kekkai, after `0226`): a click on blank space of the Agent Sandbox and Agent Memory
  pages keeps their scroll -- the page roots prevent the mouse down that reached upstream's
  `NonFocusableHandle` (`focus_next` -> first Tab stop -> `RevealOnFocus` scroll). The Tab walk's
  window setup moved to a shared test harness.
- **`0228`** (kekkai): `syscall_view` and `minimal_etc` on by default, the default skipped on a
  sandbox without the option (as `0163`), a project's own choice still refused;
  `agent_sandbox.projects.<key>.gpu` passes `--gpu`; Give the GPU switch.
- **`0229`** (kekkai): `capabilities.agents` -- `~/.claude/agents` mapped read-only and linked
  into the jail's config dir (`agent_sandbox::agent_maps`); off by default.
- **`0230`** (kekkai): `SecretsVaultForm`, the Secrets page's listing and form as one entity
  behind a `VaultBackend`, inline under "Add a Secret" in the jail page's Secrets block, an
  example row, Open Secrets Page.
- **`0235`** (kekkai): the sandbox is kekkai -- `kekkai` looked up first,
  `ai-jail` after for one release (WARN); both version lines and scope names; `--kernel-release`
  for the new `agent_sandbox.kernel_release`; the tool named kekkai in the nine locales'
  agent-jail/agent-sandbox/secrets catalogs. Then the whole rename (operator, 2026-12-01:
  "translate everything in the new release"), see below.
- **`0236`** (kekkai, after `0235`; operator, 2026-12-01): the operator's read-only folders
  (`agent_sandbox.ro_maps`) stay mapped when the project has Skills off. A bug since `0221` (Zeo
  0.37.0): the folders were chained into the skill maps, which a project without skills drops, so
  a folder listed as read-only was silently absent in the jail. They now have their own field
  (`Checked::operator_ro_maps`, as `0229`'s `agent_ro_maps`); skill maps stay conditional. Tests:
  `operator_ro_maps_tests` (Skills off maps the folder; Skills on maps both; Skills off maps no
  skill folder).
- Regenerated on top of them (context, line numbers and `index` lines only): `0002`, `0035`,
  `0052`, `0057`, `0058`, `0066`, `0067`, `0162`, `0183`, `0185`, `0218`, `0219`, `0223`.
- **`0231`-`0234` dropped before the release** (operator, 2026-12-01): the history migration
  (`transcript_carry` crate; jailed start, kyomei account and `0141`'s restart copying sessions
  between config dirs) copied at every start. It is redesigned for 0.41.0 around one Zeo-owned
  Claude config dir per project, jailed or not, and a one-time migration the user chooses. With
  them gone `0141`'s restart carries its session as it did in 0.39.0, `test.sh`'s `CRATES` lose
  `transcript_carry`, and `0235` sits on `0230`. Regenerated (context and line numbers only): `0002`,
  `0035`, `0052`, `0057`, `0058`, `0066`, `0067`, `0162`, `0183`, `0185`, `0218`, `0219`, `0223`,
  `0235`.
  Checked on the host after the drop: verify.sh 223/223; check-sync in sync with both scratch
  overlays; apply-combo all 223, -kyomei 220, -ai-jail 178, both 176 (fuzz only `0058` without
  ai-jail, as before); clippy only `0002`'s five; Red (`red/9999-red.patch`, the six breaks left)
  fails 8 of 17 tests -- `0227` 2, `0228` 1, `0229` 2, `0230` 2, `0235` 1. Full suite on the next
  commit (the kekkai rename, on top of this one): 9788 passed, 29 skipped, 134 doctests.

**The ai-jail -> kekkai rename, finished in `0235`** (operator, 2026-12-01: every user-visible
"ai-jail" becomes "kekkai"):

- Strings, nine locales: the three zed-core strings whose ids hash the English -- the page title
  "Agent Sandbox (kekkai)", its description, "%1 is not a kekkai scope" -- get new ids (old ones
  removed, each translation kept but for the name; every locale keeps its id count); the
  agent-jail/agent-sandbox catalogs' `agent_sandbox.kekkai_path` and USE `kekkai`; two German
  messages that `0235` had missed; the section header, the disk-pause error, settings_content's
  doc comments (the settings schema) and default.json's comments. Search aliases: `kekkai` added,
  `ai-jail` kept.
- Setting: `agent_sandbox.kekkai_path`; `ai_jail_path` is still read as a field of its own, not a
  serde alias (an alias makes a file holding both keys a duplicate-field error, and
  fallible_options then drops the whole `agent_sandbox` section); `kekkai_path` wins.
- USE flag and groups: USE `ai-jail` -> `kekkai` in the ebuild (IUSE, REQUIRED_USE, RDEPEND
  `kekkai? ( || ( sys-apps/kekkai >=sys-apps/ai-jail-3.5.0-r5 ) )`, `use kekkai`, metadata.xml,
  a pkg_postinst notice on an upgrade from < 0.40.0); series groups `kekkai` and `kyomei-kekkai`
  (were `ai-jail`, `kyomei-jail`); the selftest fixtures follow. `0218`'s header notes the rename.
  The groups are labels only (`read_series`, `release_patches`); no script keys on their names.
- **zeo-bin 0.40.0** (its ebuild is written at release): the same flag rename -- IUSE `+kekkai`
  instead of `+ai-jail`, RDEPEND `kekkai? ( || ( sys-apps/kekkai >=sys-apps/ai-jail-3.5.0-r5 ) )`,
  every `use ai-jail` -> `use kekkai`, metadata.xml's flag, and the same pkg_postinst upgrade
  notice (`ver_test "${v}" -lt 0.40.0` over `REPLACING_VERSIONS`).
- Kept as ai-jail: the `.ai-jail` project file (kekkai reads it), the binary's own name on the
  fallback, the `ai-jail-<pid>` scope prefix, internal identifiers, the journal reason code
  `ai_jail_lacks_options`, dated history in headers and in `release/next/zeo-next.ebuild` (unused
  since 0.8.0).

Checked after the rename, on the host: full suite 9788 passed, 29 skipped, 134 doctests; clippy
only `0002`'s five; Red 9 of 20 failing (one break or more per new patch `0227`-`0230`, `0235`;
`kekkai_path` included); verify.sh 223/223; check-sync in sync for both scratch overlays;
apply-combo all 223, -kyomei 220, -kekkai 178, both 176 (fuzz only `0058`, as before); `ebuild
clean prepare` default 221, -kekkai 176, -kyomei 218, all rc=0; pkgcheck only the old x32 note
(with `sys-apps/kekkai` from `kekkai/packaging` beside it); i18n-check 0; selftest 116/121, the
same five `status.sh`/protocol failures as before the change.

Checked before `0231`-`0234` were dropped (superseded by the checks above; kept as the record of
that state): verify.sh 227/227; check-sync in sync; apply-combo all 227, -kyomei 222, -ai-jail 180,
both 177 (fuzz only `0058` without ai-jail, as before); i18n-check 0. Lab, targeted (the new patches' tests and
their neighbours): 171 run, 170 passed then 171 after `0230`'s fix (`agent_jail`, `jail_defaults`,
`minimal_etc`, `host_view`, `agent_maps`, `secrets_`); 267 passed (`history`, `mcp_servers`,
`agent_jail_restart`, `account`, `secrets`, `agent_jail_page_click`, all of `transcript_carry` and
`zeo_kyomei`). NOT yet run: the full suite + clippy over all 227, the Red probe
(`red/9999-red.patch`, nine breaks) and anything of `0235` -- the lab refused the slot (work disk
29 GiB, floor 30 GiB).

## [0.39.0_p20261128] — 2026-11-30

Zeo `0.39.0`, same Zed snapshot `0f009536`. The series grows to 218: `0224`, `0225` and `0226` added, the
last three of the `ai-jail` group after `0221` (batch 3 of the 2026-11-29 proposal, asks 16 and
17); `0223`, `0218`, `0058`, `0063` and `0067` regenerated (context and line numbers only). Full suite on
bentoo-lab: 9735 passed, 29 skipped, 134 doctests; clippy only `0002`'s five; i18n-check 0.

- **`0224`** added: a jail log per project in `~/.local/state/zeo/jail-log/<name>-<hash>/`,
  outside every jail mount -- Zeo's `journal.jsonl` (launch with the argv redacted, ended, kill
  switch, paused/resumed with the cause, limit steps, restart, settings writes by key only) and
  ai-jail's `--egress-log`/`--run-summary` per start; `agent_sandbox.log` and `.notify`; the
  Agent Sandbox page's Jail Log section.
- **`0225`** added: the egress log's `deny` lines grouped by host and minute become a card beside
  the lock (Allow for This Project, Ignore), a `jail` datagram to zeo-systray >= 0.6.0 (the shared
  fixture `jail_notice.json`) and the desktop notification, the last two only out of view.
- **`0226`** added: "Probably blocked by the jail" under a failed tool call naming EACCES or
  EROFS in a jailed thread.
- Red on the lab, five breaks each failing its test: argv redaction skipping `--token`, the
  grouper notifying every denial, the registry ignoring Ignore, the file hint marking ENOENT, and
  the settings diff naming a list's entries. Xvfb proof on the host with a stub adapter in a real
  ai-jail 3.7.1: hub `docs/assets/zeo-0.39.0-jail-log-2026-11-30/`.
- The series applies in the three USE combinations with fuzz 0 except `0058`'s known
  `agent_ui.rs` hunk without `ai-jail`, as in 0.37.0 and 0.38.0.
- Trap met: rustfmt sorts `mod` declarations alphabetically even when each carries an
  attribute, so a new `mod` must be placed in order -- `0224`'s `jail_log_tests` sits where `0218`
  later inserts `jail_kyomei_tests`, which is safe only because `0218` always applies on `0224`.

## [0.38.0_p20261128] — 2026-11-30

Same Zed snapshot `0f009536`. The series grows to 215: `0222` and `0223` added; `0218` and `0219`
rewritten and regrouped; later patches regenerated (context and line numbers only).

- **`0222`** added, last of the `claude-agent-acp-plus` group after `0220` (batch 4 of the
  2026-11-29 proposal, ask 20): eight purpose words, the chip right after the kind, the Agent
  Tasks panel's chip, and history step 8 (`purpose`, the last value). Red on the lab: an ending
  without a tag overwriting the stored one, and the panel ignoring the live tag, each failed its
  test.
- **`0223`** added, opening the `kyomei` group (batch 7: §6.70 7.1-7.3): the `zeo_kyomei` crate
  (named for Cargo.lock's order: `ai_accounts` and `zeo_accounts` both landed beside lines only
  some builds have), `claude_accounts`, an unjailed agent's seeded config dir, and
  `project::zeo_launch_hook`, which agent_servers runs and zeo_kyomei sets.
- **`0219`** moved onto zeo_kyomei and before `0218`, in the `kyomei` group; **`0218`** moved to a
  new group, **`kyomei-jail`**, applied only with both USE flags -- the ebuild drops
  `REQUIRED_USE="kyomei? ( ai-jail )"` for `kyomei? ( claude-agent-acp-plus )`.
- The series applies in three USE combinations with fuzz 0 except one older case: all groups;
  `-kyomei`; `-ai-jail` needs eapply's default fuzz only for `0058`'s `agent_ui.rs` hunk, as it did
  in 0.37.0 (its context names `agent_sandbox_actions`).
- **`scripts/test.sh`** tests `zeo_kyomei` too.

## [0.37.0_p20261128] — 2026-11-30

Zeo `0.37.0`, same Zed snapshot `0f009536`. The series grows to 213: `0221` added; `0218`, `0219`
and twenty later patches regenerated (context and line numbers only, including the offsets
`0220` left in 0.36.0). Full suite on bentoo-lab: 9677 passed, 29 skipped, 134 doctests; clippy
only `0002`'s known `claude_code_ide` findings; `i18n-check` 0 problems.

- **`0221`** added, last of the `ai-jail` group (batch 2 of the 2026-11-29 proposal): a 10G disk
  quota on by default over the project and every writable folder; `limits.grow` (+10G / +4G up
  to 50G / 32G); the memory limit as the scope's `memory.high`, where the watchdog pauses the jail
(Resume grants 4G more), with `MemoryMax` at the ceiling;
  `agent_sandbox.ro_maps`; limit notices beside the lock; the Agent Sandbox page's Read-only
  Folders list, Grow switch and state-root picker. Two Red probes on the lab (only the first
  writable folder measured; read-only folders dropped) each failed its test. The fixtures that
  turned every limit off now set `"disk_quota": "0"` too.
- **`scripts/lock-edges-check.py`**, run by `test.sh` before it compiles: the rewritten test tree
  cannot run cargo `--locked` (its git dependencies become paths), so the check compares, for every
  workspace crate, the dependency names in the series' `Cargo.lock` with the ones cargo resolves,
  and stops on a missing or stale edge or a new crate with no lock entry. On 2026-11-29 0219's
  `chrono` edge passed the whole suite and failed only the zeo-bin build. Red on the lab with that
  edge removed (`settings_ui: cargo added chrono`), green on the 0.36.0 series; 6 cases in
  `scripts/lock_edges_check_test.py`, run by `selftest.sh`.

## [0.36.0_p20261128] — 2026-11-29

Zeo `0.36.0`, same Zed snapshot `0f009536`. The series grows to 212: one patch added, none
amended. Full suite on bentoo-lab: 9666 passed, 29 skipped, 134 doctests; clippy only `0002`'s
known `claude_code_ide` findings.

- **`0220`** added, in the `claude-agent-acp-plus` group right after `0216` (Zeo next §6.7, ask
  25): a thread whose first message runs an Epico story (`/epico:epico stories run <id>`, 0054's
  Run or typed) switches to the story's `run-model:` through `session/set_config_option` before
  sending; never mid-thread, never over a model the operator picked in the toolbar
  (`OperatorPickRecorder` in `ConfigOptionsView`). 14 tests; three Red probes each failed the
  test it targets. A test from `0073` builds `ConfigOptionsView` as a struct literal, so a new
  field of that view has to be added there too. GUI proof:
  `docs/assets/zeo-6.7-story-model-2026-11-29/` in the hub.

## [0.35.0_p20261128] — 2026-11-29

Zeo `0.35.0`, same Zed snapshot `0f009536`. The series is still 211: none added or dropped,
eleven amended. Full suite on bentoo-lab: 9652 passed, 29 skipped, 134 doctests; clippy only
`0002`'s known `claude_code_ide` findings; `i18n-check` 0 problems; selftest fails only the 12
cases that fail on `main` in the lab container (no `.zp-overlay`, Portage or `claude` there).

- **`0219`** amended: the expiry is shown on the viewer's clock (chrono's `Local`; `settings_ui`
  gains chrono's `clock` feature, already in the lock), and the page is in
  `zeo_badge::ZEO_PAGE_TITLES`. Red/Green on the lab: 20:00 vs 17:00 for a viewer at -3 h.
- **`0217`** amended: Z7's per-call check is `mcp_over_acp::zeo_terminals_call_allowed`, now tested
  (setting off; Capabilities choice dropped). The header no longer says "no test".
- **`0195`–`0202`** amended: the catalog regenerated with the extractor fix below (35 ids that were
  never UI text gone, from all nine catalogs) and nine new strings translated in all eight
  languages.
- **`scripts/i18n-extract.py`**: a test module behind further attributes is cut (remote_server's
  `tcp.rs` has a multi-line `#[expect(..., reason = ...)]` between `#[cfg(test)]` and `mod`), and
  `reason =`, `expect_err(` and `ensure!` lines are not text. Cases in `i18n_extract_test.py`.
- **Z4 of the 0.31.0 review**: `scripts/private-dir.sh` (`zp_private_dir`, sourced by `lib.sh` and
  the two Windows guest scripts) accepts a directory only when it is this user's alone, and makes
  new ones 0700. **Defaults moved**: `test.sh`'s `ZP_TEST_ROOT` is `~/.cache/zeo-test` (was
  `/var/tmp/zeo-test`), `release-windows.sh`'s `ZP_WINDOWS_DIR` / `ZEO_WIN_BUILD_CACHE` and the
  guest's `ZEO_WIN_CACHE` are under `~/.cache/zeo-win` (were `/var/tmp/zeo-win/...`). A run here
  starts from an empty target, and the guest inputs are downloaded again (checked by hash), unless
  the old directories are moved over or the variables set. `scripts/tests/private-dir.sh` in
  selftest (Red on the old defaults).
- Not done, by decision: dropping `REQUIRED_USE="kyomei? ( ai-jail )"` waits for the
  `ai_accounts` crate (Zeo next §6.70, batch 7): `jail_account.rs` and the page live in
  `agent_sandbox`, which only the `ai-jail` group builds.

## [0.34.0_p20261128] — 2026-11-28

Zeo `0.34.0`, on Zed snapshot `0f009536` (was `46375fbf`, 12 commits / 38 files later). The
series is 211: one patch added, two amended, 52 refreshed with offsets only, none dropped.
Full suite on bentoo-lab: 9648 passed, 29 skipped, 134 doctests; clippy only `0002`'s known
`claude_code_ide` findings; Windows build green (172 patches, the kyomei group excluded).

- **Rebase onto `0f009536`**: refresh.sh had no conflicts; every header byte-identical. `0124`
  inherits upstream #67528 (dev-container upload as the remote user) through the same call.
- **`0194`** amended: the Language picker is a tab stop (`.tab_index(0)`). Clicking Language or
  Interface bounced to General on a real desktop; Xvfb and gpui test windows do not reproduce
  it, so it has no unit test -- the header records the live debug-build proof. `0203`
  regenerated for its index line only.
- **`0219`** (new): the Claude Accounts (kyomei) settings page -- connect, renew, remove, the
  default account; 0218's block keeps the per-project choice and links to it.
- **New group `# @feature: kyomei`** (`@platform: linux`), right after `ai-jail`'s, holding
  `0218` (moved out of `ai-jail`) and `0219`. The ebuilds gain `+kyomei`, which pulls
  `app-crypt/kyomei` and requires `ai-jail`; `release_patches` ships it on Linux, not Windows.

## [0.33.0_p20261127] — 2026-11-28

Zeo `0.33.0`, same Zed snapshot `46375fbf`. The series is 210: one patch added, none
regenerated. Full suite on bentoo-lab: 9626 passed, 29 skipped; clippy clean on the touched crates.

- **`0218`** (`ai-jail` group, after `0217`; Linux only): a jail logs in with a kyomei account
  (Zeo next §6.65, first step of §6.70). New settings `agent_sandbox.account`,
  `agent_sandbox.projects[root].account` and `agent_sandbox.kyomei_path`; before each jailed
  start `kyomei deliver` writes an access-token-only credential into the project's `claude/`,
  and a failed delivery refuses the start (`cause=account`). The Agent Sandbox page gains a
  Claude account block with "Connect a new account…" (`kyomei add` in a workspace terminal).
  `settings_ui` now depends on `task`. Needs kyomei with the local keyring (2026-11-28) at run
  time only; no build dependency.

## [0.32.0_p20261127] — 2026-11-27

Zeo `0.32.0`, same Zed snapshot `46375fbf`. The series is 209: two patches added, none
regenerated.

- **`0216`** (`claude-agent-acp-plus` group, after `0214`): 0069's Lists name field joins the
  sidebar's `editing` key context, and 0082's minimized question bar counts form pages, not
  cards. Ships on Linux and Windows.
- **`0217`** (`ai-jail` group, after `0215`; Linux only): the fixes from the 2026-11-27 security
  review of 0.31.0 (hub `docs/assets/security-review-0.31.0-2026-11-27/`, Z1-Z3 and Z5-Z10). It
  adds `LaunchRecord::login_program` and the setting `agent_sandbox.ssh_agent`, and turns
  `agent_sandbox.ssh_agent_socket` into a refusal; the state root default moves to
  `~/.local/state/zeo/jail`. A minor version because of those two settings (`zeo/docs/RELEASING.md`).
  It pairs with `sys-apps/ai-jail-3.7.1-r2` (the fork's `fix/secret-scope`), but does not need
  it: the two fix different halves.

Gates: verify 209/209 (host); release selections apply (Linux 207 with both patches, Windows 172
with `0216` only); `i18n-check` 0; full `test.sh` 9611/9611 and clippy clean on the touched
crates on bentoo-lab (job `20261127-235042-b04460`, through the scratch `lab-overlay-0311`, the
builder image predating 0.31.0); Xvfb red/green of `0216` (hub
`docs/assets/zeo-0311-xvfb-2026-11-27/`). Not run: the Windows build, a live jail (login,
ssh-agent, Stop), `0217` on Xvfb. The strings-only rename of "0.31.1" to "0.32.0" in `0217` came
after the lab run.

## [0.31.0_p20261127] — 2026-11-27

Zeo `0.31.0` on Zed `46375fbf` (from `6ba65ce3`: 15 commits, `Cargo.lock` unchanged). The series
is 207. Gates, on the host (operator, 2026-11-27): verify 207/207, check-sync, release selections
applied (Linux 205, Windows 171), full `test.sh` 9601/9601, clippy `-D warnings` and rustfmt clean
on every touched crate, `i18n-check` 0; the Windows build compiled in the lab guest (PE checks
ok); a full `ebuild compile` of the scratch ebuild built the editor, `cli`, `zed-extension` and,
in its own run, a `remote-server` linking no X11 (the install phase needs root and was not run);
Xvfb proof in hub `docs/assets/zeo-0207-0215-xvfb-2026-11-27/`.

### Series

- Refreshed onto `46375fbf`: 103 patches rewritten, order unchanged. `0132` adapted to upstream's
  subagent retry: Stop stays while a retry waits (`is_live()`). Reviewed against the 15 commits:
  `0062` and `0190` keep their protection.
- New, `ai-jail` group, after `0206`: `0207` (a project's chosen vault secrets reach its jail as
  `--env` + `--secret NAME=hosts`, fail closed; needs ai-jail 3.7.1-r1's HTTPS injection), `0208`
  (the Secrets block on the Agent Sandbox page), `0209` (`agent::StopJailedAgent`, the kill switch
  from the palette), `0210` (a remote project's lock warns), `0211` (`host:PORT` entries,
  probe-gated, and `agent_sandbox.ssh_agent_socket`), `0213` (`0190`'s driver listing gives up
  after 5 s), `0215` (`zeo-terminals` in a jail's Capabilities).
- New, `claude-agent-acp-plus` group: `0212` after `0062` (a FIFO config no longer hangs the
  worktree screen), `0214` after `0205` (Share with Agent per terminal tab, and the
  `zeo-terminals` MCP server over MCP-over-ACP, `agent.zeo_terminals`).
- `0124`'s header: app-editors/zeo installs the server with `USE=remote-server`.

### Ebuild

- §6.60: `+remote-server` (its own cargo run, `/usr/libexec/zeo-remote-server`), `+extensions-cli`
  (`zeo-extension`), `+system-node` (`>=net-libs/nodejs-24[npm]`), `telemetry` (off: default.json's
  `diagnostics`/`metrics` false), `neovim? ( test )`; the browser extension is Chromium-only (no
  Firefox manifest, no `www-plugins/zeo-browser`); metadata updated.

## [0.30.0_p20261125] — 2026-11-26

Zeo `0.30.0` on the same Zed `6ba65ce3`: §6.52's remaining steps. The series is 197. Gates ran
on bentoo-lab at the operator's choice: full `test.sh` 9574/9574 (job `20261126-193913-27e0a1`,
under the series' previous name, same patches); `agent_ui` + `gpui` 2370/2370 with rustfmt and
clippy clean on the changed files; check-sync and verify under the new name in the release
commit; Xvfb proof in hub `docs/assets/zeo-6.52-fadeout-scroll-2026-11-26/`.

### Series

- New, in `claude-agent-acp-plus` after `0193`: `0204`. A card closed from Zeo's own controls
  fades out before it goes -- the `/btw` card's Close, a tasks-card row's dismiss and "Clear
  finished", and the whole tasks card when its last rows leave; at once under `reduce_motion`.
  The floating controls' "N new" label fades in. The question card is not faded out (operator,
  2026-11-26): its contents are gone when it closes.
- New, after `0204`: `0205`. The floating controls' four jumps scroll with a 200 ms ease-out and
  land on the same `scroll_to` as before; a jump longer than a viewport starts one viewport
  short. `gpui`'s `ListState` gains `pixel_offset_of`, `scroll_top_pixel_offset` and
  `scroll_to_pixel_offset`. `0205` was generated at its own place in the series: the voice patches
  after it change the lines around `ThreadView`'s constructor and `render`.

### Tooling

- `test.sh`: `gpui` joins `CRATES`, since `0205` is the first patch to touch it.

## [0.29.0_p20261125] — 2026-11-26

Zeo `0.29.0` on the same Zed `6ba65ce3`: §6.52's first step (`0193`) and the whole interface in
nine languages (`0194`-`0203`). The series is 195. Gates ran on bentoo-lab at the operator's
choice (2026-11-26), from a copy of this tree inside the warm mirror `/var/tmp/zp-0270`:

- `test.sh` 8970/8970 (27 skipped), `i18n-check` 0 (lab job `20261126-160753-87cc88`, under the
  series' previous name, same patches);
- clippy on zeo_i18n, settings, settings_content, settings_ui, ui, editor, command_palette and
  agent_ui: no warning;
- `check-sync.sh` under the new name: see the job recorded in the release commit;
- Xvfb proofs with a lab-built binary: the fades (hub `docs/assets/zeo-6.52-card-fades-2026-11-26/`)
  and the machine-translation mark (hub `docs/assets/zeo-0203-machine-translation-mark-2026-11-26/`).

### Series

- New, in `claude-agent-acp-plus` after `0189`: `0193`. The agent panel's cards fade in over
  150 ms, at once under `reduce_motion`; `dev: dump input latency histogram` reports frame
  durations.
- New, ungrouped after `0177`: `0194` (the Language page), `0195` (Zed's own strings through the
  catalog), `0196`-`0202` (Spanish, French, Italian, German, Russian, Japanese, Simplified
  Chinese) and `0203` (the picker marks a translation no native speaker has reviewed; the mark is
  a line in that language's `zeo.ftl`). Numbered after `0190` because 0.28.1 took it.
- `0057`, `0152` and `0178` regenerated: they carry `0194`'s lines as context (`settings_ui`
  depends on `zeo_i18n` from `0194` on, no longer from `0178`). No behaviour changes.

### Tooling

- New: `i18n-extract.py` (writes `zed-core.ftl` from the whole series, with its unit suite),
  `check-strings.sh` (new and vanished strings across a bump), and a `bump.sh` step that runs it.
- `i18n-check.py` reads `zed-core.ftl` ids by hash and checks each translation keeps its
  template's `%1`, `%2`...; `TRANSLATION_ONLY` exempts `0203`'s mark.

## [0.28.1_p20261125] — 2026-11-26

Zeo `0.28.1`, a security release on the same Zed `6ba65ce3`. It fixes the three findings of the
security audit of 2026-11-21 that reproduced (hub `docs/assets/security-fixes-2026-11-26/`). The
series is 184. Gates were run locally on 8 cores:

- `test.sh --doc` 8957/8957 and every doctest phase;
- clippy `--all-targets`, with no warning in the crates the batch touches;
- `verify.sh` 184/184 and `check-sync.sh` in sync;
- `ebuild prepare` offline: 182 applied, the two left out are the `test` group;
- `pkgcheck --cache=-git`: only the x32 dev profile's `NonsolvableDepsInDev` on
  `dev-util/claude-code`, which this batch does not touch.

### Series

- `0062` amended. The worktree screen asks git whether `config.worktree` counts
  (`--type=bool`). `extensions.worktreeConfig = 2`, `01`, `1k` or `-1` let a filter driver
  through.
- `0033` amended. A public ACP registry entry can no longer take a default agent's id. `0046`
  was regenerated for line offsets only.
- New, at the end of `ai-jail`: `0190`. A repository a jailed agent can write runs untrusted
  and with its own filter and diff drivers switched off. The jailed root's `.git` loses its
  drivers too. `agent_sandbox` gains `git` (and `worktree` for its tests) in `Cargo.lock`.

Zeo `0.28.0`: the series carried onto Zed `6ba65ce3` (2026-11-25, 54 commits past `c31063a0`)
with the translation patches `0177`-`0185` and the operator's asks of 2026-11-25, `0186`-`0189`.
The series is 183. Gates run locally on 32 cores, at the operator's choice: `test.sh --doc`
8942/8942 + 45 doctests, `i18n-check` 0, clippy `--all-targets` (only `claude_code_ide`'s known
lints), `verify.sh` 183/183, `check-sync.sh`, `ebuild prepare` offline (177 applied),
`pkgcheck --cache=-git`, and `osv-scanner` against the old lockfile (none new, two gone).
`selftest.sh` 114/119; the same five fail on `b3b4b36` (`status.sh`, `check-protocol.sh`
cases). Record: `/var/tmp/zp-bump1125-PROGRESS.md`.

### Series

- Rebase by cherry-pick (`refresh.sh` conflicted at `0020`). Conflicts in `0010`, `0020`,
  `0027`, `0049`, `0081`, `0127`, `0137`, `0177`; behaviour changes, each noted in its header:
  `0010` keeps its Shift gesture over upstream #66869 (the operator's decision), and applies it
  to the native profile picker; `0127` drops the offline AGS branch (upstream #67404 removed
  AMD GPU Services). `CRATES` 1455 -> 1472.
- `0025`: five new upstream literals rebranded (Bedrock, Windows PSEC errors); the PSEC peer
  "Zed" and `0172`'s two badge strings accepted in `rebrand/zed-literals.txt`.
- `0184` (devtools-panel, after `0063`) and `0185` (voice, after `0085`): their first
  compile, test and clippy were this rebase's.
- New, in `claude-agent-acp-plus` at its end: `0186` (the sidebar row's Stop asks first) and
  `0189` (Summarize Session). New, in `ai-jail` at its end: `0187` (a paused jail shows Resume
  only) and `0188` (the lock's modal under the lock; turning on asks and restarts).
- `0067` and `0175` name `sha2 0.10.9` in `Cargo.lock`: `6ba65ce3` brings `sha2 0.11.1` too,
  so a bare `"sha2"` no longer resolves. `test.sh` and the ebuild build `--offline` and cargo
  rewrote the line silently; the portable build's `--locked` refused it.
- `0177` gains a `build.rs` that lists every `locales/*/*.ftl` into `$OUT_DIR`; `catalog.rs`
  includes it, and `0178`-`0185` no longer edit `catalog.rs`. Their appends to one hand-kept
  list made every USE combination but the full one fail to apply: the Windows release, which
  has no `ai-jail`, stopped at `0184`. `scripts/i18n-check.py` reads the generated mode.
- The Xvfb proofs (hub `docs/assets/zeo-batch-0280-2026-11-25/`) found two bugs fixed before
  the gates: a double-lease panic in `0189`'s New Thread/Sub-thread, which the unit harness
  cannot reach, and `0188`'s switch firing three times per click.

### Tooling

- `release/windows/`: AMD GPU Services is no longer fetched, checked or shipped
  (`build-inputs.lock`, `build.ps1`, `release-windows.sh`'s artefact check).
- `rebrand/`: baselines updated for `6ba65ce3`.

## [0.27.0_p20261123] — 2026-11-24

Zeo `0.27.0_p20261123`: the operator's UI batch of 2026-11-23 (items 5, 6, 9, 10, 12, 15) on
the same Zed `c31063a0`, `0169`-`0176`. The series is 170. Gates on bentoo-lab (operator's
choice), project `zp-0270`: `test.sh --doc` 8859/8859 + 45 doctests, clippy `--all-targets`
on test.sh's crates (only `claude_code_ide`'s four known lints), `verify.sh` and
`check-sync.sh` after each registration with the prepared tree identical before and after
the reorder; `0176` after that run, with its suites (11/11). GUI proofs on Xvfb here with a
debug binary built on the lab: hub `docs/assets/zeo-batch-0270-2026-11-24`.

- **Added** `0169` (default group, after `0167`, on `0115`): the `/btw` answer has a Copy button.
- **Changed** `0170` (USE `ai-jail`, after `0168`, on `0057`): writable folders are chosen with
  the folder picker, never typed.
- **Added** `0171` (USE `ai-jail`, after `0170`, on `0141`): the jail page's restart notice has
  a Restart Agent button; `agent_sandbox::restart_request` carries the ask to every
  `ConversationView`, since `settings_ui` cannot reach the threads.
- **Added** `0172` (default group, after `0169`) and `0173` (USE `ai-jail`, after `0171`): the
  "Zeo" badge. Its two lists are kept by hand in `settings_ui/src/zeo_badge.rs`: **a patch that
  adds a setting to one of Zed's pages, or a page of its own, adds it there**; the guard test
  fails on a name the window no longer has. Split in two so USE `-ai-jail` keeps it green.
- **Changed** `0174` (USE `ai-jail`, after `0173`, on `0165`): the open lock opens a small
  modal (the project's switch and Advanced); `render_jail_status_button` gained `on_open`.
- **Added** `0175` (USE `ai-jail`, after `0174`, on `0168`): a hidden-host jail is named
  `desktop-xxxxxx` from a secret in `<data dir>/agent_sandbox/hostname.key` and the root,
  through ai-jail 3.5.0-r6's `--hostname`; an older ai-jail keeps `ai-sandbox`, so `RDEPEND`
  stays at `>=3.5.0-r5`. Adds `sha2` to `agent_sandbox` (one `Cargo.lock` line, no new crate).
- **Fixed** `0176` (default group, after `0172`, on `0169`): the `/btw` answer takes the
  thread's `text_ui` size; it inherited 1rem, 8/7 larger.

Tooling note: the batch ran its tests through a scratch lab overlay
(`run-test.sh` swapping `app-editors/zeo` in the builder image, which predates 0.26.0), not
committed. **`lab` jobs run in podman on bentoo-lab**: check `podman ps` before starting one
beside another session's; `docker` is not there and an absent command reads as an idle lab.

## [0.26.0_p20261123] — 2026-11-24

Zeo `0.26.0_p20261123`: the series carried onto Zed `c31063a0` (2026-11-23, 23 commits past
`f126950f`, record `/var/tmp/zp-bump1123-PROGRESS.md`), plus `0164`-`0168`. The series is 162.
Gates, local by the operator's choice (32 cores): `test.sh --doc` over the whole series,
clippy `--all-targets` on test.sh's crates (only `claude_code_ide`'s four known lints),
rustfmt on the batch's files, `verify.sh` 162/162, `check-sync.sh` in sync, `ebuild prepare`
offline; each new patch Red then Green.

- **Bump**: refresh conflicted at `0024` (upstream #67367 `trim_prefix`), so the series was
  cherry-picked onto the new baseline. Behaviour resolutions: `0011` and `0089` read the quota
  from `usage_meta`, which upstream's v1 handler now stores itself (no test covers the v2 path);
  `0034`/`0072` keep upstream's new `Idle` (only `EndTurn` is Completed on the card); `0001`'s
  tests follow zed#67291, which made the subagents and plan offers stable (dated note in its
  header); `0135` keeps its switch menu and renders upstream's Markdown descriptions. `CRATES`:
  `agent-client-protocol`/`-derive` 5.5.1, `-schema` 1.21.2.
- **Changed** `0025`: upstream's new "Zed has not sent them again." says Zeo.
- **Added** `0164` (default group, after `0156`, on `0072`): a row of Subagents Awaiting
  Permission opens the waiting subagent's thread.
- **Added** `0165` (USE `ai-jail`, after `0163`, on `0141`): Pause freezes the jail through its
  systemd scope and Resume goes on; Stop asks first.
- **Added** `0166` (default group, after `0164`, on `0072`): Stop Generation and Stop Subagent
  confirm in a modal.
- **Added** `0167` (default group, after `0166`, on `0029`/`0072`): archiving a thread with work
  running asks instead of refusing.
- **Added** `0168` (USE `ai-jail`, after `0165`, on `0161`): Hide the System Config, ai-jail's
  `--minimal-etc`; the ebuild's ai-jail `RDEPEND` moves to `>=3.5.0-r5`.
- **Tooling note**: reordering commits to the series' order (`order-todo.py`) can conflict, and a
  union resolution once dropped a closing brace in `0058` -- compile after every reorder, and
  compare the reordered tree with the pre-reorder backup tag. `test.sh` in series mode reads the
  patches of the main checkout, not of a bump worktree: fast-forward main before a series run.
- **Tooling fix** (`release/portable/build-in-container.sh`): cargo 1.100 moved a package's
  build output from `release/deps/` and `release/build/<package>-<hash>/` to
  `release/build/<package>/<hash>/`, so the whisper.cpp CMakeCache check and the licenses.md
  dep-info lookup found nothing and stopped zeo-bin 0.26.0's portable build. Both now look in
  either layout.
- **Tooling change** (`release/windows/build.ps1`): sccache is off in the Windows guest. gpui's
  rustc line passed Windows' 32 767-character limit and sccache 0.18 spawned rustc with the whole
  line (os error 206); cargo retries such a line through an @argfile on its own. The guest runs
  rustc 1.98.1, so cargo 1.100's layout is not the cause; what lengthened the line was not
  measured. Without the wrapper the Windows build compiled 0.26.0 from scratch in 22 minutes.

## [0.25.0_p20261122] — 2026-11-23

Zeo `0.25.0_p20261122`: 0.24.0 plus `0162` (the vault's first slice, hub
`docs/SECRETS-VAULT-PAGE.md`) and `0163` (Hide the Disks on by default). The series is 157.
Gates, on bentoo-lab: `test.sh --doc` 8817/8817 (27 skipped) + 45 doctests; clippy `-D warnings`
on agent_sandbox, settings_ui and settings_content clean; `verify.sh` 157/157; secret_vault's
live-keyring test against a throwaway `oo7-daemon` (azukari's lab image); the Secrets page on
Xvfb (hub `docs/assets/zeo-secrets-2026-11-23/`), which found and fixed a lost-input bug.

- **Added** `0162` (USE `ai-jail`, after `0161`): new crate `secret_vault` and a "Secrets"
  settings sub-page; `test.sh` gains `secret_vault`.
- **Added** `0163` (USE `ai-jail`, after `0162`): `agent_sandbox.overlay_system` defaults to
  true; the default is skipped on an ai-jail without `--overlay-system`, a project's own choice
  still refuses.
- **Tooling note**: a release-windows run reads the series when it starts, so an untested patch
  must stay out of the series directory while one runs (0.24.0's Windows build was restarted for
  that). `xvfb-proof.sh` cannot run on the lab: its images lack ImageMagick's `import`; the debug
  binary was built there and the proof ran here.

## [0.24.0_p20261122] — 2026-11-23

Zeo `0.24.0_p20261122`: 0.23.0 plus `0161`, the Zeo side of the hub's
`docs/HOST-VIEW-EXTRA-LAYER.md` §4.3 (step 2) for ai-jail 3.5.0-r4's `--syscall-view` (the
fork's `feat/syscall-view`). The series is 155. Gates, on bentoo-lab: `test.sh --doc`
8809/8809 (26 skipped) + 45 doctests; agent_sandbox + settings_ui + settings_content 389/389
with clippy `-D warnings` clean; `verify.sh` 155/155; Red seen for three of the new tests.

- **Added** `0161` (USE `ai-jail`, after `0160`): `supports_syscall_view` from `--help`;
  `HostLayer::syscall_view` passes `--syscall-view` under `mask_host`;
  `agent_sandbox.syscall_view` (off by default, per project), refused from an ai-jail without
  the option (`syscall_view_unsupported`); the page's "Hide the Kernel" switch. `RDEPEND` moves
  to `>=sys-apps/ai-jail-3.5.0-r4`.

## [0.23.0_p20261122] — 2026-11-23

Zeo `0.23.0_p20261122`: 0.22.1 plus `0160`, the Zeo side of the hub's
`docs/HOST-VIEW-EXTRA-LAYER.md` §4.4 for ai-jail 3.5.0-r3's identity layer and
`--overlay-system` (the fork's `feat/host-view-extra`). The series is 154. Gates, run on
bentoo-lab: `test.sh --doc` 8806/8806 (26 skipped) + 45 doctests; clippy `-D warnings` on
agent_sandbox, settings_ui and settings_content clean; `verify.sh` 154/154; `check-sync.sh` in
sync; Red seen for five of the new tests with the rules disabled.

- **Added** `0160` (USE `ai-jail`, after `0159`): `supports_overlay_system` from `--help`;
  `host_view::host_args_for` leaves `/proc/swaps` and the boot id to the identity layer under
  `mask_host`; `agent_sandbox.overlay_system` (off by default, per project) passes
  `--overlay-system` under `mask_host` and is refused from an ai-jail without it
  (`overlay_system_unsupported`); the page's "Hide the Disks" switch. `RDEPEND` moves to
  `>=sys-apps/ai-jail-3.5.0-r3`.
- **Tooling note** (not committed): the lab image's `::bentoo` predates zeo-0.22.1, so this round
  ran `test.sh` on the lab against a copy of `::bentoo` carrying this round's `app-editors/zeo`,
  selected with `PORTAGE_REPOSITORIES`. Clippy there needs `/usr/bin/cargo-clippy` with
  `CARGO_HOME` set to the Portage work dir's `cargo_home`: `cargo clippy` resolves the
  subcommand through `$CARGO_HOME/bin`'s rustup proxy, which then honours the tree's
  `rust-toolchain.toml` and tries to install 1.98.1.

## [0.22.1_p20261122] — 2026-11-23

Zeo `0.22.1_p20261122`: 0.22.0 plus `0159`, the part of the hub's `docs/HOST-VIEW-EXTRA-LAYER.md`
(§4.1) that needs no ai-jail change. Patch: a jail stops showing what 0.22.0's host view still let
through. The series is 153. Gates: agent_sandbox + agent_servers + settings_ui 693/693; `verify.sh`
153/153; `check-sync.sh` in sync; `ebuild … clean prepare` 151 applied; Red seen for the new test;
the masks run in the installed ai-jail 3.5.0-r2 with every common tool working.

- **Added** `0159` (USE `ai-jail`, after `0158`): the every-jail mask list grows from 6 paths to 22 --
  `/etc/crypttab` (world-readable, names the encrypted volumes), `/etc/portage`, swap, disk, NUMA,
  memory-block, interrupt, scheduler and pressure files, the boot id, `/usr/lib/modules`, `/usr/src`.

## [0.22.0_p20261122] — 2026-11-23

Zeo `0.22.0_p20261122`: the series on Zed `f126950f` (2026-11-22, 7 commits past `2f808b3c`) and the
operator's asks of 2026-11-22 evening. Minor: `0153`–`0158` add behaviour and change a default
(Hide the Host on). The series is 152. Gates, all local (32 cores, the operator's choice for this
session): full `test.sh --doc` 8796/8796 (26 skipped) + 45 doctests; `verify.sh` 152/152;
`check-sync.sh` in sync; `ebuild … clean prepare` offline 150 applied (`0050`/`0051` are USE `test`);
`selftest.sh` 118/118; clippy and `cargo fmt --check` clean in the touched crates; `osv-scanner` on
`Cargo.lock` unchanged from `2f808b3c`.

- **Bump** to Zed `f126950f`: `refresh.sh` 146/146 with no conflict; 21 patches moved only in
  offsets. #67336 (two clients on one remote server) shares no file with `0124`.
- **Added** `0153` (USE `claude-agent-acp-plus`, after `0151`, on `0107`): a backtick fence of three
  or more closes with as many; a backtick typed onto a just-closed fence grows its closing.
- **Added** `0154` (ungrouped, after `0124`): a Markdown `>` quote continues on a newline and on a
  multi-line paste; upstream's `test_markdown_indents` case 7 now expects the continuation.
- **Added** `0155` (after `0153`): Markdown files in the editor get the composer's look (`0107`,
  `0122`, `0153`) through the same functions; file-backed singleton buffers up to 1 MiB.
- **Added** `0156` (after `0155`): the tasks card's Open turns into Back while the task's thread is
  shown; the eye's preview sits on `panel_background`.
- **Added** `0157` (USE `ai-jail`, after `0152`): Restart Session on the jail's not-enabled notice.
- **Added** `0158` (after `0157`): `agent_sandbox.mask_host` defaults to true; Reserve CPUs and a new
  Hide the Host switch on the Agent Sandbox page, the lock-side toggle removed. The ebuild's
  RDEPEND moves to `sys-apps/ai-jail-3.5.0-r2` (`--mask-host`).
- `0125`, `0146`: two rustfmt findings fixed in place. `0052`, `0057`, `0058`, `0063`, `0067`,
  `0084`, `0085`, `0107`, `0141`: context only, regenerated.
- **Changed** `scripts/test.sh`: 14 crates the series patches join `CRATES`; `HOST_SKIP` passes two
  tests that fail here on unpatched upstream as `--skip`; the caller's arguments go first.
- **Changed** `rebrand/zed-literals.txt`: `0137`'s test-only `"Zed"` (the native agent's id).
- Xvfb proof: the hub's `docs/assets/zeo-asks-2026-11-23/`.

## [0.21.0_p20261121] — 2026-11-22

Zeo `0.21.0_p20261121`: MCP over ACP (§6.69 step 3), §6.13's `zeo-lsp` and a jail's capabilities
(§6.64 step 2) on the same Zed `2f808b3c`. Minor: `0148`–`0152` add settings and UI. The series is
146. Gates on bentoo-lab: full `test.sh` 8131/8132 (job `20261122-214747-03747b`; the one failure was
a wrong expectation in a new 0152 test, fixed), then agent_servers + agent_sandbox + settings_ui
688/688 (`…220003-335cd7`) and, after round 3, agent_servers 367/367 (`…222414-9584b9`); clippy
clean in the touched files; `verify.sh` 146/146.

- **Added** `0148` (USE `claude-agent-acp-plus`, after `0147`): context_server's `request_raw` (the
  result or the server's error object whole, cancel as `notifications/cancelled`) and
  `InitializeResponse.instructions`.
- **Added** `0149` (after `0148`): Zeo's MCP servers reach Claude Agent (Plus) over ACP. When the
  agent advertises `mcpCapabilities.acp` (Plus >= 0.40.0), each running stdio/http server is declared
  as `McpServer::Acp` and served through a new `mcp/message` handler; otherwise the entries stay as
  before. Setting `agent.mcp_servers_over_acp` (default on) with its Settings UI row.
- **Added** `0151` (after `0149`): `zeo-lsp`, five read-only language-server tools (diagnostics,
  definition, references, hover, document symbols) answered by Zeo. Setting `agent.zeo_lsp` with its
  row. Uses `open_buffer` + `register_buffer_with_language_servers`: `open_buffer_with_lsp` is
  test-support only, which a release build caught.
- **Added** `0150` (USE `ai-jail`, after `0146`): a jailed launch proxies no server by default.
- **Added** `0152` (after `0150`): a jail's capabilities, per project over a global default
  (`agent_sandbox.capabilities {mcp_servers, skills}`, `projects[<root>].capabilities`): only the chosen
  MCP servers reach a jail (none by default, `zeo-lsp` included); a secret-bearing server asks before it
  is turned on and is never handed over unproxied; the Capabilities block on the Agent Sandbox page;
  a one-time-per-thread "not enabled" notice with Open Capabilities (`OpenSettingsAt
  agent_sandbox#capabilities`).
- `0002`, `0052`, `0057`, `0058`, `0063`, `0066`, `0067`, `0141`, `0146`: context only, regenerated.
- **Changed** `scripts/test.sh`: `context_server` joins `CRATES`.
- Xvfb proof: the hub's `docs/assets/zeo-lane-z021-2026-11-22/`.

## [0.20.0_p20261121] — 2026-11-22

Zeo `0.20.0_p20261121`: step 4⁗ of the proposal (§6.62–§6.69) on the same Zed `2f808b3c`. Minor:
`0142`–`0147` add settings and UI. The series is 141. Gates on bentoo-lab: full `test.sh`
7980/7980 (job `20261122-181448-e10f8e`), then agent_sandbox + agent_servers 533/533 after the
last `0146` fix (job `…184642-c6db16`); clippy clean in the touched files; `verify.sh` 141/141.

- **Changed** `0134` (§6.66 ask 89): the pinned card's avatar stays put on expand (one row height,
  `PINNED_ROW_HEIGHT`).
- **Added** `0142` (USE `claude-agent-acp-plus`, after `0140`, §6.66 asks 91, 96): the pinned body
  fades in and grows over 150 ms (reduce motion honoured, collapse instant); the composer gets a
  vertical scrollbar while the draft overflows.
- **Added** `0143` (§6.67 asks 90, 93): card buttons per state; the step is maximized → minimized,
  no longer a ring; the tasks pill ends in Maximize.
- **Added** `0145` (§6.68 ask 92): a sidebar row counts running `_claude/tasks` tasks as background
  work, so a turn that ended with a task still running shows the spinner; Claude Agent (Plus) gets
  `IconName::AiClaude` instead of the Terminal fallback.
- **Added** `0147` (§6.69 step 2): Zeo's skills (`~/.agents/skills`, `<project>/.agents/skills`)
  reach Plus and the TUI adapter as manifest-less local plugins in `_meta.claudeCode.options`.
  `paths` moves to a normal dependency of agent_servers; `Cargo.lock` unchanged.
- **Added** `0144` (USE `ai-jail`, after `0141`, §6.62): the jail limits as steppers, one debounced
  write.
- **Added** `0146` (USE `ai-jail`, after `0144`, §6.63, §6.64 step 1, §6.69 jail half): `--mask` of
  the paths naming the machine in every jail; `agent_sandbox.mask_host` (off by default, probe-gated
  `--mask-host`, needs `sys-apps/ai-jail-3.5.0-r2`); opt-in disjoint CPU reservation
  (`agent_sandbox.limits.reserve_cpus`, `--cpus`); claude.ai connectors off in jails
  (`ENABLE_CLAUDEAI_MCP_SERVERS=false`, `agent_sandbox.claude_ai_connectors`); stdio MCP servers
  outside the jail's visible roots left out of `session/new` with a notice; the skills folders
  mapped read-only.
- `0051`, `0052`, `0057`, `0058`, `0063`, `0067`, `0141`: context only, regenerated.
- Xvfb proof: the hub's `docs/assets/zeo-lane-zeo-2026-11-22/`.

## [0.19.2_p20261121] — 2026-11-22

Zeo `0.19.2_p20261121`: a second fix to `0141` and the ai-jail group in every Linux release, on
the same Zed `2f808b3c`.

- **Changed** the series: the `ai-jail` group loses `# @default: off` and gains
  `# @platform: linux`, a new marker `release/portable/release-patches.sh` honours (second
  argument, default `linux`; `release-windows.sh` passes `windows`), so the portable builds ship
  0057 + 0141 and Windows does not -- ai-jail is Linux-only (operator, 2026-11-22). Test:
  `scripts/tests/release-patches-platform.sh` (Red seen), in `selftest.sh`.
- **Changed** `0141`: a start with the jail off records whether ai-jail is installed
  (`LaunchRecord::ai_jail_missing`, checked at launch); without it the thread's lock is disabled
  with a tooltip naming `sys-apps/ai-jail 3.5.0-r1`, and the settings switches cannot turn the jail
  on (they can still turn it off).

- **Fixed** `0141`: restarting the agent for the jail (the lock icon, §6.50) resumed the thread's
  session in a config directory that never held its transcript -- the jail's own since §6.54 --
  and failed with "Resource not found" (operator, 2026-11-22, a new project). `agent_ui`'s new
  `agent_jail_restart` copies `<config>/projects/<cwd>/<session>.jsonl` (and its sub-agent
  folder, never overwriting, 0700) from the running agent's config dir to the next one, then
  resumes only when the transcript is there; otherwise it starts a new session. `0058`, `0063`,
  `0067`: context only.
- Gates: full `test.sh` 7926/7926 on bentoo-lab; clippy clean on agent_sandbox, agent_ui,
  settings_ui; `selftest.sh` 118/118 (from a checkout inside the hub: from /var/tmp the status.sh
  and lab.sh cases fail for want of the hub, not of this change).

## [0.19.1_p20261121] — 2026-11-22

Zeo `0.19.1_p20261121`: a fix to `0141`, on the same Zed `2f808b3c`.

- **Fixed** `0141`: the login Zeo starts for a jailed agent runs on the host (the browser's OAuth
  callback cannot reach the jail) without `CLAUDE_CONFIG_DIR`, so the token went to `~/.claude` and
  the jailed agent kept answering "Authentication required" (operator, 2026-11-22, first project
  on 0.19.0). The launch record keeps the jail's config dir (`LaunchRecord::claude_config_dir`)
  and `agent_ui`'s new `agent_jail_login` points the login terminal at it. `0058`, `0063`, `0067`:
  context only. Gates on bentoo-lab: 2293/2293 over agent_sandbox, settings_ui, agent_ui,
  agent_servers; clippy clean.

## [0.19.0_p20261121] — 2026-11-21

Zeo `0.19.0_p20261121`: proposal §6.54 on the same Zed `2f808b3c`. Minor: `0141` adds settings and
UI. The series is 135. Heavy work on bentoo-lab (operator, 2026-11-21); GUI proof local. Gates:
full `test.sh` 7915/7915 on bentoo-lab, `verify.sh` and `check-sync` in sync, `ebuild prepare` with
and without USE `ai-jail`.

- **Added** `0141` (USE `ai-jail`, after `0057`, proposal §6.54): jail limits (`agent_sandbox.limits`,
  defaults 8G / 400 % / 4096, `0` turns one off, a disk quota alone brings the task cap), a
  `--state-root` per project (its own home, /tmp and Claude login), fail closed when ai-jail lacks
  `--memory`. Needs `sys-apps/ai-jail-3.5.0-r1`. Stage 2 in the same patch: a Stop button (thaws,
  then SIGTERM to the ai-jail process), a disk watchdog that freezes the jail's systemd scope past
  `disk_quota` (Paused banner with Resume / Stop; paused jails are thawed when their launch ends
  or Zeo quits), and on the Agent Sandbox page a Choose Folder… button, the four limits per
  project and the state folder with its login command; the generated command shows
  `--state-root` and the limits. Tests on bentoo-lab: 2290/2290 over agent_sandbox, settings_ui,
  agent_ui, agent_servers; clippy clean; Red seen for stage 1; Xvfb proof in the hub's
  `docs/assets/zeo-jail-limits-2026-11-22/`.
- **Changed** `scripts/test.sh`: `agent_sandbox` joins `CRATES` (0057's tests had never run there).
- **Changed** `.lab.toml`: the builder image for 0.18.0.

## [0.18.0_p20261121] — 2026-11-21

Zeo `0.18.0_p20261121`: the series on Zed `2f808b3c`, `0002`'s getDiagnostics, step 4‴'s fixes. Minor,
not patch: `0137`–`0140` change what Zeo shows. The series is 134. Built and tested locally, all
cores (operator, 2026-11-21).

- **Bump** to Zed `2f808b3c` (2026-11-21, six commits past `0a514d7e`): `bump.sh --apply` against a
  scratch overlay, refresh clean -- every patch's header and every added or removed line byte-identical,
  only context and offsets moved; no registry crate changed in `Cargo.lock`, so `CRATES` stands; rebrand:
  252 "Zed" literals, nothing new. Gates: `test.sh --doc` 6483/6483 (local, 32 cores, operator's call),
  `verify.sh` 130/130, `check-sync` in sync.
- **Changed** `0002`: `getDiagnostics` answers in the shape the CLI parses (`parseDiagnosticResult`,
  CLI 2.1.329) -- one compact JSON array, one entry per file -- with VS Code 2.1.328's `minSeverity` and
  clean files left out without `uri`. It used to send one flat text item per diagnostic, which the CLI's
  post-edit diagnostics read as no baseline at all. New `src/diagnostics.rs`, 6 tests; the crate's 58
  pass; reasoning in the header.
- **Changed** `0107` (proposal §6.56): the block look painted in AutoHeight too (row highlights with a
  left border, outside Full/Minimap), CommonMark fence rules, refresh on `BufferEdited`, no auto-close
  while text is marked, `element_hover` for code rows. The proposal's "last empty row dropped" did not
  reproduce (anchor at the end is `Anchor::Max`); a guard test stays.
- **Added** `0137` (§6.57): the default pin is Claude Agent (Plus)'s only, laid out with the check and
  the star by `menu_row_markers`; removed from the native agent's menus. A new patch, not an `0010`
  amendment: `0059`, `0073`, `0135` rewrote those files, so it only applies on top of them.
- **Added** `0138` (§6.51): the Agent Tasks panel lists only its project's tasks; Delete All Archived
  scoped; a record whose thread is gone is hidden (operator, 2026-11-21). Test fixtures give seeded
  sessions thread metadata (`adopt_orphan_sessions`).
- **Added** `0139` (§6.58): the collapsed terminal card is one row. **Added** `0140` (§6.59): "Open
  Recent File" on the Welcome page.
- `0002`, `0052`, `0058`, `0067`: context only, regenerated over `0137`/`0139`.
- **Changed** `scripts/test.sh`: `editor` joins `CRATES` -- `0107` patches it and no run had tested it
  with the series (1237 tests, all pass).
- Xvfb proof: the hub's `docs/assets/zeo-wave3-fixes-2026-11-21/`.

## [0.17.1_p20261120] — 2026-11-21 (tagged)

Zeo `0.17.1_p20261120`: `patches/zeo-0.17.0_p20261120` plus `0136`, copied forward to
`patches/zeo-0.17.1_p20261120`, not renamed; Zed `0a514d7ef59c` unchanged. Patch, not minor: 0136
removes a control that could not do anything. User-visible notes are in `zeo/CHANGELOG.md` under
0.17.1. The series is 130. Linux artefacts built locally (operator, 2026-11-21: all cores).

- **Added** `0136` (USE `claude-agent-acp-plus`, after `0135`): an on/off option that cannot
  change -- Thinking on a model that always thinks -- is left out of Agent Options, and with
  nothing else there the options button is gone. Gates: `test.sh` 6483/6483 (local, all cores,
  operator's call), clippy clean on Zeo's code, `verify.sh` 130/130, Xvfb proof in the hub's
  `docs/assets/zeo-0136-thinking-fixed-2026-11-21/`. Registered in the 0.17.1 ebuild.
- **Fixed** `release/windows/guest-lab.sh`: starting the lab guest no longer dies with "QEMU
  exited" while QEMU is still coming up. It checked for QEMU's pidfile right after launching
  `slot run`, before slot had reserved and QEMU had written it; with an empty `qemu.log` the
  window read as a dead QEMU, and the start was abandoned while QEMU came up and held the slot
  (the 0.17.0 Windows build, 2026-11-20). The launched pid goes to `launch.pid` -- one pid from
  reservation to guest, since slot execs QEMU -- and only its death is a failure.
  `ZEO_WIN_LAB_POLL` (default 10 s) sets the check interval. Test:
  `scripts/tests/guest-lab-start.sh`, in `selftest.sh` (117/117).

## [0.17.0_p20261120] — 2026-11-20 (tagged)

Zeo `0.17.0_p20261120`: the series on Zed `0a514d7ef59c` (2026-11-20, 8 commits past
`7279c76ef71d`). `patches/zeo-0.16.0_p20261119` is copied forward to
`patches/zeo-0.17.0_p20261120`, not renamed. Minor: 0135 changes what the composer row shows.
User-visible notes are in `zeo/CHANGELOG.md` under 0.17.0. The series is 129.

- **Carried by cherry-pick**: `refresh.sh` stopped at `0027`. Conflicts in `0027`, `0090`
  (upstream a65e743ad9's authentication status in the agent menu) and `0111` (the dock's
  `has_agent_panel`); compile fixes folded into `0034`, `0036`, `0057`, `0070` (a65e743ad9's
  `ClientContext.auth_status`). Every header kept byte for byte.
- **`0050`**: `test_odd_events_for_ignored_dirs` no longer requires the initial scan's
  `HeadChanged` -- upstream 87e6a02e's faster scan can finish before the test subscribes;
  it now checks that the scan found the repository. USE `test`.
- **Added** `0133` (Enter in a question card's field does not send the card), `0134` (the
  pinned message's avatar centred on its card), `0135` (composer options: effort on the
  right, the options button last, on/off options as switches in a menu that stays open).
  All three in the default agent group (USE `claude-agent-acp-plus`).
- **Lab**: `.lab.toml` pins builder image `20261120-579bb23b31ad`, built from a copy of
  ::gentoo minus its 2026-11-20 `rust-1.100.0` mask ("for mozilla testing").
- Gates: `test.sh` on bentoo-lab 6481/6481 (22 skipped); clippy `-p agent_ui -p project
  --tests` clean on Zeo's code; `verify.sh` 129/129; `check-sync.sh` in sync against a
  scratch overlay; Xvfb proof in the hub's `docs/assets/zeo-0134-0135-composer-2026-11-20/`.

## [0.16.0_p20261119] — 2026-11-20 (tagged)

Zeo `0.16.0_p20261119`: the series on Zed `7279c76ef71d` (2026-11-19, 48 commits past
`96362135`, Zed 1.31.0): `agent-client-protocol` 5.4.0 / schema 1.19.0, tree-sitter `cf5d3a63`,
wasmtime 48.0.9. `patches/zeo-0.15.0_p20261118` is copied forward to `patches/zeo-0.16.0_p20261119`,
not renamed. Minor, not `-r1`: `0131`'s removal takes away something 0.15.0 shipped. User-visible
notes are in `zeo/CHANGELOG.md` under 0.16.0. The series is 126.

### Removed

- `0131` (message times on the receipt transport: the Zed Agent and ACP v2): agent-side features
  are for Claude Agent (Plus) and the TUI adapter only (operator, 2026-11-19).
- `0086` (the composer row keeps the agent's option order): upstream `df1ba676` replaced the
  reversed row it undid with a fixed category order that already puts Mode left of Model
  (operator, 2026-11-20). Nothing later in the series carried its context; `0087`, which followed
  it, now follows `0083`.

  Both are dropped from `series` (the numbers stay retired, with the reason) and from the ebuild's
  `PATCHES+=()`, and their files leave the overlay's `files/`.

### Changed

- Carried by cherry-pick (`refresh.sh` stopped at `0049`): the 0.15.0 chain rebuilt with `git am`
  on `96362135` (`git am` refused `0103`, `0125` and `0126`; `patch`, as `eapply`, took them),
  picked onto the new baseline, conflicts resolved, compile fixes folded into their owning
  patches, every file regenerated with its header kept. Each patch whose code changed beyond
  context says what and why in a dated paragraph of its header: `0001`, `0007`, `0010`, `0027`,
  `0036`, `0037`, `0043`, `0046`, `0049`, `0051`, `0055`, `0057`, `0059`, `0063`, `0070`, `0071`,
  `0073`, `0098`. The ones that change behaviour:
  - `0010`/`0059`/`0073` on upstream `df1ba676`'s reorganised composer options: a thread-local
    `set_config_option_for_thread` (keeps upstream's new error toast) for every pick without
    Shift, including the new Agent Options submenus; every boolean surface -- toggle button,
    Agent Options entry, `ToggleFastMode` key -- is session-only; `plan_updates` stays out of the
    Agent Options menu as well as the row. Upstream's new
    `overflow_options_stay_editable_after_a_config_update` now asserts that no default is saved.
  - `0010`: the default-pin marker moved into `language_model_selector` (upstream `1043f4a8`
    moved the model picker there), re-exported by `agent_ui::set_as_default`.
  - `0049`: the switcher's pinned-row rule re-seated on upstream's `ThreadEntryWorkspace` switcher.
  - `0057`/`0046`: upstream `07278edd`'s `ResolvedAgentServerCommand` -- the jailed launch keeps
    the installation lease; the system-adapter launch holds none.
- Upstream's dead-code sweep removed APIs the series uses; restored by their first user:
  `Tooltip::new_element` (`0037`; `5a0e9521`), `AgentPanel::activate_retained_thread` (`0070`;
  `4e2c957a`), `test_support::stub_agent_connection` (`0071`; `4e2c957a`), `install_cli`'s
  `test-support` feature (`0098`; `925ee76e`).
- `rebrand/zed-literals.txt` accepts one literal: `0128`'s test assertion message "... as for
  Zed's own navigation" (operator, 2026-11-20).
- `.lab.toml` pins the builder image `20261120-f15ae43af473` (zeo-0.16.0_p20261119).

### Verification

- `cargo check --workspace --all-targets` clean; clippy on every touched crate: only `0002`'s
  known `claude_code_ide` warnings; rustfmt: no file the series touches regressed.
- verify 126/126; check-sync in sync with the release overlay commit, the changelog relation
  against `zeo/CHANGELOG.md`'s 0.16.0 section.
- `test.sh` on bentoo-lab (job `20261120-033447-d45931`, image `ab6b0db4`): nextest 6467/6467,
  22 skipped. Red probes (local, `agent_ui config_options`): the Shift rule and the ToDo filter.
- `ebuild prepare` as the user: 124 applied (USE=-test); `pkgcheck --cache=-git`: the known x32
  `NonsolvableDepsInDev` only.

## [0.15.0_p20261118] — 2026-11-19 (tagged)

Zeo `0.15.0_p20261118`: `patches/zeo-0.14.0_p20261118` becomes `patches/zeo-0.15.0_p20261118`,
same Zed `96362135`. Five patches added (`0128`–`0132`), and the 0.14.0 Windows work that had not
reached the overlay (`0025`'s 76 more strings, `0063`'s Edge lookup, zeo-patches `030af64`) ships
with them; user-visible notes are in `zeo/CHANGELOG.md` under 0.15.0. The series is 128.

### Added

- `0128`–`0132`, after `0126` (USE `claude-agent-acp-plus`): the five probable defects the
  upstream-native review found (hub `docs/UPSTREAM-NATIVE-REVIEW.md`, §9), each proved first by a
  test that failed on the series without it (bentoo-lab, 2026-11-19), each stacked on the patches
  it changes rather than folded into them:
  - `0128` -- `0026`'s floating Previous/Next stop at an answered question
    (`is_user_authored_scroll_target`, upstream #64007); its Copy is upstream's `CopyButton`.
  - `0129` -- a collapsed project's header counts `WaitingForAnswer` (`0030`, `0072`), as upstream
    counts a pending question since #66708.
  - `0130` -- History (`0015`) is scoped by the project group key: a linked worktree's archived
    thread is listed under its repository, a thread with no folder stays reachable.
  - `0131` -- message times (`0087`) on the receipt transport (the Zed Agent, ACP v2).
  - `0132` -- a `Waiting` subagent card (`0072`) embeds its pending permission and opens full
    screen at its latest entries.

  Registered in the ebuild's `PATCHES+=()` after `0126`, under the same USE flag.

### Changed

- `0025`: 76 more literals say Zeo (`030af64`; `rebrand/zed-literals.txt` 327 -> 251).
- `0063`: the isolated devtools window falls back to Edge on Windows (`030af64`).
- `0052`, `0058`, `0063`, `0067`: offsets only, regenerated on top of `0128`–`0132`.

## [0.14.0_p20261118] — 2026-11-18 (tagged)

Zeo `0.14.0_p20261118`: the series moves from Zed `f0fa51bb` to `96362135` (51 commits), and
`patches/zeo-0.13.0_p20261114` becomes `patches/zeo-0.14.0_p20261118`. The bump brings
`agent-client-protocol` 5.3.0 with schema 1.18 (#66979) and moves the `async-task` git dependency
from `zed-industries/async-task` to `smol-rs/async-task@41fd3359`; `CRATES`/`GIT_CRATES` were
regenerated with pycargoebuild. **The seven-day cooldown was waived for every dependency of this
bump by the operator on 2026-11-17** -- `agent-client-protocol` 5.3.0 and its schema 1.18.0 were
published on 2026-11-14. The series is 122.

`refresh.sh` conflicted, so the series was carried by cherry-pick onto the new baseline.

### Added

- `0126` is registered in the ebuild (USE `claude-agent-acp-plus`, after `0125`): the agent's
  questions go to the question card unless `agent.ask_questions_in_cards` is off (§6.43). It sat in
  the series unregistered since `167036a`; user-visible notes are in `zeo/CHANGELOG.md` under 0.14.0.

### Changed

- `0081`: ACP schema 1.18 folded the plan file into the markdown plan -- `PlanContent::File` is
  gone and upstream's `render_plan_body` returns `AnyElement`; the scrollbar wraps that element.
- `0118`: upstream now draws the plan disclosure for every plan; the header order stays title,
  Open Plan File, minimize, close.
- `0025` and `0124`: context only (an indentation change in the onboarding headline; a format-patch
  signature line dropped).
- The ebuild's `async-task` rewrite follows the move to `smol-rs` (no `.git` suffix upstream).
- `rebrand/`: 24 new upstream strings accepted -- 23 in the new Linux sandbox crate
  (`sandbox_linux`, #67062: `"zed sandbox: …"` / `"zed sandbox supervisor: …"` log and error lines,
  `"Zed closed the setup channel"`) and `snippet_provider`'s `"Hello ${1:Zed}"`.

### Fixed

- `check-sync.sh` reported a patch listed in the series as an overlay orphan at random (`0062` on
  2026-11-17): under `pipefail`, `printf … | grep -qxF` failed whenever `grep` matched and exited
  before `printf` finished writing (SIGPIPE). The series is now an associative set; 300 runs under
  load showed no false drift. `bump.sh` captures `check-sync.sh`'s output before matching it, for
  the same reason.

## [0.13.0_p20261114] — 2026-11-16 (tagged)

Zeo `0.13.0_p20261114`: `patches/zeo-0.12.0_p20261114` becomes `patches/zeo-0.13.0_p20261114`,
same Zed `f0fa51bb`. Ten patches added (`0117`–`0125`) and four amended (`0010`, `0057`, `0107`,
`0109`), from the Zeo next proposal (§6.37, §6.39–§6.42, §6.44–§6.50) and the remote server
`zeo-bin` carries; user-visible notes are in `zeo/CHANGELOG.md` under 0.13.0. The series is 121.

### Added

- `0117` (USE `claude-agent-acp-plus`, after `0116`): "Open Recent File" -- a picker of recently
  opened files with a table of its own (`ZeoRecentFilesDb`, 200 rows), and the File menu's
  "Open Recent Project…" / "Open Recent File…" pair (§6.37).
- `0118`–`0121` (USE `claude-agent-acp-plus`, after `0117`), the Zeo next proposal's asks of
  2026-11-16: the plan card's minimize before its close (`0118`, §6.41); Clear on a question of the
  question card (`0119`, §6.42); "Open Thread at This Task" only for a background subagent, on the
  tasks card and the Agent Tasks panel (`0120`, §6.47); BTW beside Steer on a queued message
  (`0121`, §6.45, on `0115`/`0116`).
- `0122` (USE `claude-agent-acp-plus`, after `0121`, on `0107`): text in quotation marks gets a
  coloured background in the composer and in a sent message, marks included -- `"…"`, `“…”`,
  `„…“`, `«…»`, `‹…›`, `「…」`, `『…』` and `‘…’` after a space; never inside code, across a blank
  line or for the ASCII apostrophe. A new editor key, `HighlightKey::ComposerQuotation` (§6.40,
  ask 64).
- `0123` (USE `claude-agent-acp-plus`, after `0122`, on `0048`/`0069`/`0106`): thread lists belong
  to a project or are global, as pins do -- the active project's lists first under "This Project",
  then "Global"; another project's hidden until it is active. "New List" makes a list of the active
  project, "New Global List" a global one; a header's menu gains "Make Global" and "Move to This
  Project"; "Move to List" offers only the thread's project's lists and the global ones. A domain
  of its own, `ThreadListScopeDb`; existing lists stay global (§6.49, ask 73).
- `0125` (USE `claude-agent-acp-plus`, after `0123`, on `0090`): tool, terminal and edit cards in
  three states -- collapsed (one line, cut with `…`), minimized (the whole command or title) and
  maximized (with the content) -- stepped by the card's chevron. A default per kind: new settings
  `agent.terminal_card_default`, `agent.edit_card_default`, `agent.tool_card_default`, on the
  Settings page; unset, each kind keeps its old look. The agent menu's "Terminals Minimized by
  Default" toggle (`0090`) becomes three submenus, Terminal/Tool/Edit Cards (§6.44, ask 68).
- `0124` (unconditional, after `0061`, on `0021`): a remote host with no Zeo server gets the one
  `zeo-bin` carries at `usr/libexec/zeo-remote-server`, uploaded over ssh or into a dev container
  instead of fetched from zed.dev; `ZEO_REMOTE_SERVER` points at another build. Built for x86-64-v3,
  offered to Linux x86-64 only; a source-built `zeo` carries none. `test.sh` gains crate `remote`.
  Written as `0117` on top of the 0.12.0 series and renumbered on the train, where `0117` was taken.

### Changed

- Four shipped patches amended in place, each with a paragraph added to its header: `0107` (a sent
  message keeps the block look, §6.39), `0109` (the pinned message's dark background is an inner
  area, not the whole card -- ask 70 corrects ask 54, §6.46), `0010` (the model picker's default
  pin stays beside the favourite star on hover, §6.48; and two `.clone()`s clippy 1.100's
  `redundant_clone` flags are dropped) and `0057` (a jail turned on or off since
  the agent started shows as pending, and a click restarts the agent, §6.50). The tree's commits
  were folded with `amend!` + `rebase --autosquash`; the series applied in order reproduces the
  tree byte for byte.

## [0.12.0_p20261114] — 2026-11-15 (tagged)

Zeo `0.12.0_p20261114`: `patches/zeo-0.11.0_p20261114` becomes `patches/zeo-0.12.0_p20261114`,
same Zed `f0fa51bb`. Eight patches from the Zeo next proposal (§6.8, §6.32, §6.33, §6.34, §6.36);
user-visible notes are in `zeo/CHANGELOG.md` under 0.12.0. §6.38 needed no patch: upstream's
Settings → AI → Agent Configuration already has "Expand Edit/Terminal Card". The series is 112.

### Added

- `0109` (USE `claude-agent-acp-plus`, after `0108`): the pinned user message scrolls with a
  visible scrollbar when expanded, shows its toggle only when the minimized line hides something,
  and sits on the panel's background (§6.32). On `0102` and `0108`.
- `0110` (USE `claude-agent-acp-plus`): a status bar button that opens upstream's remote projects
  modal (`projects::OpenRemote`), hidden by `status_bar.remote_projects_button` (§6.36).
- `0111` (USE `claude-agent-acp-plus`, after `0110`): the status bar's panel buttons follow
  `status_bar.panel_button_order`, set in the settings window (§6.36, no drag and drop).
- `0112` (USE `claude-agent-acp-plus`, on `0070`): a fork button on every finished turn opens a
  "with context" sub-thread cut at that turn (`_meta["_claude/forkAt"]`, plus 0.38.0) (§6.33).
- `0113` (USE `claude-agent-acp-plus`, after `0112`): "Rewind to Here" — `_claude/rewind`
  (plus 0.38.0) copies the kept turns into a new session opened as a sub-thread (§6.33).
- `0114` (USE `claude-agent-acp-plus`, after `0113`): the context ring opens a "Context Usage"
  card from `_claude/context/usage` (plus 0.38.0), and "View Report" opens the breakdown as
  Markdown with its preview (§6.34).
- `0115` (USE `claude-agent-acp-plus`, after `0114`): `/btw` asks `_claude/btw` (plus 0.38.0) at
  once, even during a turn; the answer shows in a dismissable card and stays out of the
  conversation (§6.8).
- `0116` (USE `claude-agent-acp-plus`, after `0115`): the queue's Steer for an ACP agent that
  advertises `_meta.steering.supported` — the message goes into the running turn through
  `_session/steering` (§6.8).

No `RDEPEND` move: every feature appears only when the agent advertises it, so an older adapter
leaves Zeo as it was.

### Tooling

- This file: the `0.8.0_p20261108` … `0.11.0_p20261114` cuts had been written as paragraphs
  inside `[Unreleased]`; each now has its own heading, as `status.sh` expects.

## [0.11.0_p20261114] — 2026-11-14 (untagged)

Zeo `0.11.0_p20261114`: the series moves to Zed `f0fa51bb` (2026-11-14; `agent-client-protocol`
5.2.0 with schema 1.17, Zed 1.30.0) as `patches/zeo-0.11.0_p20261114`. The `wave3` chain was
cherry-picked onto the new baseline; user-visible notes are in `zeo/CHANGELOG.md` under 0.11.0.
The series is 104.

### Added

- `0108` (USE `claude-agent-acp-plus`, after `0107`): the series' floating elements -- the pinned
  user message, the question card and its bar, the tasks card floating or docked, the navigation
  controls -- keep to `agent.max_content_width`'s centred column (proposal §6.30).

### Changed

- `0068`: adapted to the new base (its tags picker owns its width). `0079`, `0087`, `0098`:
  rustfmt fixups of drift carried from `f0d896f2`. `0052`, `0058`: their `Cargo.lock` lines name
  `indexmap 2.14.2`, the version the new base resolves -- the cherry-pick had kept 2.14.0, which
  only the `--locked` portable build refuses. The rest regenerated for offsets.

Next Zeo (planned 0.11.0), under `patches/zeo-0.10.3_p20261110` before the release renamed it:

### Added

- `0107` (USE `claude-agent-acp-plus`, after `0106`): code blocks and quotes in the composer get a
  block look, and a typed ``` closes itself (§6.12). The editor gains a per-type left border for
  row highlights (`Editor::set_row_highlight_left_border`, `LineHighlight.left_border`).

### Changed

- `0052`, `0057`, `0058`, `0063` and `0067` regenerated on top (`index` and `@@` lines; `0058` also
  one context line, the `mod` it adds now sits under `mod composer_blocks;`). Cut from
  `series-0107` in the prepared tree, byte-identical to the tested tree.

## [0.10.3_p20261110] — 2026-11-13 (untagged)

Zeo `0.10.3_p20261110`: `patches/zeo-0.10.2_p20261110` becomes `patches/zeo-0.10.3_p20261110`, same
Zed `f0d896f2`. One correction from the operator's session on 0.10.2; user-visible, recorded in
`zeo/CHANGELOG.md` under 0.10.3. The series is 102.

### Added

- `0106` (USE `claude-agent-acp-plus`, after `0105`): another project's pins stay out of its group.
  Every project pin leaves the groups, not only the active project's; the Pinned section still
  lists only the active project's.

### Changed

- `0063` regenerated on top (`index` and `@@` lines only). `0106` was cut from a branch in series
  order (`series-0106` in the prepared tree), whose final tree is byte-identical to the one the
  tests ran on.

## [0.10.2_p20261110] — 2026-11-13 (tagged)

Zeo `0.10.2_p20261110`: `patches/zeo-0.10.1_p20261110` becomes `patches/zeo-0.10.2_p20261110`, same
Zed `f0d896f2`. Two corrections from the operator's session on 0.10.1; user-visible, recorded in
`zeo/CHANGELOG.md` under 0.10.2. The series is 101.

### Added

- `0104` (USE `claude-agent-acp-plus`, after `0103`): the tasks card sits below the pinned user
  message. Whatever floats over the top of a conversation reports where it ends
  (`ThreadView::top_overlay_bottom`), and the card's free area starts there.
- `0105` (same group): the sub-thread entries of a message's menu are "Fork to a sub-thread" and
  "Open to a new sub-thread". Labels only.

### Changed

- `0052`, `0057`, `0058`, `0084`, `0063`, `0067` and `0085` regenerated on top (`index` and `@@`
  lines only). Both new patches were cut from a branch in series order, whose final tree is
  byte-identical to the one the tests ran on.

## [0.10.1_p20261110] — 2026-11-13 (untagged)

Zeo `0.10.1_p20261110`: `patches/zeo-0.10.0_p20261110` becomes `patches/zeo-0.10.1_p20261110`, same
Zed `f0d896f2`. One correction from the operator's first session on 0.10.0; user-visible, recorded
in `zeo/CHANGELOG.md` under 0.10.1.

### Changed

- `0103` carries the correction, with a "Fixed in Zeo 0.10.1" paragraph in its header: pinning is
  to the project by default, and the active project's pins have a Pinned section above the global
  one. Its patch file is now cut from a branch in series order, since its hunks reach lines that
  `0063` changes later in the series.
- `0063` regenerated on top: its devtools filter now lands inside `0103`'s loop over the two
  sections. `0002`, `0052`, `0057`, `0058`, `0084`, `0066`, `0067` and `0085` regenerated too
  (`index` and `@@` lines only). The tree the whole series produces is byte-identical to the one
  the tests ran on.

## [0.10.0_p20261110] — 2026-11-13 (tagged)

Zeo `0.10.0_p20261110`: `patches/zeo-0.9.1_p20261110` becomes `patches/zeo-0.10.0_p20261110`, same
Zed `f0d896f2`. Wave 3 of the Zeo next proposal (`docs/ZEO-NEXT-PROPOSAL.md` §6); user-visible,
recorded in `zeo/CHANGELOG.md` under 0.10.0. Seventeen patches added; the series is 99.

### Added

- USE `claude-agent-acp-plus`, after `0086`, in this order: `0087` message times and turn
  duration (§6.4), `0088` the tasks card clears a child's titlebar (§6.14), `0089` the quota
  rows refresh live (§6.16), `0090` terminals minimized by default (§6.17), `0092` the tasks
  card moves to the bottom (§6.19), `0093` pages in the Agent Tasks panel (§6.20), `0094` the
  card's eye previews the task (§6.22), `0095` the card's buttons and preview in the panel
  (§6.21), `0096` a thread description (§6.6), `0097` purpose tags (§6.2), `0099` the 5-hour arc
  (§6.26), `0100` a task's log in a tab of the panel (§6.1, §6.27), `0101` an ended shell's
  result line and a subagent row's latest entry (§6.1), `0102` the sent message pinned at the
  top (§6.3), `0103` pins per project (§6.5).
- Unconditional, in the rebrand group after `0047`: `0091` the About window's stage, packaged
  commit and links (§6.18), `0098` "Install CLI" only while `zeo` is not reachable (§6.25).
- `0096` and `0103` each keep their data in a database domain of their own rather than a step
  appended to `0048`'s migration list, which `0063` extends under USE `devtools-panel`.

### Changed

- `0052`, `0057`, `0058`, `0067`, `0084` and `0085` regenerated on top of `0087` (`index` and `@@`
  lines only); the other 76 are byte-identical.

### Fixed

- `release/portable/build-in-container.sh` exports `ZEO_UPSTREAM_COMMIT`, as the ebuild's
  `src_compile` does: without it a portable build's About window read `1.29.0+zeo` on the Zed
  row instead of the packaged commit (`0091`). Found by the smoke run of the 0.10.0 binary.

## [0.9.1_p20261110] — 2026-11-10 (untagged)

Zeo `0.9.1_p20261110`: `patches/zeo-0.9.1_p20261109` becomes `patches/zeo-0.9.1_p20261110`, Zed
`483b746b` → `f0d896f2` (4 upstream commits, 2026-11-09). Snapshot-only: Zeo stays 0.9.1, so no
`zeo/CHANGELOG.md` section. The seven-day release hold is waived by the operator for this bump
(`docs/ZEO-NEXT-PROPOSAL.md`, Status, 2026-11-10).

### Changed

- `agent-client-protocol` 5.0.0 → 5.1.0 (`-derive` 5.0.0 → 5.1.0, `-schema` 1.15.1 → 1.16.0,
  zed#66748), the step the previous bump stopped short of. Upstream needed no source change for
  it, and no patch did either: all 82 commits cherry-picked cleanly onto the new baseline.
- `0002`, `0035`, `0036`, `0039`, `0052`, `0057`, `0058`, `0066`, `0067`, `0072` regenerated
  (`index` and `@@` lines only); the other 72 are byte-identical.

## [0.9.1_p20261109] — 2026-11-10 (tagged)

Zeo `0.9.1_p20261109`: `patches/zeo-0.9.0_p20261109` becomes `patches/zeo-0.9.1_p20261109`, same
Zed `483b746b`. Three fixes from the operator's report; user-visible, recorded in
`zeo/CHANGELOG.md` under 0.9.1.

### Added

- `0086` (unconditional, in 0074-0083's group): the composer's config options keep the agent's
  order; Zed `483b746b` reversed the row.

### Changed

- `0080` and `0082` carry their fixes, each with a "Fixed in Zeo 0.9.1" paragraph in the header.
  `0052`, `0057`, `0058`, `0067`, `0083`, `0084` and `0085` regenerated on top (offsets only).

## [0.8.0_p20261108] — 2026-11-09 (untagged)

Zeo `0.8.0_p20261108`: the series carried from `zeo-0.8.0_p20261101` (Zed `a4b39c38`) to Zed
`d2a4fb6d`, 75 upstream commits, Zed 1.28.0 → 1.29.0. Snapshot-only, so no user-visible change
and no `zeo/CHANGELOG.md` section (`zeo/docs/RELEASING.md`). Untagged until it is cut.

### Changed

- Every patch rebuilt by cherry-pick onto the new baseline: 64 of 69 clean. `0026` re-authored
  on upstream's rewritten `render_thread_controls`: the floating overlay stays, upstream's new
  inline turn-end controls (`ThreadControlsPosition`, `agent_message_copy_index` and its test)
  are dropped, so the thread looks as it did. `0034` and `0036` conflicted on imports only.
- `agent-client-protocol` 3.6.0 → 5.0.0 (`-schema` 1.13.0 → 1.15.1): `schema::v1`/`v2` became
  `v1::schema`/`v2::schema` in about 26 patches; `Agent.builder()` is `Agent.v1()` in the tests
  of `0034`, `0036` and `0070`'s fork tests; response callbacks take `agent_client_protocol::Error`.
- `0058`: the new `ToolCallStatus::Paused` maps to `in_progress`, so zeo-browser's wire contract
  does not change. `0070`: `ErrorCode::RESOURCE_NOT_FOUND`, and its helper renamed
  `is_sub_thread_resource_not_found` (upstream now has a private `is_resource_not_found`).
- `0001`'s header records that `acp-beta` now also offers plan operations (zed#66345) to v1 agents.
- rustfmt debt paid in 40 files, per snapshot so each patch stays its own: `#[path]`-mounted test
  files are invisible to `cargo fmt`, which is why it reported 21. Includes `0011`'s import line
  (story 072) and the `0066` test lines that only `train/zeo-next` carried (story 073).
- `0057`: the `redundant_clone` clippy error is gone; the clone now exists only under `cfg(test)`.

### Tooling

- `scripts/rewrite-acp5-paths.py`: the ACP 5.0.0 path rewrite, `--check` a tree or `--chain` a
  series' snapshots. The 2026-09-28 equivalent lived in `/tmp` and was lost.
- `rebrand/zed-literals.txt`: one upstream settings description naming "Zed Agent" accepted.

## [0.8.0_p20261101] — 2026-11-03 (tagged)

Zeo 0.8.0 (story 073): the release train on the same Zed snapshot as 0.7.1 (`a4b39c38`), the
series carried from `zeo-0.7.1_p20261101` to `zeo-0.8.0_p20261101`. User-visible notes are in
`zeo/CHANGELOG.md` under 0.8.0.

### Added

- `0072` (USE `claude-agent-acp-plus`, story 064): Zed's own subagent surfaces cover ACP (RFD)
  subagents. Sixteen patches regenerated on top of it, among them `0002`, `0052`, `0057`,
  `0058`, `0063`, `0066` and `0067`.
- `0073` (USE `claude-agent-acp-plus`, after `0072`): Claude Agent (Plus)'s `plan_updates`
  option leaves the composer row and becomes a "ToDo" toggle in the agent panel's options
  menu. `0052`, `0057` and `0063` regenerated on top of it, offsets only.

### Changed

- `0066` reads the plugin's new layout, `.epico/` with `EPICO.md`, and falls back to
  `.epic/`/`EPIC.md` for a project not migrated yet; labels say "Epico". The parity contract
  now runs `epico-index.sh` 0.25.1: 72 rows of this workspace's `.epico/`, 0 mismatches.
- `0002` (USE `claude-code-ide`, story 066): the Claude Code IDE protocol aligned with what
  the CLI parses — the editor selection is pushed as it changes, "Mention Selection in Claude
  Code" is added, and closing a diff tab no longer reports a rejection.

### Tooling

- `release-portable.sh` names every artefact the way GitHub serves it: `~` becomes `.` in the
  `.deb` and `.rpm` file names before `SHA256SUMS` is written, so the downloaded set verifies
  with no rename (0.7.1 needed one). The `~` stays in the package metadata.

## [0.7.1_p20261101] — 2026-11-01 (tagged)

Zeo 0.7.1 (story 072): the series carried from Zed `a5c4ca8b` onto `a4b39c38` (1.28.0).
User-visible notes are in `zeo/CHANGELOG.md` under 0.7.1.

### Changed

- The series reached `a4b39c38` by cherry-pick: 67 patches, four real conflicts resolved
  keeping both sides (`0049`, `0005`, `0011`, `0028`). Compile fixes folded into their
  owning patches: `0014`/`0044` drop `checkpoint: None` (upstream #65989), `0015` clones the
  now-borrowed remote options, `0048` moves to `RemoteConnectionOptions::identity()` and keeps
  the container name in its persisted Docker key, `0049` uses upstream's
  `find_workspace_for_thread` helpers, `0052`'s lock entry names `nix 0.30.1`.
- Nine headers gain an `a4b39c38 review:` paragraph: `0001`, `0014`, `0017`, `0029`, `0034`,
  `0044`, `0045`, `0048`, `0056`.
- `0048`'s `project_key_stored_form_is_pinned` now pins the Docker key bytes too.

### Tooling

- The ebuild's "Cargo offline fetch workaround" hardcodes the commits of the
  `[patch.crates-io]` git entries it rewrites, and pycargoebuild never moves them: livekit
  and tree-sitter were stale and `crash-context` was missing. `ebuild prepare` still passed
  (a `sed` that matches nothing is no error); `test.sh`'s guard and cargo `--offline` caught
  it. `proofs/072-a4b3-bump/test_ebuild.py` now checks both — re-check that block on every
  bump that moves a `[patch.crates-io]` git crate.

## [0.7.0_p20261025] — 2026-10-28 (tagged)

A snapshot rebuild of Zeo 0.7.0 (story 061): the series carried from Zed `92447a17`
onto `a5c4ca8b` (1.27.0). Zeo's version stays 0.7.0 and `zeo/CHANGELOG.md` gains no
entry, because no fix changed what a user sees.

### Changed

- The series reached `a5c4ca8b` by cherry-pick, not `refresh.sh`: 67 patches, with ten
  conflicts resolved keeping both sides (`0007`, `0011`, `0031`, `0034`, `0036`, `0037`,
  `0057`, `0060`, `0070`), and `0036`'s config recorder re-seated on upstream's ordered
  `session/load` path. Compile fixes for gpui's OS-aware key APIs, the new
  `SessionMessage` entry and `accepts_subagent_updates` were folded into their owning
  patches.
- `0001`'s header records that `acp-beta` now also gates v1's `subagents` client
  capability, so every Zeo build advertises it; `0021`'s records that upstream's new
  credential-read gate does not reach the Zeo keychain arm. `0039`, `0057` and `0068`
  gained header notes from the same review. Every other header is byte-identical to
  `0.7.0_p20261021`'s.
- `rebrand/zed-literals.txt` accepts three new upstream "Zed" literals (two log lines in
  `acp/v1.rs`, one test row in `sidebar_lists_tests`).
- `scripts/proofs/` gains `061-a5c4-bump/test_ebuild.py` (the ebuild's `CRATES`,
  `GIT_CRATES` and `PATCHES` against the patched `Cargo.lock`) and `061-a5c4-proof/run.sh`
  (the Agent Tasks card on the new base).

### Removed

- `0064`: upstream `a5c4ca8b` ships wasmtime 48.0.7 and rustls 0.23.46 itself, which is
  what the patch existed to bump.

### Verification

- verify 67/67; check-sync in sync with the overlay; nextest 5781/5781, doctests 43,
  ignored 5/5, Plus e2e 6/6; selftest 109/109; Xvfb proof 8/8.
- `CRATES` and `GIT_CRATES` regenerated with pycargoebuild (oo7 from zed-industries'
  fork at `731c121`, lsp-types at `82d7fc66`); `ebuild prepare` offline and compile.
- osv-scanner reports 27 IDs over 33 pairs, down from 43 over 50, none new; cargo-audit
  nothing new; `pkgcheck` no new warning.
- `zeo-bin` was built by `release-portable.sh`, not `release-zeo-bin.sh`: the host path
  refused its binary for 85 AVX-512 functions from the znver5-built Rust standard library.
  The portable binary needs glibc ≤ 2.35, carries no compiler-generated AVX-512, and
  passed the 059 release smoke 26/26.
- Release `v0.7.0_p20261025` on `zeo-workspace/zeo` (9 assets) was downloaded back and
  checked against both `SHA256SUMS` files.

## [0.7.0_p20261021] — 2026-10-25 (tagged)

The release train (story 059) ships as Zeo 0.7.0 on Zed `92447a17`, the snapshot
`0.6.1_p20261021` already packaged. The train's series directory
`zeo-0.6.1_p20261021-r1` was renamed to the new `PF`; no patch was carried onto
another base.

### Added

- `0068`–`0071` join the series, each recorded in `zeo/CHANGELOG.md` 0.7.0:
  - `0068`, thread tags and the `#tag` filter, with no flag, right after `0065`
    (story 037);
  - `0069`, the thread Lists view, with no flag, right after `0068` (038);
  - `0070`, a sub-thread from a selection in an agent message, USE
    `claude-agent-acp-plus` (039);
  - `0071`, Send to Parent and sub-thread items in the tasks card and the Agent
    Tasks panel, USE `claude-agent-acp-plus`, right after `0070`; its task-history
    migration step 6 keeps a deleted sub-thread item deleted across restarts (040).
- `scripts/proofs/` gains the live-proof drivers of stories 037–040 and the release
  smoke driver `059-release-smoke/run.sh`, which checks one feature of each of
  `0068`–`0071` in an installed build.

### Changed

- The series reached Zed `92447a17` first as `0.6.1_p20261021`, through the bump of
  2026-10-21 (`4e2138e`, untagged, which has no section of its own); the train was
  raised onto it before `0070` and `0071` were authored.
- `0070`'s header now states its 89 tests (it said 87); `0071`'s states 115.
- The patches after `0068`–`0071` were regenerated in their context lines only,
  which is why twenty of them differ from 0.6.1's in the overlay.
- The never-published series directory `zeo-0.6.0_p20261017-r1`, read by no ebuild,
  was removed.

### Verification

- verify 68/68; check-sync in sync with the overlay; `test.sh` 5688 passed;
  selftest 109/109.
- The series applies under each of the four USE combinations the train tests.
- `ebuild prepare` as the user for zeo (default USE) and zeo-bin; `pkgcheck` reports
  no new error.
- osv-scanner reports nothing new against `0.6.1_p20261021` (50 = 50); CRATES equals
  the `Cargo.lock` registry set (1462).
- `zeo-bin` targets x86-64-v3 with glibc ≤ 2.35 and no AVX-512 function; the portable
  `.deb` and the tarball start in a Debian 12 container and in a VM without AVX-512.
- Release `v0.7.0_p20261021` on `zeo-workspace/zeo` was downloaded back and checked
  against `SHA256SUMS`.

## [0.6.0_p20261017] — 2026-10-19 (tagged)

The release train (story 058) ships as Zeo 0.6.0 on Zed `56934ec`, the snapshot
`0.5.1_p20261017` already packaged.

### Added

- `0063`, `0065`, `0066` and `0067` join the series, each recorded in
  `zeo/CHANGELOG.md` 0.6.0:
  - `0063`, the devtools panel, USE `devtools-panel`, which needs
    `browser-extension` (story 055);
  - `0065`, sidebar drag reorder, with no flag, right after `0049` (036);
  - `0066`, the Epic Stories panel, USE `epic`, which needs
    `claude-agent-acp-plus` (042);
  - `0067`, voice input, USE `voice`, which needs `claude-agent-acp-plus` and
    pulls in the new `app-accessibility/whisper-models` (044).
- `release/next/` held the candidate ebuild, the three flags' `metadata.xml`
  wording and `whisper-models` while the train ran; they are shipped now.

### Changed

- The train's series, built on `0.5.0_p20261016-r3`, was carried onto `56934ec`
  by cherry-pick in a tree prepared for `0.5.1_p20261017`; `0028`–`0030` are
  regenerated on top of `0065`.
- `0066`'s header now states its 186 tests and why it touches `crates/fs`.
- The ebuild's `CRATES` gains `whisper-rs@0.16.0` and `whisper-rs-sys@0.15.0`,
  with `Unlicense` conditional on USE `voice`.

### Verification

- verify 64/64; check-sync in sync with the overlay; `test.sh` 5290 passed;
  selftest 109/109.
- The series applies with `devtools-panel`, `epic` and `voice` each off and all on.
- `ebuild prepare` as the user for zeo (default USE and the host's), zeo-bin and
  whisper-models; `pkgcheck` shows only the existing `llvm-r1` deprecation and x32
  profile notes.
- osv-scanner reports nothing new against `0.5.1_p20261017`; CRATES equals the
  `Cargo.lock` registry set.
- `zeo-bin` has no AVX-512 outside dispatched functions; the portable `.deb` and
  `zeo-bin` start in a Debian 12 container and in a VM without AVX-512.
- Release `v0.6.0_p20261017` on `zeo-workspace/zeo` was downloaded back and
  checked against `SHA256SUMS`.

## [0.5.0_p20261014] — 2026-10-14 (tagged)

The release train (story 048) ships as Zeo 0.5.0 on Zed `c403bc6af`, the snapshot
`0.4.0_p20261014` already packaged.

### Added

- `0053`–`0062` join the series, each recorded in `zeo/CHANGELOG.md` 0.5.0:
  - `0053`, tasks panel polish (story 034);
  - `0054` and `0055`, the Run button and the conditional Decline (035);
  - `0056`, task output and logs (041);
  - `0057`, ai-jail settings, USE `ai-jail` (043);
  - `0058`, the browser extension, USE `browser-extension`, which needs `devtools-bridge` (045);
  - `0059`, session-scoped switches;
  - `0060`, the quota refresh on ring hover;
  - `0061`, `ZEO_THREAD` for zeo-systray (050);
  - `0062`, the worktree config screen.

  `0059`, `0060` and `0062` are pure Zed and ride `claude-agent-acp-plus` BY CHOICE.
- `release/next/` held the candidate ebuild while the train ran; it is shipped now.

### Changed

- The train's series, built on `93d745668`, was carried onto `c403bc6af` by
  cherry-pick:
  - the 49 shared patches come from `main`'s refreshed `0.4.0_p20261014`;
  - `0053`–`0062` were rebased, with one resolved conflict in `0058`, where upstream
    added `cancel_calls` beside `authorization_outcomes` in `connection.rs`'s test
    support;
  - one type rename was needed in `0057`'s `stdio_with`
    (`acp::SessionModeId` → `acp_v2::SessionConfigValueId`).
- `0057` and `0058` now add the action namespaces they register (`agent_sandbox`,
  `agent_memory`, `devtools_bridge`) to `zed::tests::test_action_namespaces`. The
  release gate's nextest run failed on it, 4413/4414. Each patch lists its own
  names in its own hunk, so `0058` still applies without `0057`.

### Verification

- verify 59/59; check-sync in sync with the overlay.
- nextest 4414/4414 (20 skipped).
- `ebuild prepare` run as user for zeo (default USE) and zeo-bin.
- `pkgcheck` shows only the existing `llvm-r1` deprecation.
- osv-scanner reports nothing new against `0.4.0_p20261012-r1`, and CRATES equals
  the `Cargo.lock` registry set.
- The portable `.deb` and `zeo-bin` start in a Debian 12 container and in a VM
  without AVX-512.
- A GUI check of the release build on Xvfb: hub
  `docs/assets/048-release-0.5.0_p20261014/`.
- Releases `v0.5.0_p20261014` and `zeo-browser-0.1.0` on `zeo-workspace/zeo` were
  downloaded back and checked against `SHA256SUMS`.

## [0.4.0_p20261014] — 2026-10-14 (untagged)

### Changed

- The series moves to Zed `c403bc6af` (8 commits past `36682547b`), which
  routes ACP v2 permission and elicitation requests through `agent_servers`,
  sharing v1's elicitation owners. `Cargo.lock` changes only between workspace
  crates; pycargoebuild reproduces CRATES and GIT_CRATES exactly.
- `refresh.sh` ran clean: 11 patches differ in context and offsets only, 38 are
  identical.
- verify 49/49, rebrand clean, check-sync in sync, selftest 101/101,
  check-protocol holds, nextest 4106/4106 (20 skipped), doctests 43/43,
  upstream-ignored tests 4/4; `ebuild prepare` and `compile` run as user. e2e:
  the Claude Agent (Plus) suite 6/6 on a subscription, `tool_call_with_permission`
  included; the native agent suite not run (API key only).

## [0.4.0_p20261013] — 2026-10-13 (untagged)

### Changed

- The series moves to Zed `36682547b` (16 commits past `26363aabd`), which
  routes ACP v2 configuration and usage updates through `agent_servers`.
  `Cargo.lock` changes only between workspace crates; pycargoebuild reproduces
  CRATES and GIT_CRATES exactly.
- `refresh.sh` stopped twice; both fixes kept each patch's shape:
  `0011` (+498/−2) reads the account quota inside the new
  `AcpThread::update_usage`, which both the v1 and v2 paths now call with
  `_meta` intact; `0045` (+1175/−10) re-adds `slash_command_in_code_block` to an
  import line upstream rewrapped. The other 25 changed files differ in context
  and offsets only.
- verify 49/49, rebrand clean, check-sync in sync, selftest 101/101,
  check-protocol holds, nextest 4101/4101 (20 skipped), doctests 43/43,
  upstream-ignored tests 4/4; `ebuild prepare` and `compile` run as user. e2e:
  the Claude Agent (Plus) suite 6/6 on a subscription; the native agent suite
  not run (API key only).

### Added

- `scripts/test.sh --e2e-subscription`: the Claude Agent (Plus) e2e suite billed
  to a Claude subscription. The token (`claude setup-token`) comes from
  `CLAUDE_CODE_OAUTH_TOKEN`, the keyring, or Zeo's `settings.json`; API keys are
  dropped from the environment so Claude Code cannot prefer them.

### Fixed

- `scripts/test.sh` run from a terminal: `remote_server`'s command tests start
  `bash -i`, which SIGTTOU stopped under a controlling terminal, so five of them
  timed out. The script now runs in a session of its own, forwarding Ctrl-C.

## [0.4.0_p20261012-r1] — 2026-10-13 (tagged)

### Changed

- The series moves to Zed `26363aabd` (seven commits past `f929b3f7c`, same UTC
  day, hence `-r1`), which moves session modes onto ACP schema v2
  (`SessionModeId` → `SessionConfigValueId`, `SessionMode` →
  `SessionConfigSelectOption`). `Cargo.lock` unchanged; pycargoebuild reproduces
  CRATES and GIT_CRATES exactly.
- `refresh.sh` stopped at `0010` (`mode_selector.rs` rewritten upstream), so the
  series was carried by cherry-pick from the old base onto the new one. Three
  patches changed content, each fixed inside the patch that owns the code:
  `0010` takes the v2 types and keeps upstream's new
  `cycling_modes_preserves_choice_order_and_wraps` with its default assertion
  inverted (cycling never persists, which is `0010`'s rule); `0007`'s
  manual-badge tests take the v2 types; `0036`'s test helpers take v2 ids, and
  upstream's new `AcpSessionModes` test initialiser gains the `on_change` field
  `0036` adds. The other 20 changed files differ in context and offsets only.
- verify 49/49, rebrand clean, check-sync in sync, selftest 101/101,
  check-protocol holds, nextest 4084 passed / 20 skipped, doctests and the
  upstream-ignored tests (e2e excluded) pass; `ebuild prepare` and `compile` run
  as user. e2e not run.

## [0.4.0_p20261010-r1] — 2026-10-11 (untagged)

### Changed

- The series moves to Zed `93d745668` (one commit past `96984225a`, same UTC day,
  hence `-r1`): `ui`'s `IconButton::hover_color` and `git_ui`'s commit-button
  colours, no file any patch touches. Refreshed from the 49 patches the overlay
  ships, all 49 byte-identical afterwards; `Cargo.lock` unchanged, pycargoebuild
  reproduces CRATES (1458) and GIT_CRATES (72) exactly. verify 49/49, rebrand
  clean, check-sync in sync, nextest 4068 passed / 20 skipped, doctests and the
  upstream-ignored tests (e2e excluded) pass.
- `0053` (story 034) is in `patches/zeo-0.4.0_p20261010/` but **not** in this
  series: the story is still in progress, so its line is commented out here and
  the ebuild does not apply it. Bringing it back means uncommenting it, refreshing
  and adding it to the ebuild's `PATCHES+=()`.

## [0.4.0_p20261010] — 2026-10-10 (untagged)

A new Zed snapshot, `96984225a`, and a new feature, so Zeo moves to 0.4.0. The
autoupdate had published `zeo-0.3.0_p20261010` on that snapshot with the 0.3.0
series, which fails `src_prepare` (`0001` rejected at 15/48); this cut replaces it.
`patches/zeo-0.3.0_p20261009/` stays as 0.3.0 shipped it; the series was first cut
as `0.4.0_p20261009` on `089abd691`, never published, and moved here (bump by
cherry-pick, 2 conflicts).

### Refreshed onto 96984225

- `0001`: upstream stopped forcing acp-beta "off" in the compaction and
  terminal-auth tests and no longer gates terminal auth on the flag, so the two
  test adaptations are gone; the flag itself stays (acp_thread's per-turn token
  count still reads it). The header says so.
- `0043`: its question-card test helper no longer enables acp-beta, as upstream's
  elicitation tests stopped doing (the import it used was removed upstream).
- `0051`: `test_cancellation`'s Stop assertion follows upstream's `acp` ->
  `acp_v2` rename.
- Every other patch moves in context only. New upstream string "Zed AI"
  (edit-prediction menu) triaged as their service in `zeo/docs/STRINGS.md`;
  `rebrand/` baselines updated.

### Added

- `0052` (`USE=devtools-bridge`, default on, its own group after `claude-code-ide`
  and before `test`): the devtools bridge — crate `devtools_bridge` (unix socket,
  NDJSON protocol, listener, setting, wiring), `MentionUri::DomElement`, and
  `agent_ui::devtools_delivery`. It needs `claude-agent-acp-plus` (0040's router,
  0045's new thread), which the ebuild's `REQUIRED_USE` ties to it, and not
  `claude-code-ide`. `0050`/`0051` apply on top of it unchanged, with or without
  it. Story 033; the browser end is the `zeo-devtools` repository. Zeo 0.4.0
  records it.

### Changed

- `0049` and `0029` gain pinned-row tests from story 032 v4, each in the patch it
  needs; tests only, no behaviour change and nothing Zeo's changelog records. Each
  header gains one line naming them.
  - `0049`: `sidebar_pinned_markdown_tests.rs`, 4 tests, a child module of
    `sidebar_pinned_tests.rs` -- "Open Thread as Markdown" on a pinned row whose
    project is open only in another window opens here for a native thread, and is
    not offered for a non-native one.
  - `0029`: `sidebar_pinned_background_tests.rs`, 3 tests -- Background ->
    Completed marks a pinned row that is not the active thread, and the Pinned
    header. Its `mod background;` line rides `0029`, not `0049`, because the tests
    need the Background status; `0049` still builds without `0029`.
- `scripts/xvfb-proof.sh` accepts `{"rclick": [x, y]}` (xdotool button 3), for
  context menus; `selftest.sh` covers it. `scripts/proofs/032-pinned-section/run-ui.sh`
  proves pins made through the UI on the release build (story 032, task 11.1).

## [0.3.0_p20261009] — 2026-10-09 (untagged)

Same Zed snapshot as 0.2.3 (`089abd691`); a new feature, so Zeo moves to 0.3.0.
`patches/zeo-0.2.3_p20261009/` stays as 0.2.3 shipped it.

### Added

- `0048` (ungrouped, unconditional): thread organization gets a store of its own,
  `ThreadOrganizationDb` -- a sqlez domain beside upstream's, with an append-only
  migration list, so an upstream step can never collide with it. No UI; it is what
  `0049` and the later organization stories read and write. Written on
  `zeo-0.2.1_p20261008` for story 031, forward-ported here (story 032).
- `0049` (ungrouped, unconditional, right after `0048`): the threads sidebar's
  Pinned section, `crates/sidebar/src/pinned_section.rs` and 36 tests in
  `sidebar_pinned_tests.rs`, plus `shift-p` in the three default keymaps. Zeo
  0.3.0 records it.
- `scripts/proofs/032-pinned-section/run.sh`: the section's live proof, driven
  off-desktop on `xvfb-proof.sh`.

### Changed

- `0025`: `prevent_root_execution` names Zeo ("Running Zeo as root or via sudo is
  unsupported"); `ZED_ALLOW_ROOT` keeps its name. The header gains the reasoning,
  the rest of it byte-identical.
- `0029`: its first `sidebar.rs` hunk follows the status check into
  `apply_live_row_state`, where `0049` moved it -- re-indented, the same change.
- `0010`, `0027`, `0028`, `0030`, `0035`, `0036`, `0037`, `0039`, `0040`, `0043`,
  `0044`, `0045` move in context only: generated on top of `0049`.

## [0.2.3_p20261009] — 2026-10-09 (untagged)

### Changed

- `0043`: a swallowed Enter is explained in the composer while the question is
  pending; the blocking rule is unchanged. User-visible, so Zeo moves to 0.2.3.
- `0025`: "zed is already running" reads the channel's display name, and
  onboarding's "unlock all Zed's features" says Zeo.

### Added

- The medium- and low-priority tests of the 2026-10-09 audit, in the patch each
  guards: `0002` (folderless withdrawal, frame loop, JSON-RPC validation, the
  terminal environment as one helper), `0008`, `0010`, `0011`, `0013`, `0015`,
  `0018` (the drop handler itself), `0022`, `0023`, `0025`, `0026`, `0029`, `0030`
  (the sidebar status as a truth table), `0031`, `0036` (restore through
  session/resume), `0037`/`0024`, `0038` (type and id capped), `0040`, `0042`
  (the delete race, in memory and on disk), `0043` (every default keymap), `0047`.
  Each was run with the line it guards reverted; two that still passed were
  strengthened until they failed.
- `scripts/test.sh <PF> [--from-tree] [--doc] [--ignored] [--e2e]`: the suite
  the release ships, versioned -- the series applied (or the prepared tree as it
  stands), the ebuild's offline rewrite, nextest run with rustup's toolchain for
  wasm32-wasip2, doctests, the ignored tests minus e2e, and the e2e suites with a
  key from the session keyring.
- `check-rebrand.sh` also tracks lowercase "zed" in prose (`rebrand/zed-prose.txt`):
  "zed is already running" was the miss that showed the gap.

### Changed (tooling)

- `0039`: the duplicate dock-fallback test is removed (it lives in `0039` because
  that patch is the last to touch the file).
- `0016`, `0017`, `0027`, `0032`, `0034`, `0035`, `0041`, `0044`, `0045` move in
  context only.

## [0.2.2_p20261009] — 2026-10-09 (untagged)

### Fixed

- `0042`: one task-history row this build cannot read (a status a newer Zeo
  wrote) no longer makes the whole history Unavailable — which also dropped
  every write for the session. The row is skipped with a warning naming it.
  User-visible, so Zeo moves to 0.2.2.
- `0001`: the two upstream tests adapted in `-r1` proved nothing — a debug
  build counts as staff, so the flag was on without the patch. They keep
  upstream's "off" override again and assert ON, which only `0001` makes true.

### Added

- `0050` (USE=test): three upstream git tests, `#[ignore]`d and rotted, revived —
  `test_git_status_postprocessing`, `test_ignored_dirs_events`,
  `test_odd_events_for_ignored_dirs`. 20/20 under `--stress-count 20`.
- `0051` (USE=test): the e2e suites made runnable on Linux, and run against
  Claude Agent (Plus) as well as the native agent — 16/16 with a real key.
  The ebuild applies `0050`/`0051` only under USE=test and requires the
  default adapter flags with it, since both are generated on top of them.
- Tests pinning what a bump could break silently, each verified to fail with
  its guard reverted: `0002` lock-file permissions and wrong-token handshake;
  `0021` Zeo's channel identity (`poll_for_updates() == false`) and Wasm API
  range; `0017` the status-less compaction frame; `0027` the card predicate;
  `0034` task-aware thread retention; `0037` batch entry sync; `0043` a URL
  elicitation blocking Enter (pinned on purpose) and `0005`'s Shift-Enter.
- `scripts/check-rebrand.sh`, run by `bump.sh` after verify: a new literal naming
  Zed's identity fails, a new `"…Zed…"` string is reported for triage, against
  the baselines in `rebrand/`.

### Changed

- `0010`, `0029`, `0031`, `0035`, `0036`, `0038`, `0040`, `0041`, `0044`,
  `0045` move in context only.

## [0.2.1_p20261009-r1] — 2026-10-09 (untagged)

### Fixed

- `0033`: `AgentRegistryStore::init_global` never ran its own first registry
  fetch, because the store's list always holds Zeo's two built-ins and the guard
  was `is_empty()`. Now it fetches when the list holds nothing else. Invisible in
  a running Zeo (default.json's registry agents trigger `refresh_if_stale`
  anyway); caught by the three `registry_refresh_*` integration tests.
- Seven upstream tests the series had left failing now describe the patched
  behaviour, in the patch that changes it: `0001` (acp-beta cannot be switched
  off: `test_compact_prompt_routes_to_manual_compaction`,
  `connection_routes_terminal_auth_without_acp_beta`), `0033` (the three
  `registry_refresh_*`, `test_remote_external_agent_server`) and `0035`
  (`test_action_namespaces`). `cargo test` over the 30 crates the series
  touches: 3899 passed, 17 ignored (all upstream `#[ignore]`), 2 failed — the
  flaky `test_multi_workspace_session_restore`, which passes alone, and
  `test_extension_store_with_test_extension`, which fails without the series
  too.

### Changed

- `0010`, `0034`, `0036`, `0040` and `0046` move in context only.

## [0.2.1_p20261009] — 2026-10-09 (untagged)

### Changed

- Refreshed onto Zed `089abd691` (20 commits past `20aff3132`).
  `agent-client-protocol` goes 3.1.0 -> 3.2.0; the schema stays at 1.10.2, and
  `0017`'s header now names 3.2.0.
- Upstream `1c9dd3e70` moved every session and tool call ID in shared agent state
  -- `AgentConnection`, `AcpThread`, the thread metadata store -- from schema v1 to
  v2. The series follows it: every `SessionId` and `ToolCallId` the patches keep in
  that state is now `acp_v2`, in `0024`, `0034`-`0042`, `0044` and `0045`. That
  includes `AgentConnection::stop_task`/`background_task` and
  `AgentTask::tool_call_id`. Only values put on the wire -- a
  `SetSessionModeRequest`, a test agent's `NewSessionResponse` or
  `SessionNotification`, `0029`'s sidebar test updates -- stay v1, converted
  explicitly as upstream does. Both versions serialize to the same JSON string, so
  the `acp_thread_config` records `0036` already wrote still read back.

### Fixed

- `0028` applies again: upstream's sidebar background became
  `color.background.blend(color.panel_background)`; only that context line moved.
- `0034` and `0036` apply again: upstream retyped `AcpConnection`'s session maps
  and `register_session`, and made `new_session` wait for registration before
  answering. `0036` now starts the config recorder inside that registration.

## [0.2.1_p20261008] — 2026-10-08 (tagged)

### Added

- `0047` (the About window names Zeo's version), **ungrouped**, placed after `0032`
  with the rebrand patches; see Zeo 0.2.1. The series is now 44 patches.
- `release-portable.sh` reads `ZP_PORTABLE_JOBS=<n>`, which gives the build
  container `--cpus n` and `CARGO_BUILD_JOBS=n`. Unset, the build still takes every
  host core; `taskset` on the docker client cannot do this, because its affinity
  does not reach the container.

### Changed

- The series directory was moved from `zeo-0.2.0_p20261008` with `git mv`, the
  step `zeo/docs/RELEASING.md` prescribes for cutting a version.

## [0.2.0_p20261008] — 2026-10-08 (untagged)

The directory was renamed to `zeo-0.2.1_p20261008` the same day.

### Changed

- Refreshed onto Zed `20aff3132`: all 43 patches applied without a conflict, 23 of
  them moved by offset or context only.

### Fixed

- `0017` compiles again: upstream's new compaction module made
  `ContextCompaction`'s summary a `MessageContent` and added `meta`, so both
  constructors the patch adds now build `MessageContent::default()` and
  `meta: None`. Its header now names `agent-client-protocol` 3.1.0 with schema
  1.10.2.

## [0.2.0_p20261007] — 2026-10-07 (untagged)

### Changed

- The series directory was moved from `zeo-0.1.1_p20261007-r1`; Zeo's version
  moved to 0.2.0.
- `0025` takes the application menu and the About window's title from
  `display_name()`, and treats `"Zed"` as the menu's old name so existing keymaps
  keep working; `0002` writes the release channel's display name as the lock
  file's `ideName` (`serverInfo.name` stays `"zed"`). See Zeo 0.2.0.

### Fixed

- `xvfb-proof.sh` gives its private session bus a configuration with no
  `<servicedir>`. With the stock one, Zeo's first keyring call started a `kwalletd`
  whose password dialog took every typed step of a proof.

## [0.1.1_p20261007-r1] — 2026-10-07 (untagged)

The directory was renamed to `zeo-0.2.0_p20261007` the same day.

### Changed

- Refreshed onto Zed `cb73ee1d4`. `0026`, `0027`, `0034` and `0045` conflicted on
  context only. Six patches stopped compiling in code they add, against upstream's
  ACP v1 → v2 migration, and were ported: `0027` (`acp_v2::ElicitationMode`), the
  test connections of `0034`, `0035`, `0037` and `0038` (v2 `AuthMethod`), and
  `0030`'s sidebar test.
- `0026` does **not** adopt upstream's new rule that an accepted form-elicitation
  answer is a user-authored scroll target: that is a behaviour change, left for a
  decision rather than slipped into a rebase.
- Known test failures on the applied tree are listed in commit `2d57151`; none is
  new (two `*_without_acp_beta` tests and `test_action_namespaces` are series
  expectations, three `agent_registry_store` tests fail only with `0033`).

### Fixed

- `xvfb-proof.sh`, story 021's audit advisories: an unknown key now fails the step
  instead of passing because `xdotool` exits 0; each part of a combination and any
  non-ASCII character is sent as a keysym; a Zeo that dies mid-run fails the next
  step instead of yielding empty captures; Zeo runs under `dbus-run-session` with a
  private runtime directory, so it can no longer reach `zeo-systray`'s socket; and
  process cleanup signals only the members of its own run.

## [0.1.1_p20261007] — 2026-10-07 (untagged)

The overlay's autoupdate moved the ebuild from `0.1.1_p20261006` to this version
with no series recorded here; the `-r1` refresh above replaced it the same day.

## [0.1.1_p20261006] — 2026-10-06 (untagged)

### Added

All six landed in this directory after the refresh, while `0.1.1_p20261006` and then
`0.1.1_p20261007` were packaged; Zeo's changelog records them under 0.2.0, the
version cut on 2026-10-07.

- `0041`, the tasks card's progress and "Open at Task", under
  `claude-agent-acp-plus` by dependency (story 023); see Zeo 0.2.0.
- `0042`, deleting archived records from the Agent Tasks panel, under
  `claude-agent-acp-plus` by dependency (story 025); see Zeo 0.2.0.
- `0043`, Enter does nothing in the composer while the agent's question is open,
  under `claude-agent-acp-plus` by choice (story 017). It has **no entry** in
  `zeo/CHANGELOG.md`.
- `0044`, the composer's sent-message history, under `claude-agent-acp-plus` by
  choice (story 018); see Zeo 0.2.0.
- `0045`, a slash command in a code block opens a new thread, under
  `claude-agent-acp-plus` by choice (story 020); see Zeo 0.2.0.
- `0046`, the default agents prefer the system adapter, **ungrouped** after
  `0033`, whose code it changes (story 019); see Zeo 0.2.0.

### Changed

- Refreshed onto Zed `ba8159b4d`. `0036` was rebased onto upstream's sequential
  defaults loop, which it now keeps as written, changing only where each value
  comes from. `0029`'s and `0034`'s blocks applied with fuzz 2 into the wrong arm
  and were moved back into the `SessionInfoUpdate` arm. `0034`, `0035` and `0037`
  build the v2 `PromptCapabilities` in their test helpers.

### Removed

- `0009` (adopt the agent's config-option response when applying defaults) is
  retired: upstream `78a0da201` (#65233) ships the same fix, with tests. The number
  stays retired and the series says why.

### Fixed

- `0041` puts the card's progress on a line of its own (story 023).
- `0044` ends history browsing when an earlier message is resubmitted, and then
  when any operator message enters the thread (story 018).
- `0045` logs the session of the clicked message instead of the panel's root
  thread, which was wrong for a subagent's message (story 020).

## [0.1.1_p20261005-r1] — 2026-10-05 (untagged)

### Changed

- Refreshed onto Zed `a1b71072e`: `0002`, `0020`, `0035`, `0036` and `0039` moved
  in context only; the other 33 are byte-identical.

## [0.1.1_p20261005] — 2026-10-05 (untagged)

The first package under Zeo's own version (story 026). The series directory was
moved from `zeo-0.1.0_p20261005`.

### Added

- `scripts/check-changelog.sh`: a packaged `zeo-X.Y.Z_p…` needs a line starting
  `## [X.Y.Z] — ` in `zeo/CHANGELOG.md` (or `ZP_CHANGELOG`). `check-sync.sh` runs
  it, so `bump.sh` and the workspace's `status.sh` report a missing section as
  drift (story 026).
- `scripts/changelog-notes.sh <PF>` prints that section's body, which becomes the
  GitHub release body. `release-portable.sh`, `release-zeo-bin.sh` and
  `make-bin-release.sh` refuse, before building, a version without a section
  (story 026).
- `0040`, one router that opens a session in its project's window, under
  `claude-agent-acp-plus` by dependency, after `0035` and `0039` (story 024); see
  Zeo 0.2.0.

### Changed

- **What a maintainer does differently:** a version is cut by writing its section
  in `zeo/CHANGELOG.md` first, then `git mv patches/zeo-<old PF> patches/zeo-<new PF>`
  and `check-sync.sh`; the rules are in `zeo/docs/RELEASING.md`.

### Fixed

- A release script that cannot read the changelog now exits 2 naming that cause,
  instead of reporting a missing section; `selftest.sh` runs every filter it is
  given (story 027).
- The release scripts print their whole header as help, so the help can no longer
  fall behind it (story 028).

## [0.1.0_p20261005] — 2026-10-05 (untagged)

The directory was renamed to `zeo-0.1.1_p20261005` the same day.

### Changed

- Refreshed onto Zed `cac9d17a`. `0008` (upstream renamed `acp_v1` to `acp_v2`) and
  `0002` (`cli` gained `default-features = false`) stopped applying on context;
  both were fixed in a temporary source series and refreshed from it.

### Fixed

- The test code of `0008`, `0034`, `0035`, `0037` and `0038` was ported to ACP
  schema v2; production code was unaffected.

## [0.1.0_p20261004-r2] — 2026-10-05 (untagged)

### Added

- `scripts/xvfb-proof.sh` runs a step script against an isolated Zeo on a private
  `Xvfb` display, so a GUI proof needs neither the operator's desktop nor a consent
  dialog. It validates the whole script before starting, accepts `live-proof.py`'s
  step format, keeps only captures that decode at a sane size, and stops Zeo and
  `Xvfb` on every exit. `scripts/examples/xvfb-proof-smoke.json` is its smoke test
  and the README documents it (story 021).

### Changed

- `0039` refreshed for story 022's second round: a rename editor that vanishes
  cancels, and the panel docks at the bottom by default; see Zeo 0.1.1.

## [0.1.0_p20261004-r1] — 2026-10-05 (untagged)

### Added

- `0039`, one-line task labels and Rename, under `claude-agent-acp-plus` after
  `0035` (story 022); see Zeo 0.1.1.

## [0.1.0_p20261004] — 2026-10-05 (untagged)

### Changed

- Refreshed onto Zed `279fe070` with `bump.sh`: 9 patches changed in context only,
  27 identical.

## [0.1.0_p20261003-r7] — 2026-10-04 (untagged)

### Added

- `0035`, the Agent Tasks panel, under `claude-agent-acp-plus` by dependency, after
  `0038` (story 014); see Zeo 0.1.1.

## [0.1.0_p20261003-r6] — 2026-10-04 (untagged)

### Changed

- Packaging only: the ebuild requires `>=dev-util/claude-agent-acp-plus-0.24.0`,
  the first adapter release that sends the snapshot `0037` reads. The series is
  `-r5`'s, byte-identical.

## [0.1.0_p20261003-r5] — 2026-10-04 (untagged)

### Added

- `0037` (the tasks card) and `0038` (the card's notification to `zeo-systray`),
  under `claude-agent-acp-plus` after `0034` (story 013); see Zeo 0.1.1. They were
  written as `0033` and `0034` and renumbered because both numbers were taken by
  the time they were registered.

### Fixed

- `cargo fmt --check` failed on seven hunks from our own patches: `0008`, `0014`,
  `0026` and `0027`, plus the tests of `0037` and `0038`. Each body was regenerated
  formatted, header byte for byte, and copied into `-r2` … `-r5`, which share the
  overlay's `files/`. Formatting-only, so no revision bump.
- Story 013's second round added tests to `0037` and `0038`; test code only, so
  `-r5` kept its revision.

## [0.1.0_p20261003-r4] — 2026-10-04 (untagged)

### Added

- `0034`, the agent's task feed, under `claude-agent-acp-plus` by dependency
  (story 012); see Zeo 0.1.1.

### Fixed

- `0029`'s test helper (rustfmt) and `0034`'s test comparison (clippy
  `cmp_owned`); test code only. `0029` was refreshed in `-r2` and `-r3` too, since
  they share `files/`.

## [0.1.0_p20261003-r3] — 2026-10-04 (untagged)

### Added

- `0036`, a reopened thread keeps its configuration, under `claude-agent-acp-plus`
  by choice (story 015); see Zeo 0.1.1.

## [0.1.0_p20261003-r2] — 2026-10-03 (tagged)

### Added

- `0033`, the Claude adapters as default agents, **ungrouped**; see Zeo 0.1.1.
- `scripts/release-portable.sh` and `release/portable/`: the series built inside a
  Debian 12 container (glibc 2.36, `x86-64-v3`, every input pinned by digest or
  sha256) and packaged as the `zeo-bin` tarball, a plain tarball, `.deb`, `.rpm`
  (nfpm), AppImage and Flatpak. It never uploads. Running it end to end found and
  fixed: clang instead of GCC 12 for the WebRTC headers, `t64` library names first
  in the `.deb` dependencies, `libX11-xcb` named explicitly, `libxcb-xkb` bundled in
  the AppImage.
- sccache (pinned by sha256) and a cargo home shared by every version under
  `ZP_PORTABLE_DIR`: 16m42s cold, 5m44s warm on `-r2`.
- `acp-probe.mjs` pins the `_claude/tasks` shape and probes it against the real
  CLI (story 012).

### Changed

- **From this version on, `zeo-bin` is the portable build.** The Gentoo-host route
  (`release-zeo-bin.sh`) remains, but links the host's `std`.

### Fixed

- Every `zeo-bin` up to `0.1.0_p20261003-r1` could die with *illegal instruction*
  on an `x86-64-v3` CPU without AVX-512: the host's Rust `std` is built for
  `znver5`, so `-r1` carried 85 AVX-512 functions. The check meant to refuse it
  never worked — `objdump | grep -q` under `pipefail` exited 141 from `SIGPIPE`.
  Both scanners now read the whole disassembly and flag only compiler-generated
  Rust/C++ symbols.

## [0.1.0_p20261003-r1] — 2026-10-03 (tagged)

### Added

- `0032`, the Flatpak escape recognises Zeo, **ungrouped** with the rebrand; see
  Zeo 0.1.1.

## [0.1.0_p20261003] — 2026-10-03 (tagged)

### Changed

- Refreshed onto Zed `a84689073d29`. `refresh.sh` stopped at `0006`, so the rest
  was carried by cherry-picking the `-r2` series, applied to its own baseline, onto
  the new one. Five patches needed a decision, each keeping upstream's change:
  `0006` wraps upstream's `ChoiceCard`, `0007` keeps both sides' tests, `0009`
  converts with `config_options::from_v1`, `0010` keeps upstream's stale-option
  guard (and one upstream test's expectation was changed to match Shift
  semantics), `0030` seeds pending questions in a loop of its own. Every header
  above `---` is byte-identical to `-r2`.
- One `agent_servers` test fails by design from here on: `0001` forces the ACP beta
  flag that `connection_routes_terminal_auth_without_acp_beta` asserts is off.

## [0.1.0_p20261002] — 2026-10-02 (untagged)

The overlay's autoupdate moved the ebuild to this version with no series recorded
here; `0.1.0_p20261003` was refreshed from the `-r2` series past it.

## [0.1.0_p20261001-r2] — 2026-10-01 (tagged)

### Changed

- `0022` accepts `zeo://` in every link, not only channel links; see Zeo 0.1.1.
- **`zeo-bin` is published as an asset of the `zeo-workspace/zeo` GitHub release
  tagged `v<PVR>`**, no longer to the overlay's R2 bucket. `make-bin-release.sh`
  checks that release for a name collision and prints the tag and `gh release`
  steps. The three tarballs already on R2 were attached, byte-identical, to
  `v0.1.0_p20261001`, `-r1` and `-r2`, and both repositories gained the matching
  tags (2026-10-03).

### Security

- `SECURITY.md`: where to report, and what this repository controls — the
  patches, the prebuilt release, no secrets in the scripts.

## [0.1.0_p20261001-r1] — 2026-10-01 (tagged)

### Changed

- `0002` publishes the IDE lock file only while the workspace has folders, and
  `0021` points the release notes at `zeo-workspace/zeo`; see Zeo 0.1.1.

## [0.1.0_p20261001] — 2026-10-01 (tagged)

The series moves from `app-editors/zed` to `app-editors/zeo`. New directories are
named after the Zeo `PF`; the `zed-*` directories are history.

### Added

- The rebrand patches `0019`–`0023` and `0025` enter `series` for the first time,
  **ungrouped and ahead of every `USE` group**, so their diff never depends on the
  flags; every feature patch was regenerated on top of them. See Zeo 0.1.0. Until
  now they had sat beside the zed series unrefreshed — still their 2026-09-12 bytes
  — and `0021` lost one hunk here because upstream removed
  `announcement_for_version`. The series is now 29 patches.
- `release/configroot/`, a versioned `/etc/portage` targeting `x86-64-v3`, because
  the host's `make.conf` appends `target-cpu=znver5` to any `RUSTFLAGS`.
  `release-zeo-bin.sh` compiles and installs under it without root;
  `make-bin-release.sh` refuses a non-`v3` or AVX-512 binary, writes a deterministic
  tarball with `PROVENANCE.txt`, and only prints the upload.

### Changed

- The tooling targets `app-editors/zeo` (`ZP_CATEGORY_PATH`), and the distfile name
  is read from the ebuild's `SRC_URI` rename (`zed-${EGIT_COMMIT}.tar.gz`) instead
  of being assumed to be `${PF}.tar.gz`. Landed just before the first Zeo directory,
  as its prerequisite.
- `make-bin-release.sh` keeps the revision in the tarball name
  (`zeo-bin-<PVR>-amd64.tar.xz`) and refuses a name the server already holds with
  different bytes, because the `zeo-bin` Manifest pins them.

## [zed-1.24.0_pre20261001-r1] — 2026-10-01 (untagged)

### Changed

- Refreshed from `zed-1.23.0_pre20260930` onto `71456c40`, without a conflict. The
  two autoupdate bumps in between (`1.24.0_pre20260930`, `_pre20261001`) never got
  a series of their own. The last series under `app-editors/zed`.

## [zed-1.23.0_pre20260924 … zed-1.23.0_pre20260930] — 2026-09-30 (untagged)

Ten directories, 2026-09-25 to 2026-09-30, growing from 19 patches to 23.

### Added

- `0028`, a folder dropped on the threads sidebar opens as a project, by choice.
- `0029`, a status for a thread with background work, by dependency (it reads
  `_claude/backgroundTasks`).
- `0030`, a status for a thread waiting for an answer, by choice.
- `0031`, session time and tool usage in the turn stats, by choice; first in the
  ebuild at `_pre20260927`.
- All four ride `claude-agent-acp-plus` and predate Zeo's changelog; they ship in
  Zeo 0.1.0.
- `scripts/acp-probe.mjs`, the ACP stdio probe, versioned after six rounds of
  rewriting it into `/tmp`: `init` and `plan`, later `fallback --notices`, `load`
  and `ask` modes. It drives an adapter with no editor, which is what separates an
  adapter fault from a client fault.
- Repository advisories in the advisory step (`report_repo_advisories`,
  `repo-advisories.mjs`): npm audit, osv-scanner and Dependabot all read the global
  database, which carries a repository advisory only after review, so they were
  blind to the same advisories at the same time.
- `check-sync.sh` gains a fourth relation: no patch may add a `*.orig` or `*.rej`
  file. Such litter applies cleanly, so `verify.sh` cannot see it.

### Changed

- `0026` grew from two controls to five (copy, previous, next, top, bottom), and
  the turn stats moved to the left from under its overlay. `0027` queues several
  question sets in one pinned card.
- `0002` advertises `close_tab`, which it dispatched but never declared, with a
  test holding the advertised list against the dispatched one.
- `0024` opens a session in its own project's window, with its own agent, instead
  of the focused window and the native agent.
- `_pre20260928`: upstream began importing ACP as `v1 as acp_v1` / `v2 as acp_v2`,
  and `refresh.sh` stopped at `0008`. **The series was carried by cherry-picking
  the previous version's built and tested commits onto the new baseline**, with one
  mechanical `acp::` → `acp_v1::` rule applied to every snapshot. This is the route
  to reach for when a refresh conflicts across many patches at once.
- `0009` and `0011` (`_pre20260924`), `0010` (`_pre20260925-r1`), `0011` and `0031`
  (`_pre20260930`) were rebased onto moved context; none changed what it does.
- `zed-1.23.0_pre20260925` was committed after the fact as the series the overlay
  had shipped.

### Fixed

- `0014`'s test fixtures still built `UserMessage` the pre-#64667 way. The breakage
  had been there since `a84858acb953`, hidden because nothing compiled the series
  with `--all-targets`; a redundant `to_string` there also failed clippy.
- A vulnerable range given as a bare version beside a named fix is read as
  open-ended up to the fix; before, two advisories on `@agentclientprotocol/sdk`
  went unreported.

## [zed-1.22.0_pre20260917-r1 … zed-1.22.0_pre20260923-r1] — 2026-09-23 (untagged)

Six directories, 2026-09-17 to 2026-09-23. `_pre20260919` never got one.

### Added

- `0027`, the pinned elicitation card, under `claude-agent-acp-plus` by choice. It
  was already in the overlay and the ebuild when it was first committed here.
- `status.sh`'s new *installed* column (what Portage has actually merged) gained
  fixtures in `selftest.sh`, and `lib.sh` the `ZP_VDB` override that feeds them.

### Changed

- Conflicts in `0006` (`_pre20260918-r1`), `0027` (`_pre20260922-r1`) and `0011`
  (`_pre20260923-r1`) were resolved **through a temporary source series**: fix the
  one patch, then re-refresh the whole series from that copy, so neighbours that
  only drifted are regenerated too. That became the standard route for a conflict.
- `check-protocol.sh` probes the first lock file that both answers and names itself
  Zed, and exits 0 ("not askable") when none answers, instead of reporting DRIFT
  against a stale lock. Exit 1 keeps its meaning, because `status.sh` calls it
  behind `|| true`.

### Fixed

- `0017`'s header claimed the linked ACP crate had no compaction notification; it
  has one. The correction is recorded in the header, and the comment in `series`,
  which repeated the claim, was corrected too. The diff below `---` is unchanged.

### Security

- `check-protocol.sh` took the port from a lock file's name and spliced it into a
  shell string, so a file named `$(command).lock` would have been executed. The name
  must now be digits within 1–65535, and the port is passed as an argument.

## [zed-1.21.0_pre20260909 … zed-1.21.0_pre20260915-r1] — 2026-09-21 (untagged)

Seven directories, committed 2026-09-11 to 2026-09-21; `_pre20260910`, `_pre20260911`
and `_pre20260914` (without revision) never got one. The series grew from 16 patches
to 18.

### Added

- `0024`, a deep link reopens an existing thread, **ungrouped**, numbered `0024`
  because `0019`–`0023` were reserved for the rebrand.
- `0026`, the floating thread controls, under `claude-agent-acp-plus` by choice;
  first in the ebuild at `_pre20260915`.
- The rebrand patches for the coming `app-editors/zeo`: `0019`–`0022` (2026-09-12),
  then `0023` (launcher) and `0025` (strings) after the first Zeo build. They lived
  in these directories **outside `series`**, selected only by the `zeo` ebuild's own
  `PATCHES+=()`, so `check-sync.sh` could not see them and every bump copied them
  forward unrefreshed. That lasted until `0.1.0_p20261001`.
- An advisory note naming workspace crates whose name and version collide with a
  published crate, which osv-scanner matches by construction (`telemetry 0.1.0` was
  being reported at CVSS 9.8).

### Changed

- The first `0021` carried the Zeo icons as git binary hunks. GNU `patch`, which
  both `refresh.sh` and `eapply` use, cannot apply those at all, so it was dropped
  and the channel patch renumbered `0022` → `0021`; the art is copied from the
  ebuild's `FILESDIR` instead. A later `0022` added the `zeo://` scheme.
- `0025` was written as `0024`, collided with a registered `0024`, and moved. **A
  number belongs to whoever registers it in `series` and the ebuild**, not to a file
  on disk.
- `_pre20260911-r2` was retargeted in place when the packaged commit moved without
  a new `PF`. `refresh.sh` refuses to overwrite an existing directory, so the old one
  is moved aside and used as `--from`.
- `kwin-window.sh` matches windows on "ze", so `dev.zeo.Zeo` windows are no longer
  silently missing from `list`.

### Fixed

- `0002`'s `Cargo.lock` hunk pinned `futures 0.3.32` in a block it *adds*, after
  upstream moved to 0.3.34; `cargo --locked` would have refused it. **`refresh.sh`
  rewrites context lines, never added ones**, so this class of drift needs a
  compiler, not a refresh.
- `0017` compiles again after upstream split `ContextCompaction`'s summary.
- `0024` as published in `_pre20260912-r1` was 13,069 lines, because a conflicted
  run had swept `.orig` and `.rej` files into it; the next refresh cut it back to 308.

## [zed-1.20.0_pre20260904 … zed-1.20.0_pre20260909-r1] — 2026-09-09 (untagged)

Seven directories, 2026-09-04 to 2026-09-09. The series grew from 10 patches to 16.

### Added

- `0013`–`0017`, five agent-panel patches under `claude-agent-acp-plus`: `0013`
  (per-model quota row) and `0017` (native compaction entry) by dependency, `0014`
  (copy own message), `0015` (archive scoped to its project) and `0016` (markdown
  preview of the draft) by choice. Each carries its reasoning in its header and its
  own tests.
- `0018`, a dropped folder opens as its own project — **the first ungrouped patch**,
  placed before the first `# @feature:` line and applied unconditionally.
- `live-proof.py` and `kwin-window.sh`, moved out of a gitignored `.epic/` story
  directory where they had been the only copy (story 009), with two guards learned
  from `zeo`'s `shot.sh`: refuse a locked session, and delete any capture that does
  not decode at a sane size.

### Changed

- `0009` was rebased as code (`_pre20260904-r1`) after upstream replaced
  `AcpSession`'s reference count; same shape, 10 hunks.
- `0016` gained a scrollbar and a toggle button; the command palette alone was not
  a way in that anyone found.

### Fixed

- The advisory step was scanning lockfiles under `claude-agent-fork/`, renamed to
  `claude-agent-plus/`, and reported both as *skipped* — so the shipped adapter went
  unscanned on every bump since the rename while the report looked clean.
- `selftest.sh` had lost its executable bit.

### Security

- `.gitleaks.toml` allowlists, **by value**, RFC 6455's sample WebSocket nonce that
  `0002` and `check-protocol.sh` use, so `gitleaks` reports zero findings and a real
  one would be read.

## [zed-1.19.0_pre20260826 … zed-1.19.0_pre20260902] — 2026-09-02 (untagged)

Eight directories, 2026-08-26 to 2026-09-02. The series grew from 8 patches to 10.

### Added

- `0011`, an Account section with the quota windows the adapter forwards, under
  `claude-agent-acp-plus` by dependency — the first patch written as a commit and
  exported with `git format-patch`, so it carries its own header.
- `0012`, a Worktrees entry in the agent panel's menu, under `claude-agent-acp-plus`
  by choice. From here on every patch's `series` comment says whether it rides its
  flag by dependency or by choice.
- `scripts/bump.sh`: refresh, verify, sync, check, each gating the next, stopping at
  the ebuild — which patches apply under which flag is the one decision no script
  makes.
- An advisory step (`report_advisories`, osv-scanner) run by `bump.sh` before its
  first step, reporting clean, findings, scan failed or skipped, and never changing
  an exit code (story 001).
- `scripts/check-protocol.sh`, which reads the Claude Code CLI binary for the
  protocol clauses `0002` depends on and probes a running editor's handshake:
  `verify.sh` proves `0002` applies, not that the CLI still speaks to it. Its
  transport clause was then re-anchored on shape rather than on minified names.

### Changed

- **`verify.sh` applies the series cumulatively**, each patch onto the one before
  it, in a throwaway worktree cut from the prepared tree's baseline, the way
  `eapply` does. Before, it dry-ran each patch against pristine source, and the
  stacked pair `0007`/`0010` passed only on fuzz. The prepared tree is never written.
- `bump.sh` blames the ebuild only when `series` and `PATCHES+=()` disagree; an
  overlay drift during a dry run says to re-run with `--apply`.
- The `series` header no longer names an ebuild version, which went stale within
  days; it names how `resolve_version()` finds the overlay's single ebuild.
- `0002`, until then a bare diff, gained a format-patch header with its provenance,
  just before the prepared tree that held its originating commits was deleted.

### Fixed

- `0002`'s fix for upstream's removal of `DiffBaseKind` had been made in the
  overlay's `files/` only, where the next sync would have erased it. It was carried
  back here and compiled (`_pre20260901-r1`).

## [zed-1.18.0_pre20260822 … zed-1.18.0_pre20260825-r1] — 2026-08-26 (untagged)

The repository's first four directories, 2026-08-23 to 2026-08-26 (story 001).

### Added

- The seven `app-editors/zed` patches, imported byte-identical: `0001`, `0005`–`0009`
  under `claude-agent-acp-plus` and `0002` under `claude-code-ide`. `0003`/`0004`
  stay retired, with the reason in `series`.
- The `series` format: apply order, `# @feature: <use-flag>` groups mirroring the
  ebuild's `src_prepare()`, free `#` comments.
- The tooling: `lib.sh` (resolve the ebuild, `EGIT_COMMIT`, distfile and work tree;
  parse `series`), `prepare-tree.sh`, `verify.sh`, `sync-overlay.sh` (writes only
  names `series` carries, reports orphans), `refresh.sh` (keeps each patch's header
  above `---`, regenerates the diff below it), `check-sync.sh` (`series` ↔ ebuild,
  patches ↔ overlay, patches ↔ source), `patch-branches.sh` and the fixture-only
  `selftest.sh`. Exit codes are uniform: 0 ok, 1 a patch does not apply, 2
  environment.
- `.zp-overlay`, which names the overlay checkout to write, ahead of `portageq`'s
  synced copy; a file naming nothing is an error, never a silent fallback.
- `LICENSE` (MIT), covering the tooling and `series` files but not the patch bodies,
  which remain under Zed's GPL-3.0.
- `0010`, Shift to set a menu choice as the default, under `claude-agent-acp-plus` by
  choice. `zed-1.18.0_pre20260825-r1` was recorded after the fact with `0010` in the
  form that shipped, which does not compile under `cargo check --tests`; the fixed
  form starts in the 1.19 directories.

### Fixed

- `verify.sh` restores the prepared tree's baseline before checking, because
  `refresh.sh` leaves a commit per patch there and the check was otherwise run
  against its own output. A tree with uncommitted edits exits 2 instead of being
  discarded.
