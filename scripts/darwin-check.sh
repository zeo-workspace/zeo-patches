#!/usr/bin/env bash
# Type-check the crates the series touches for macOS (aarch64-apple-darwin), from Linux.
#
#     darwin-check.sh <PF> [--platform macos] [-- <cargo check args>]
#
# --platform macos checks what a macOS release ships instead of the whole series: in its copy of
# the tree, the patches release_patches leaves out for macOS (release/portable/release-patches.sh,
# groups whose @platform does not name it, and `test`) are reversed, last first. A patch that
# does not reverse cleanly is an environment problem (exit 2), not a compile result.
#
# Why: the Windows build has compiled every release since 0.14.0, so the code outside
# `#[cfg(unix)]` already builds off Linux. What it never sees is code gated `unix` that
# calls something only Linux has -- `unix` includes macOS. The first run (2026-12-10)
# found 0217's pidfd syscalls that way. This is the local rung before the macOS runner
# (docs/ZEO-PLATFORMS-PROPOSAL.md in the hub, step P0): a pass means "compiles", never
# "links" or "works on macOS".
#
# Run it after test.sh <PF> in the same ZP_TEST_ROOT: it reuses the tree test.sh applied
# the series to and rewrote for the ebuild's vendored crates (${ZP_TEST_ROOT}/src), and
# the Portage work directory those crates live in. On bentoo-lab, .lab.toml points both
# at /zp, so `lab run -- bash scripts/darwin-check.sh <PF>` after a lab test.sh is enough.
#
# How it gets around what Linux lacks:
#   - std: rustup's prebuilt aarch64-apple-darwin std for the system rustc's version,
#     in a rustup home of its own (ZP_DARWIN_RUSTUP_HOME). Downloaded once.
#   - C: build scripts compile C for the target. A type-check links nothing, so the
#     compiler and ar used for the target only write empty files.
#   - Metal: nothing since GPUI ae352876. Its renderer is a crate of its own there
#     (gpui_renderer_metal), and that crate's build script writes empty shaders in a debug
#     build on a host without Apple's toolchain, which is what a type-check from Linux is.
#   The check runs on a copy of the tree (${ZP_TEST_ROOT}/darwin-src): the tree test.sh uses is
#   never edited.
#
#   - Apple's SDK: three build scripts want it, and each gets a stand-in, because cargo
#     never starts a crate behind a failed build script and does not name it either. Until
#     2026-12-25 they were left to fail, the check said "held back: none", and
#     devtools_bridge, agent_ui and the zed binary had not been looked at: the Mac found a
#     missing import in the first of them.
#       coreaudio-sys    bindgen over scripts/darwin-sdk-stub/coreaudio.h, our declarations
#       webrtc-sys       LK_CUSTOM_WEBRTC at a directory with empty ninja files
#       whisper-rs-sys   a cmake that does nothing; the bindings are the bundled ones
#
# So what it cannot see is what those stand-ins hide: a change in Apple's headers, C and
# Objective-C code, and linking.
#
# Environment: ZP_TEST_ROOT (as test.sh), ZP_TEST_WORKDIR (as test.sh),
# ZP_DARWIN_RUSTUP_HOME (default ${HOME}/.cache/zeo-darwin-rustup).
#
# Exit: 0 every crate compiles · 1 one does not, or was not reached · 2 environment problem.

set -euo pipefail

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# shellcheck source=release/portable/release-patches.sh
source "$(dirname "${BASH_SOURCE[0]}")/../release/portable/release-patches.sh"

TARGET=aarch64-apple-darwin

# Crates the series touches that are not part of a macOS build.
SKIPPED_CRATES=()

# The crates release/macos/build.sh tests on the Mac: their test code is checked too.
TESTED_CRATES=(agent_sandbox devtools_bridge)

usage() {
	sed -n '2,/^# Exit:/p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
	exit 2
}

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

