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
#   - Metal: gpui_platform_apple (gpui_apple until GPUI 66c3bc71) compiles its shaders
#     with Apple's toolchain unless the runtime_shaders feature is on, so it is turned on in a copy of the tree
#     (${ZP_TEST_ROOT}/darwin-src); the tree test.sh uses is never edited.
#
# What it cannot reach, and leaves to the runner (EXPECTED_BUILD_FAILURES below):
# bindgen against the macOS SDK headers, the prebuilt macOS WebRTC, CMake builds, and
# so the crates that depend on them -- among them the `zed` binary.
#
# Environment: ZP_TEST_ROOT (as test.sh), ZP_TEST_WORKDIR (as test.sh),
# ZP_DARWIN_RUSTUP_HOME (default ${HOME}/.cache/zeo-darwin-rustup).
#
# Exit: 0 every reachable crate compiles · 1 a Rust error, or a build script failed that
# is not expected · 2 environment problem.

set -euo pipefail

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# shellcheck source=release/portable/release-patches.sh
source "$(dirname "${BASH_SOURCE[0]}")/../release/portable/release-patches.sh"

TARGET=aarch64-apple-darwin

# Crates the series touches that are not part of a macOS build, or that only build with
# Apple's SDK. Each line says which.
SKIPPED_CRATES=(
	zed          # the binary: needs coreaudio-sys, webrtc-sys, whisper-rs-sys
	voice_input  # whisper-rs-sys (CMake) and coreaudio-sys (bindgen + SDK headers)
	secret_vault # oo7 (Secret Service), Linux only until M8 (Keychain)
)

# Build scripts that need what Linux cannot give a macOS target. Any other failing build
# script fails the check.
EXPECTED_BUILD_FAILURES=(coreaudio-sys webrtc-sys whisper-rs-sys)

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
	chmod +x "${dir}/cc" "${dir}/ar"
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
	step "source: a copy of ${src} with gpui_platform_apple's runtime_shaders on"
	rsync -a --delete --exclude target "${src}/" "${copy}/"
	local gpui_apple="${copy}/gpui/crates/gpui_platform_apple/Cargo.toml"
	grep -q '^default = \[\]' "${gpui_apple}" ||
		die 2 "gpui_platform_apple's default features are not empty any more -- check ${gpui_apple}"
	sed -i 's/^default = \[\]/default = ["runtime_shaders"]/' "${gpui_apple}"
	# Its build script does its work only when the HOST is an Apple one, so from Linux it
	# writes nothing and metal_renderer.rs's include_str! of the stitched shader source finds
	# no file. A type-check needs the file, not its contents: an empty one.
	local build_rs="${copy}/gpui/crates/gpui_platform_apple/build.rs"
	grep -qx '    apple_build::run();' "${build_rs}" ||
		die 2 "gpui_platform_apple's build.rs changed shape -- check ${build_rs}"
	sed -i 's|^    apple_build::run();$|&\
    #[cfg(not(any(target_os = "macos", target_os = "ios")))]\
    std::fs::write(std::path::Path::new(\&std::env::var("OUT_DIR").unwrap()).join("stitched_shaders.metal"), "").unwrap();|' "${build_rs}"
	write_fake_tools "${root}/darwin-bin"
	[[ -z "${platform}" ]] || reverse_left_out "${pf}" "${copy}" "${platform}"

	local -a pkgs=()
	local crate
	while IFS= read -r crate; do pkgs+=(-p "${crate}"); done < <(series_crates "${pf}" "${copy}")
	((${#pkgs[@]} > 0)) || die 2 "the series touches no crate this tree has"

	# --- the check ----------------------------------------------------------------
	step "cargo check --target ${TARGET}: $((${#pkgs[@]} / 2)) crates (log: ${log})"
	local target_env="${TARGET//-/_}" rc=0
	(
		cd "${copy}"
		env -u RUSTC_WRAPPER PATH="${toolchain_bin}:${PATH}" RUSTC="${toolchain_bin}/rustc" \
			CARGO_HOME="${workdir}/cargo_home" CARGO_TARGET_DIR="${target_dir}" \
			"CC_${target_env}=${root}/darwin-bin/cc" "CXX_${target_env}=${root}/darwin-bin/cc" \
			"AR_${target_env}=${root}/darwin-bin/ar" SDKROOT="${root}/darwin-bin" \
			MACOSX_DEPLOYMENT_TARGET=11.0 GGML_NATIVE=OFF WHISPER_DONT_GENERATE_BINDINGS=1 \
			RUSTFLAGS="--cfg tokio_unstable --cap-lints=warn" \
			"${toolchain_bin}/cargo" check --offline --keep-going --target "${TARGET}" \
			"${pkgs[@]}" --message-format short "${extra[@]}"
	) >"${log}" 2>&1 || rc=$?

	# --- the verdict --------------------------------------------------------------
	local -a errors=() unexpected=()
	mapfile -t errors < <(grep -E '^[^ ]+\.rs:[0-9]+:[0-9]+: error' "${log}" | sort -u)
	local failed expected
	# shellcheck disable=SC2016 # the backticks are cargo's, matched literally
	while IFS= read -r failed; do
		for expected in "${EXPECTED_BUILD_FAILURES[@]}"; do
			[[ "${failed}" == "${expected}" ]] && continue 2
		done
		unexpected+=("${failed}")
	done < <(sed -n 's/.*failed to run custom build command for `\([a-z0-9_-]*\) v.*/\1/p' "${log}" | sort -u)

	if ((${#errors[@]} == 0 && ${#unexpected[@]} == 0)); then
		if ((rc != 0)); then
			# A crate held back only by an expected build failure is not a finding, but
			# it was not checked either: say which, so a pass is never read as full.
			local blocked
			# shellcheck disable=SC2016 # the backticks are cargo's, matched literally
			blocked="$(sed -n 's/^error: could not compile `\([a-z0-9_-]*\)`.*/\1/p' "${log}" | sort -u | tr '\n' ' ')"
			echo "ok: no Rust error; held back by the SDK-only build scripts: ${blocked:-none}"
		else
			echo "ok: every crate compiles for ${TARGET}"
		fi
		return 0
	fi
	if ((${#unexpected[@]} > 0)); then
		echo "build scripts that failed and are not expected: ${unexpected[*]}" >&2
	fi
	if ((${#errors[@]} > 0)); then
		echo "Rust errors for ${TARGET}:" >&2
		printf '  %s\n' "${errors[@]}" >&2
	fi
	return 1
}

main "$@"
