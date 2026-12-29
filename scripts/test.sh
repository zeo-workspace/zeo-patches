#!/usr/bin/env bash
# Run the test suites of the crates the series touches, the way the release ships them.
#
#     test.sh <PF> [--from-tree | --without=<group>[,<group>...]] [--doc] [--ignored] [--gpui]
#             [--e2e | --e2e-subscription[=kyomei:<ref>]] [-- <nextest args>]
#
# The source tested is the packaged Zed commit with the series applied:
#
#   default       patches/<PF>/series, applied cumulatively onto the prepared
#                 tree's baseline in a scratch worktree (as verify.sh applies it)
#   --from-tree   the prepared tree's working copy as it stands -- for a fix in
#                 progress on a branch there, before it is a series
#   --without=<groups>
#                 the series minus those groups and the groups that need them
#                 (kyomei-kekkai goes with kekkai; scripts/series-without.sh):
#                 a USE selection without a flag. Every group applied at once hides
#                 a group that needs another -- USE="kyomei -kekkai" did not compile
#                 from Zeo 0.50.0 to 0.59.0 and the full suite passed throughout.
#                 Run once per batch with --without=kekkai. The CRATES the selection
#                 leaves out are skipped, the i18n id check is left to the full run
#                 (the dropped groups' strings read as stale), and the target is
#                 ${ZP_TEST_ROOT}/target-without-<groups> unless ZP_TEST_TARGET is
#                 set, so the full run's target stays warm.
#
# Either way the tree is copied to ${ZP_TEST_ROOT}/src and given the ebuild's own
# offline [patch] rewrite, so cargo resolves from the same vendored crates
# `ebuild compile` would. The Portage work directory that rewrite points at
# (cargo_home, livekit, the prebuilt WebRTC) is made once with `ebuild unpack`.
#
# Phases, each opt-in except the first:
#
#   (always)    nextest over the crates the series touches: one process per test,
#               as upstream runs it. Built with the system toolchain; RUN with
#               rustup's toolchain first on PATH (its proxies under CARGO_HOME, default
#               ~/.cargo), because extension_host compiles
#               a wasm32-wasip2 extension and Gentoo's rust has no such target.
#               Building with rustup on PATH would swap rustc and rebuild all.
#   --doc       `cargo test --doc` for the same crates (nextest runs no doctests).
#   --ignored   the upstream-ignored tests, minus the e2e suites (keyless they can
#               only fail on authentication). 0681's, with a phone, runs only with
#               ZEO_REMOTE_REPOSITORY=<a checkout of zeo-remote with its programs built>.
#   --gpui      GPUI's own tests (gpui, gpui_platform_linux), run from <tree>/gpui WITH
#               network. Since Zed 2b464f8ca GPUI is a workspace of its own
#               (patch 0314): cargo refuses to test its crates from Zed's, and
#               its dev-dependencies are not among the crates the ebuild
#               vendors. So this phase fetches from crates.io under GPUI's own
#               Cargo.lock (--locked), into the user's cargo home, and builds
#               in <root>/target-gpui. The only phase that leaves the machine;
#               run it when a patch touches gpui/ (0205, 0274, 0275, 0283,
#               0284, 0286).
#   --e2e       the e2e suites (--features agent/e2e,agent_servers/e2e) against a
#               real model: ANTHROPIC_API_KEY, else the session keyring entry
#               `service anthropic purpose zeo-e2e`. The key is never printed.
#   --e2e-subscription
#               the Claude Agent (Plus) e2e suite only (0051), billed to a Claude
#               subscription instead of an API key: CLAUDE_CODE_OAUTH_TOKEN, else
#               the keyring entry `service anthropic purpose zeo-e2e-oauth`, else
#               the same variable in Zeo's settings.json, under an agent server's
#               "env" (ZP_ZEO_SETTINGS, default ~/.config/zeo/settings.json). The
#               token is made once with `claude setup-token` and never printed.
#               Any API key in the environment is
#               dropped, since Claude Code would prefer it. The native agent suite
#               is skipped: it calls the Messages API itself, which takes only a key.
#   --e2e-subscription=kyomei:<ref>
#               the same suite on a kyomei account instead of a setup-token:
#               `kyomei deliver <ref>` writes that account's badge into a fresh
#               private directory, handed to the test as ZEO_E2E_PLUS_CONFIG_DIR
#               (0051) and removed after the phase. CLAUDE_CODE_OAUTH_TOKEN is
#               left unset, so the badge is the only login. Use a spare slot,
#               never the main account: the run spends that account's quota.
#
# Arguments after `--` go to every nextest run (e.g. `-E 'test(foo)'`).
#
# Environment: ZP_TEST_ROOT (default ~/.cache/zeo-test: src/, target/, portage/,
# meta/); ZP_TEST_TARGET and ZP_TEST_WORKDIR to reuse a target directory and an
# unpacked Portage work directory of the same Zed commit -- cargo fingerprints the
# vendored crates' paths, so a new work directory rebuilds every dependency;
# ZP_RUSTUP_TOOLCHAIN (default: the system rustc's version); and the ZP_*
# overrides lib.sh honours.
#
# ZP_AUTO_PREPARE=1 fetches the Zed distfile and prepares the tree when either is
# missing, instead of stopping. Only .lab.toml sets it: on bentoo-lab each run
# starts from a mirror that has no work/ and an empty distfile cache, while here
# both are deliberate steps.
#
# Exit: 0 every phase passed · 1 a phase failed · 2 environment problem.