# write_fake_tools <dir>: a C/C++ compiler and an ar that produce empty outputs.
write_fake_tools() {
	local dir="$1"
	mkdir -p "${dir}"
	cat >"${dir}/cc" <<'EOS'
#!/usr/bin/env bash
# Compiles nothing: darwin-check.sh type-checks, and a type-check links no object.
out="" prev=""
for arg in "$@"; do
	case "${arg}" in
	--version | -v) echo "clang version 19.0.0 (darwin-check stub)"; exit 0 ;;
	-E) exit 0 ;;
	esac
	[[ "${prev}" == -o ]] && out="${arg}"
	[[ "${arg}" == -o?* ]] && out="${arg#-o}"
	prev="${arg}"
done
[[ -n "${out}" ]] && : >"${out}"
exit 0
EOS
	cat >"${dir}/ar" <<'EOS'
#!/usr/bin/env bash
# An empty archive for whatever the stub compiler "built".
shift
for arg in "$@"; do
	[[ "${arg}" == *.a ]] && { printf '!<arch>\n' >"${arg}"; exit 0; }
done
exit 0
EOS
	printf '#!/usr/bin/env bash\nexit 0\n' >"${dir}/cmake"
	chmod +x "${dir}/cc" "${dir}/ar" "${dir}/cmake"
}

# libclang_dir: where the newest libclang is, for the bindgen of coreaudio-sys. Gentoo keeps it out of
# the default paths; a desktop's shell has LLVM's bin in PATH, which leads to it, and the lab's container
# has not (2026-12-26: the check stopped there, and git_ui, title_bar and zed were not reached).
libclang_dir() {
	local -a found=(/usr/lib/llvm/*/lib64/libclang.so)
	[[ -e "${found[0]}" ]] || return 0
	printf '%s\n' "${found[@]%/libclang.so}" | sort -V | tail -n 1
}

# write_fake_sdk <dir>: what the build scripts read of Apple's SDK and of the prebuilt WebRTC.
# xcrun goes to a directory of its own, the one that joins PATH: write_fake_tools' cc must not
# shadow the host's.
write_fake_sdk() {
	local dir="$1" header
	for header in AudioUnit/AudioUnit AudioToolbox/AudioToolbox CoreAudio/CoreAudio OpenAL/al \
		OpenAL/alc CoreMIDI/CoreMIDI; do
		mkdir -p "${dir}/usr/include/${header%/*}"
		printf '#include "../coreaudio.h"\n' >"${dir}/usr/include/${header}.h"
	done
	cp "$(dirname "${BASH_SOURCE[0]}")/darwin-sdk-stub/coreaudio.h" "${dir}/usr/include/"
	mkdir -p "${dir}/webrtc/include" "${dir}/webrtc/lib" "${dir}/path"
	: >"${dir}/webrtc/webrtc.ninja"
	: >"${dir}/webrtc/desktop_capture.ninja"
	printf '#!/usr/bin/env bash\nprintf "%%s\\n" "%s"\n' "${dir}" >"${dir}/path/xcrun"
	chmod +x "${dir}/path/xcrun"
}

# not_reached <log> <crate>...: the crates cargo neither checked nor found fresh. Read from the
# rustc lines: "Compiling <crate>" also appears when only the crate's build script was built.
not_reached() {
	local log="$1" crate
	shift
	for crate in "$@"; do
		grep -qE "^ *Fresh ${crate} v|rustc --crate-name [a-z0-9_]+ .*crates/${crate}/src/" "${log}" || printf '%s\n' "${crate}"
	done
}

# series_crates <pf> <src>: the crates under crates/ the series touches and the tree has.
series_crates() {
	local pf="$1" src="$2" crate skip
	sed -n 's#^+++ b/crates/\([a-z0-9_]*\)/.*#\1#p' "${ZP_REPO}/patches/${pf}/"*.patch | sort -u |
		while IFS= read -r crate; do
			for skip in "${SKIPPED_CRATES[@]}"; do
				[[ "${crate}" == "${skip}" ]] && continue 2
			done
			[[ -f "${src}/crates/${crate}/Cargo.toml" ]] && printf '%s\n' "${crate}"
		done
}

# reverse_left_out <pf> <copy> <platform>: reverse, last first, every patch of the series that
# release_patches does not ship on <platform>, so the copy holds that platform's selection.
reverse_left_out() {
	local pf="$1" copy="$2" platform="$3" patch
	local series="${ZP_REPO}/patches/${pf}/series"
	local -a all=() kept=() left_out=()
	mapfile -t all < <(grep -E '^[0-9][^[:space:]]*\.patch$' "${series}")
	mapfile -t kept < <(release_patches "${series}" "${platform}")
	for patch in "${all[@]}"; do
		[[ " ${kept[*]} " == *" ${patch} "* ]] || left_out+=("${patch}")
	done
	local i
	for ((i = ${#left_out[@]} - 1; i >= 0; i--)); do
		patch -R -p1 --no-backup-if-mismatch --quiet -d "${copy}" \
			<"${ZP_REPO}/patches/${pf}/${left_out[i]}" >/dev/null ||
			die 2 "${left_out[i]} does not reverse in ${copy}: cannot isolate the ${platform} selection"
	done
	step "selection: ${#kept[@]} patches for ${platform}, ${#left_out[@]} reversed"
}

main() {
	local pf="" platform=""
	local -a extra=()
	while (($# > 0)); do
		case "$1" in
		--platform)
			platform="${2:?--platform needs a platform}"
			[[ "${platform}" == macos ]] || die 2 "--platform takes macos, got: ${platform}"
			shift
			;;
		--)
			shift
			extra=("$@")
			break
			;;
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
	for tool in rustup rsync; do
		command -v "${tool}" >/dev/null || die 2 "${tool} is not on PATH"
	done

	resolve_version "${pf}"
	local root="${ZP_TEST_ROOT:-${HOME}/.cache/zeo-test}"
	zp_private_dir "${root}" || die 2 "unsafe test root ${root} (set ZP_TEST_ROOT to a directory of your own)"
	local src="${root}/src" copy="${root}/darwin-src" log="${root}/darwin-check.log"
	local workdir="${ZP_TEST_WORKDIR:-${root}/portage/portage/${ZP_CATEGORY_PATH%/*}/${pf}/work}"
	local target_dir="${root}/target-darwin"
	[[ -d "${workdir}/cargo_home" ]] || die 2 "no Portage work directory at ${workdir} -- run test.sh ${pf} first"
	grep -q "path = \"${workdir}/" "${src}/Cargo.toml" 2>/dev/null ||
		die 2 "${src} is not test.sh's tree for ${pf} -- run test.sh ${pf} first"

	# --- the toolchain ------------------------------------------------------------
	local version
	version="$(rustc --version | awk '{print $2}')"
	local rustup_home="${ZP_DARWIN_RUSTUP_HOME:-${HOME}/.cache/zeo-darwin-rustup}"
	zp_private_dir "${rustup_home}" || die 2 "unsafe ZP_DARWIN_RUSTUP_HOME ${rustup_home}"
	local toolchain_bin="${rustup_home}/toolchains/${version}-x86_64-unknown-linux-gnu/bin"
	if [[ ! -d "${rustup_home}/toolchains/${version}-x86_64-unknown-linux-gnu/lib/rustlib/${TARGET}" ]]; then
		step "rustup: Rust ${version} with the ${TARGET} std (once) -> ${rustup_home}"
		RUSTUP_HOME="${rustup_home}" CARGO_HOME="${rustup_home}/cargo" \
			rustup toolchain install "${version}" --profile minimal --target "${TARGET}" --no-self-update ||
			die 2 "rustup could not install Rust ${version} with ${TARGET}"
	fi

	# --- the tree -----------------------------------------------------------------
	step "source: a copy of ${src}"
	rsync -a --delete --exclude target "${src}/" "${copy}/"
	grep -q 'write_placeholder_shaders(&out_dir);' "${copy}/gpui/crates/gpui_renderer_metal/build.rs" ||
		die 2 "gpui_renderer_metal's build script writes no placeholder shaders any more -- check ${copy}/gpui"
	write_fake_tools "${root}/darwin-bin"
	write_fake_sdk "${root}/darwin-sdk"
	[[ -z "${platform}" ]] || reverse_left_out "${pf}" "${copy}" "${platform}"

	local -a crates=() pkgs=() tested=()
	local crate
	mapfile -t crates < <(series_crates "${pf}" "${copy}")
	((${#crates[@]} > 0)) || die 2 "the series touches no crate this tree has"
	for crate in "${crates[@]}"; do pkgs+=(-p "${crate}"); done
	for crate in "${TESTED_CRATES[@]}"; do
		[[ " ${crates[*]} " != *" ${crate} "* ]] || tested+=(-p "${crate}")
	done

	# --- the check ----------------------------------------------------------------
	local target_env="${TARGET//-/_}" rc=0
	local libclang="${LIBCLANG_PATH:-$(libclang_dir)}"
	local -a bindgen_env=()
	[[ -z "${libclang}" ]] || bindgen_env=("LIBCLANG_PATH=${libclang}")
	# -v names the crates that were already fresh, which not_reached needs.
	# RUSTC_WRAPPER is emptied, not unset: a ~/.cargo/config.toml above the tree may name sccache,
	# and sccache refuses the stub compiler.
	darwin_cargo_check() {
		(
			cd "${copy}"
			env RUSTC_WRAPPER= PATH="${toolchain_bin}:${root}/darwin-sdk/path:${PATH}" \
				RUSTC="${toolchain_bin}/rustc" \
				CARGO_HOME="${workdir}/cargo_home" CARGO_TARGET_DIR="${target_dir}" \
				"CC_${target_env}=${root}/darwin-bin/cc" "CXX_${target_env}=${root}/darwin-bin/cc" \
				"AR_${target_env}=${root}/darwin-bin/ar" "CMAKE_${target_env}=${root}/darwin-bin/cmake" \
				SDKROOT="${root}/darwin-sdk" COREAUDIO_SDK_PATH="${root}/darwin-sdk" \
				LK_CUSTOM_WEBRTC="${root}/darwin-sdk/webrtc" "${bindgen_env[@]}" \
				MACOSX_DEPLOYMENT_TARGET=11.0 GGML_NATIVE=OFF WHISPER_DONT_GENERATE_BINDINGS=1 \
				RUSTFLAGS="--cfg tokio_unstable --cap-lints=warn" \
				"${toolchain_bin}/cargo" check -v --offline --keep-going --target "${TARGET}" \
				--message-format short "$@"
		)
	}
	rm -f "${log%.log}-tests.log"
	step "cargo check --target ${TARGET}: ${#crates[@]} crates (log: ${log})"
	darwin_cargo_check "${pkgs[@]}" "${extra[@]}" >"${log}" 2>&1 || rc=$?
	if ((${#tested[@]} > 0)); then
		step "the test code of ${TESTED_CRATES[*]}"
		darwin_cargo_check "${tested[@]}" --tests "${extra[@]}" >"${log%.log}-tests.log" 2>&1 || rc=$?
	fi

	# --- the verdict --------------------------------------------------------------
	# cargo's own status decides. The lists only say where to look.
	local missed
	missed="$(not_reached "${log}" "${crates[@]}" | tr '\n' ' ')"
	if ((rc == 0)) && [[ -z "${missed}" ]]; then
		echo "ok: every crate compiles for ${TARGET}"
		return 0
	fi
	echo "does not compile for ${TARGET} (cargo exit ${rc}):" >&2
	# shellcheck disable=SC2016 # the backticks are cargo's, matched literally
	grep -hE '^[^ ]+\.rs:[0-9]+:[0-9]+: error|^error: failed to run custom build command for `' \
		"${log}" "${log%.log}-tests.log" 2>/dev/null | sort -u | sed 's/^/  /' >&2 || true
	[[ -z "${missed}" ]] || echo "not reached, so not checked: ${missed}" >&2
	return 1
}

main "$@"