set -euo pipefail

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# shellcheck source=scripts/series-without.sh
source "$(dirname "${BASH_SOURCE[0]}")/series-without.sh"

# The crates the series touches -- what a regression from a patch can break.
# gpui and gpui_platform_linux are NOT here although six patches touch them: since Zed 2b464f8ca GPUI is
# a workspace of its own (unpacked at gpui/, patch 0314) and cargo refuses to test a package
# that is not a member of this one. Their tests run from gpui/ and need crates Zed's lock does
# not carry: the --gpui phase, which is the one phase with network.
GPUI_CRATES=(gpui gpui_platform_linux)
CRATES=(acp_thread agent agent_sandbox agent_servers agent_settings agent_tasks_panel agent_ui
	auto_update claude_code_ide claude_home cli client containers_panel context_server devtools_bridge editor epic_panel extension_host
	feature_flags icons install_cli markdown oauth_callback_server onboarding paths
	project recent_projects release_channel remote remote_server reqwest_client settings
	settings_content settings_ui sidebar terminal terminal_view title_bar ui voice_input workspace zed
	zed_credentials_provider zeo_access zeo_browser_host zeo_i18n zeo_kyomei zeo_remote_core
	debugger_ui extensions_ui ui_prompt fs git git_ui git_ui_core inspector_ui language_model_selector language_models
	language language_tools node_runtime repl sandbox sandbox_linux secret_questions spell_check util worktree zed_actions zeo_azukari zeo_hooks zlog
	# No patch touches vim, but the editor's, the panes' and the keymaps' can break it. Its tests could
	# not start, unseen, from 0.50.0 (0302) to 0.65.0; 0567 lets them run.
	vim)

# Tests that fail on this desktop with no patch applied: both fail the same way on
# unpatched upstream 2f808b3c and f126950f, so they say nothing about the series
# (measured 2026-11-23, when the second line of CRATES was added). Passed to nextest
# as `-- --skip`, not as a filterset, because several -E filtersets are a union and
# would cancel a caller's own -E.
HOST_SKIP=(
	# sandbox: "expected a denied attempt for denied.example, got [Ready]"
	network_events_report_denied_hosts
	# extensions_ui: left 1, right 0, extension_suggestions.rs:585
	test_suggestion_returns_after_failed_install
)

# The Claude Agent (Plus) half of the e2e suites, 0051's zeo_plus_e2e_tests module.
E2E_PLUS_FILTER='test(/^zeo_plus_e2e_tests::/)'

E2E_FILTER='test(common_e2e) | test(=tests::test_basic_tool_calls) | test(=tests::test_cancellation) | test(=tests::test_concurrent_tool_calls) | test(=tests::test_streaming_tool_calls)'

# 0681's test from the first click to a command allowed at the phone: real zeo-remote and zeo-relay, a simulated phone.
REMOTE_E2E_FILTER='test(/^remote_access::tests::whole_tests::/)'

usage() {
	sed -n '2,/^# Exit:/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
	exit 2
}

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

main() {
	local pf="" from_tree=0 without="" doc=0 ignored=0 gpui=0 e2e=0 e2e_sub=0 kyomei_ref=""
	local -a extra=()
	while (($# > 0)); do
		case "$1" in
		--from-tree) from_tree=1 ;;
		--without=?*) without="${1#--without=}" ;;
		--without | --without=) die 2 "--without needs groups: --without=<group>[,<group>...]" ;;
		--doc) doc=1 ;;
		--ignored) ignored=1 ;;
		--gpui) gpui=1 ;;
		--e2e) e2e=1 ;;
		--e2e-subscription) e2e_sub=1 ;;
		--e2e-subscription=kyomei:?*)
			e2e_sub=1
			kyomei_ref="${1#--e2e-subscription=kyomei:}"
			;;
		--e2e-subscription=*) die 2 "unknown --e2e-subscription source: ${1#*=} (expected kyomei:<ref>)" ;;
		--) shift; extra=("$@"); break ;;
		-h | --help) usage ;;
		-*) die 2 "unknown option: $1" ;;
		*)
			[[ -z "${pf}" ]] || die 2 "more than one version given: ${pf} and $1"
			pf="$1"
			;;
		esac
		shift
	done
	[[ -n "${pf}" ]] || usage
	if [[ -n "${without}" ]] && ((from_tree)); then
		die 2 "--without selects from the series; --from-tree takes the tree as it stands"
	fi
	for tool in cargo cargo-nextest rsync ebuild; do
		command -v "${tool}" >/dev/null || die 2 "${tool} is not on PATH"
	done

	resolve_version "${pf}"
	# Not under the shared /var/tmp by default, and whichever root is used must be this user's
	# alone: the tree built and tested here comes from it (finding Z4 of the 0.31.0 review).
	local root="${ZP_TEST_ROOT:-${HOME}/.cache/zeo-test}"
	zp_private_dir "${root}" || die 2 "unsafe test root ${root} (set ZP_TEST_ROOT to a directory of your own)"
	local src="${root}/src" meta="${root}/meta" portage_tmp="${root}/portage"
	local target="${ZP_TEST_TARGET:-${root}/target${without:+-without-${without//,/-}}}"
	local workdir="${ZP_TEST_WORKDIR:-${portage_tmp}/portage/${ZP_CATEGORY_PATH%/*}/${pf}/work}"
	if [[ -n "${ZP_TEST_TARGET:-}" ]]; then
		zp_private_dir "${target}" || die 2 "unsafe ZP_TEST_TARGET ${target}"
	fi
	mkdir -p "${src}" "${target}" "${meta}" "${portage_tmp}"
	if [[ ! -d "${ZP_WORKTREE}/.git" && "${ZP_AUTO_PREPARE:-}" == 1 ]]; then
		if [[ ! -f "${ZP_DISTFILE}" ]]; then
			step "ebuild fetch -> ${ZP_DISTFILE}"
			ebuild "${ZP_EBUILD}" fetch || die 2 "ebuild fetch failed for ${pf}"
		fi
		bash "$(dirname "${BASH_SOURCE[0]}")/prepare-tree.sh" "${pf}" || die 2 "prepare-tree.sh ${pf} failed"
	fi
	[[ -d "${ZP_WORKTREE}/.git" ]] || die 2 "no prepared tree at ${ZP_WORKTREE} -- run: prepare-tree.sh ${pf}"

	# --- the Portage work directory the offline rewrite points at ----------------
	if [[ ! -d "${workdir}/cargo_home" ]]; then
		step "ebuild unpack (once per version) -> ${workdir}"
		PORTAGE_TMPDIR="${portage_tmp}" ebuild "${ZP_EBUILD}" clean unpack >"${root}/unpack.log" 2>&1 ||
			die 2 "ebuild unpack failed -- see ${root}/unpack.log"
	fi

	# --- the source -------------------------------------------------------------
	local tree scratch=""
	if ((from_tree)); then
		tree="${ZP_WORKTREE}"
		step "source: the prepared tree's working copy ($(git -C "${tree}" rev-parse --abbrev-ref HEAD))"
	else
		local series="${ZP_REPO}/patches/${pf}/series" name
		[[ -f "${series}" ]] || die 2 "no series for ${pf}: ${series}"
		local baseline
		baseline="$(git -C "${ZP_WORKTREE}" rev-list --max-parents=0 HEAD | tail -n1)"
		scratch="$(mktemp -d "${ZP_WORKROOT}/.test-XXXXXX")"
		# shellcheck disable=SC2064
		trap "git -C '${ZP_WORKTREE}' worktree remove --force '${scratch}/tree' >/dev/null 2>&1; rm -rf '${scratch}'" EXIT
		git -C "${ZP_WORKTREE}" worktree add --detach --quiet "${scratch}/tree" "${baseline}"
		tree="${scratch}/tree"
		local -a names=()
		if [[ -n "${without}" ]]; then
			mapfile -t names < <(series_without "${series}" "${without}") ||
				die 2 "cannot select ${pf} without ${without}"
			((${#names[@]} > 0)) || die 2 "cannot select ${pf} without ${without}"
			step "source: ${pf} series without ${without} (${#names[@]} patches) applied onto ${baseline:0:12}"
		else
			mapfile -t names < <(read_series "${series}" "")
			step "source: ${pf} series applied onto ${baseline:0:12}"
		fi
		for name in "${names[@]}"; do
			(cd "${tree}" && patch -p1 -f -g0 -s <"${ZP_REPO}/patches/${pf}/${name}" >/dev/null) ||
				die 1 "${name} does not apply${without:+ without ${without}} -- run verify.sh ${pf}"
		done
	fi

	# rsync keeps excluded paths, so a cloned test grammar would keep its .git and
	# lose its sources -- "already cloned", and the extension build fails.
	rm -rf "${src}/extensions/test-extension/grammars"
	rsync -a --delete --exclude .git --exclude target --exclude '*.orig' "${tree}/" "${src}/"
	cp "${ZP_OVERLAY}/${ZP_CATEGORY_PATH}/files/"app-icon-zeo*.png "${src}/crates/zed/resources/"
	# The lock as the series leaves it, before cargo resolves the rewritten tree (below).
	cp "${src}/Cargo.lock" "${meta}/Cargo.lock.series"
	local body
	body="$(sed -n '/# Cargo offline fetch workaround/,/Cargo fetch workaround failed/p' "${ZP_EBUILD}")"
	[[ -n "${body}" ]] || die 2 "the ebuild's offline fetch rewrite was not found in ${ZP_EBUILD}"
	(
		cd "${src}"
		S="${src}" WORKDIR="${workdir}"
		export S WORKDIR
		# The rewrite calls die; inside this subshell it ends only the subshell.
		# shellcheck disable=SC2329
		die() { echo "die: $*" >&2; exit 1; }
		eval "${body}"
	) || die 2 "the offline rewrite failed"
	grep -q "path = \"${workdir}/livekit" "${src}/Cargo.toml" || die 2 "the offline rewrite changed nothing"
	mkdir -p "${src}/.git"

	# Translation ids (0177) against the t! calls: seconds, so before the compile rather
	# than behind it. A PF without crates/zeo_i18n has nothing to check.
	if [[ -n "${without}" ]]; then
		step "i18n ids: left to the full run (without ${without}, its strings read as stale)"
	elif [[ -d "${src}/crates/zeo_i18n" ]]; then
		step "i18n ids: scripts/i18n-check.py"
		python3 -I "${ZP_REPO}/scripts/i18n-check.py" "${src}" ||
			die 1 "translation ids and t! calls disagree -- see the lines above"
	fi

	# GGML_NATIVE and WHISPER_DONT_GENERATE_BINDINGS: whisper.cpp (0067) built the way the
	# ebuild builds it -- no -march=native, and the bindings whisper-rs-sys bundles.
	local -a sysenv=(env -u RUSTC_WRAPPER CARGO_HOME="${workdir}/cargo_home" CARGO_TARGET_DIR="${target}"
		LK_CUSTOM_WEBRTC="${workdir}/linux-x64-release" RUSTFLAGS="--cfg tokio_unstable --cap-lints=warn"
		GGML_NATIVE=OFF WHISPER_DONT_GENERATE_BINDINGS=1)
	# The series must carry every Cargo.lock edge itself: the release build runs --locked and
	# this rewritten tree cannot (git dependencies became paths). On 2026-11-29 0219's chrono
	# edge passed the whole suite here and failed only the zeo-bin build.
	step "Cargo.lock edges: scripts/lock-edges-check.py"
	(cd "${src}" && "${sysenv[@]}" cargo metadata --offline --format-version 1 >/dev/null) ||
		die 2 "cargo metadata failed on the rewritten tree"
	if python3 -I "${ZP_REPO}/scripts/lock-edges-check.py" "${meta}/Cargo.lock.series" "${src}/Cargo.lock"; then
		:
	elif [[ -n "${without}" ]]; then
		# Fatal only for the full series: the --locked builds (portable, macOS) carry every
		# default group, and a build without one resolves unlocked, cargo filling in a
		# workspace edge offline. 0147 adds agent_servers' paths edge whose lock line only
		# 0057 (kekkai) carries -- found by this check on 2026-12-14.
		printf 'warning: without %s the Cargo.lock lacks the edges above -- fatal only for the full series\n' "${without}"
	else
		die 1 "the series' Cargo.lock lacks edges cargo resolves -- add them to the patch's Cargo.lock hunk"
	fi
	local -a pkgs=()
	local crate
	for crate in "${CRATES[@]}"; do
		# A selection without a group lacks the crates only that group adds (agent_sandbox
		# without kekkai); a full run must have them all, so only --without skips one.
		if [[ -n "${without}" && ! -f "${src}/crates/${crate}/Cargo.toml" ]]; then
			printf 'skipped crate %s: not in the selection without %s\n' "${crate}" "${without}"
			continue
		fi
		pkgs+=(-p "${crate}")
	done
	local toolchain="${ZP_RUSTUP_TOOLCHAIN:-$(rustc --version | awk '{print $2}')}"
	local -a runenv=(PATH="${CARGO_HOME:-${HOME}/.cargo}/bin:${PATH}" RUSTUP_TOOLCHAIN="${toolchain}")
	local failed=0

	# nextest_phase <label> <build args...> -- <run args...>
	nextest_phase() {
		local label="$1"
		shift
		local -a build=() run=()
		while (($# > 0)) && [[ "$1" != -- ]]; do build+=("$1"); shift; done
		[[ "${1:-}" == -- ]] && shift
		run=("$@")
		step "${label}"
		(cd "${src}" && "${sysenv[@]}" cargo --config term.verbose=false nextest list --offline \
			"${build[@]}" --list-type binaries-only --message-format json >"${meta}/binaries.json") ||
			{ failed=1; return 0; }
		(cd "${src}" && "${sysenv[@]}" cargo metadata --offline --format-version 1 --all-features \
			>"${meta}/cargo.json") || { failed=1; return 0; }
		(cd "${src}" && "${sysenv[@]}" "${runenv[@]}" cargo-nextest nextest run --no-fail-fast \
			--binaries-metadata "${meta}/binaries.json" --cargo-metadata "${meta}/cargo.json" \
			"${extra[@]}" "${run[@]}") || failed=1
	}

	local -a skips=(--)
	for name in "${HOST_SKIP[@]}"; do skips+=(--skip "${name}"); done
	nextest_phase "nextest: $((${#pkgs[@]} / 2)) crates" "${pkgs[@]}" -- "${skips[@]}"

	if ((doc)); then
		step "doctests"
		(cd "${src}" && "${sysenv[@]}" cargo --config term.verbose=false test --offline --doc \
			--no-fail-fast "${pkgs[@]}") || failed=1
	fi

	if ((gpui)); then
		step "GPUI's own tests, from gpui/ (network: crates.io, GPUI's lock)"
		local -a gpui_pkgs=()
		for name in "${GPUI_CRATES[@]}"; do gpui_pkgs+=(-p "${name}"); done
		# Not sysenv: its CARGO_HOME is the ebuild's vendored one, which cannot fetch.
		(cd "${src}/gpui" && env -u RUSTC_WRAPPER CARGO_TARGET_DIR="${root}/target-gpui" \
			cargo nextest run --locked --no-fail-fast "${gpui_pkgs[@]}" "${extra[@]}") || failed=1
	fi

	if ((ignored)); then
		local elsewhere="${E2E_FILTER}"
		if [[ -z "${ZEO_REMOTE_REPOSITORY:-}" ]]; then
			printf 'skipped %s: ZEO_REMOTE_REPOSITORY does not say where zeo-remote is built\n' "${REMOTE_E2E_FILTER}"
			elsewhere+=" | ${REMOTE_E2E_FILTER}"
		fi
		nextest_phase "upstream-ignored tests, e2e excluded" "${pkgs[@]}" -- \
			--run-ignored only -E "not (${elsewhere})"
	fi

	if ((e2e)); then
		if [[ -z "${ANTHROPIC_API_KEY:-}" ]]; then
			command -v secret-tool >/dev/null || die 2 "--e2e needs ANTHROPIC_API_KEY or secret-tool"
			ANTHROPIC_API_KEY="$(secret-tool lookup service anthropic purpose zeo-e2e 2>/dev/null)" ||
				die 2 "--e2e needs ANTHROPIC_API_KEY or the keyring entry (service anthropic purpose zeo-e2e)"
			export ANTHROPIC_API_KEY
		fi
		nextest_phase "e2e (real model)" -p agent -p agent_servers \
			--features "agent/e2e,agent_servers/e2e" -- -E "${E2E_FILTER}"
	fi

	if ((e2e_sub)) && [[ -n "${kyomei_ref}" ]]; then
		# Deleting the scratch dir is not enough: kyomei keeps it on its redelivery list, and a
		# later `kyomei redeliver` would write a badge there again. `kyomei forget` (2026-12-01)
		# drops that one entry without renewing anything; an older kyomei lacks it, so warn
		# rather than fail -- its next `redeliver` forgets the vanished dir on its own.
		kyomei_drop_dir() {
			rm -rf "$1"
			local rc=0
			kyomei forget --config-dir "$1" >/dev/null 2>&1 || rc=$?
			case "${rc}" in
			0 | 2) ;;
			*) printf "kyomei: could not forget %s (a kyomei without 'forget'?); the next 'kyomei redeliver' drops it\n" "$1" >&2 ;;
			esac
		}
		command -v kyomei >/dev/null || die 2 "--e2e-subscription=kyomei:${kyomei_ref} needs kyomei on PATH (app-crypt/kyomei)"
		# Under the private test root, never the shared /tmp: the badge holds an access token.
		local kyomei_dir
		kyomei_dir="$(mktemp -d "${root}/e2e-kyomei.XXXXXX")"
		if ! kyomei deliver "${kyomei_ref}" --config-dir "${kyomei_dir}" >/dev/null; then
			kyomei_drop_dir "${kyomei_dir}"
			die 2 "kyomei deliver ${kyomei_ref} failed -- see kyomei list"
		fi
		printf 'kyomei: account %s delivered into a temporary config dir\n' "${kyomei_ref}"
		export ZEO_E2E_PLUS_CONFIG_DIR="${kyomei_dir}"
		unset CLAUDE_CODE_OAUTH_TOKEN ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN
		printf 'native agent e2e skipped: it calls the Messages API directly, which a subscription cannot authenticate\n'
		nextest_phase "e2e, Claude Agent (Plus) on kyomei account ${kyomei_ref}" -p agent_servers \
			--features agent_servers/e2e -- -E "${E2E_PLUS_FILTER}"
		kyomei_drop_dir "${kyomei_dir}"
		unset ZEO_E2E_PLUS_CONFIG_DIR
	elif ((e2e_sub)); then
		local zeo_settings="${ZP_ZEO_SETTINGS:-${HOME}/.config/zeo/settings.json}"
		if [[ -z "${CLAUDE_CODE_OAUTH_TOKEN:-}" ]] && command -v secret-tool >/dev/null; then
			CLAUDE_CODE_OAUTH_TOKEN="$(secret-tool lookup service anthropic purpose zeo-e2e-oauth 2>/dev/null)" || true
		fi
		# settings.json is JSONC (comments, trailing commas), so match the key, not the document.
		if [[ -z "${CLAUDE_CODE_OAUTH_TOKEN:-}" && -r "${zeo_settings}" ]]; then
			CLAUDE_CODE_OAUTH_TOKEN="$(grep -oP '"CLAUDE_CODE_OAUTH_TOKEN"\s*:\s*"\K[^"]+' "${zeo_settings}" | head -n1)" || true
		fi
		[[ -n "${CLAUDE_CODE_OAUTH_TOKEN:-}" ]] ||
			die 2 "--e2e-subscription needs CLAUDE_CODE_OAUTH_TOKEN: in the environment, the keyring entry (service anthropic purpose zeo-e2e-oauth) or ${zeo_settings} -- make one with: claude setup-token"
		export CLAUDE_CODE_OAUTH_TOKEN
		unset ANTHROPIC_API_KEY ANTHROPIC_AUTH_TOKEN
		printf 'native agent e2e skipped: it calls the Messages API directly, which a subscription cannot authenticate\n'
		nextest_phase "e2e, Claude Agent (Plus) on a subscription" -p agent_servers \
			--features agent_servers/e2e -- -E "${E2E_PLUS_FILTER}"
	fi

	if ((failed)); then
		printf '\n\033[1ma phase failed -- see above\033[0m\n'
		return 1
	fi
	printf '\n\033[1mevery phase passed\033[0m\n'
}

# remote_server's command tests run `bash -i`. Under a controlling terminal that
# shell tries to take the terminal from nextest's background process group, is
# stopped by SIGTTOU, and every one of them times out. Run in a session of our
# own, without one, as CI does; Ctrl-C is forwarded to the whole group.
if [[ -z "${ZP_TEST_DETACHED:-}" ]] && { : </dev/tty; } 2>/dev/null; then
	ZP_TEST_DETACHED=1 setsid "${BASH}" "${BASH_SOURCE[0]}" "$@" &
	child=$!
	trap 'kill -TERM -- "-${child}" 2>/dev/null' INT TERM
	rc=0
	wait "${child}" || rc=$?
	# A trapped signal interrupts the wait (status > 128); wait again for the real one.
	if ((rc > 128)) && kill -0 "${child}" 2>/dev/null; then
		rc=0
		wait "${child}" || rc=$?
	fi
	exit "${rc}"
fi

main "$@"
