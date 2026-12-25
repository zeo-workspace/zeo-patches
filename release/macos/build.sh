#!/usr/bin/env bash
# Build Zeo for macOS (arm64) from an input tarball scripts/release-macos.sh staged -- on the
# GitHub runner of zeo's macos-build workflow (hub docs/ZEO-PLATFORMS-PROPOSAL.md, M3), the one
# remote step: the Xcode/SDK licence restricts the SDK to Apple hardware, and there is no Mac here.
#
#     bash build.sh <out-dir>
#
# Run from the tarball's root, which holds this script, build-inputs.lock, BUILD-ENV (written by
# release-macos.sh: PVR, PV, ZED_COMMIT, KEKKAI_VERSION, KEKKAI_COMMIT), src/ (the Zed tree, the
# macOS patch selection applied) and kekkai/ (the kekkai tree, its series applied).
#
# Steps: check the runner (Darwin arm64, an SDK of 26 or newer, as script/bundle-mac requires);
# fetch and check the pinned inputs; install cargo-bundle and cargo-about pinned, so bundle-mac
# never installs its own; build and test kekkai; test the crates whose macOS paths no Linux run
# exercises (agent_sandbox, devtools_bridge); run bundle-mac for the zeo channel (0315), which
# signs ad hoc -- D4: unsigned; write the artefacts, build-info.txt and SHA256SUMS.
#
# A failed test ends the run at its end, not where it happens: GitHub gave a Mac in one of four
# tries (2026-12-23), and that one stopped at a kekkai test, before anything of Zeo was compiled.
#
# It never publishes: the workflow uploads <out-dir> as an artifact, and promoting it to a release
# asset is a separate, local, asked-for step. Written for macOS's bash 3.2 as well.
#
# Exit: 0 built · 1 a step or a check failed · 2 the runner or the tarball is not what it needs.

set -euo pipefail

log() { printf 'release-macos-build event=%s\n' "$*"; }
die() {
	local code=$1
	shift
	printf 'release-macos-build: error: %s\n' "$*" >&2
	exit "${code}"
}

# cargo-bundle as Zed's fork, at the head of its zed-deploy branch (2025-03-25): bundle-mac only
# checks the version string and would otherwise install the branch, unpinned.
CARGO_BUNDLE_REV=2be2669972dff3ddd4daf89a2cb29d2d06cad7c7
CARGO_BUNDLE_VERSION="cargo-bundle v0.6.1-zed"
# script/generate-licenses' own pin; installed here with --locked.
CARGO_ABOUT_VERSION=0.8.2

# env_value <key> -- one KEY=VALUE line of BUILD-ENV, never sourced: the file is data.
env_value() {
	local value
	value="$(grep -E "^$1=[A-Za-z0-9._+-]+$" BUILD-ENV | head -n 1 | cut -d= -f2-)"
	[[ -n "${value}" ]] || die 2 "BUILD-ENV has no valid $1"
	printf '%s' "${value}"
}

main() {
	local out=${1:?usage: build.sh <out-dir>}
	[[ -f BUILD-ENV && -d src && -d kekkai && -f build-inputs.lock ]] ||
		die 2 "run from the tarball's root (BUILD-ENV, src/, kekkai/, build-inputs.lock)"
	[[ "$(uname -s)" == Darwin && "$(uname -m)" == arm64 ]] || die 2 "needs macOS on arm64"
	local root pvr pv zed_commit kekkai_version kekkai_commit
	root="$(pwd)"
	pvr="$(env_value PVR)"
	pv="$(env_value PV)"
	zed_commit="$(env_value ZED_COMMIT)"
	kekkai_version="$(env_value KEKKAI_VERSION)"
	kekkai_commit="$(env_value KEKKAI_COMMIT)"
	mkdir -p "${out}"
	out="$(cd "${out}" && pwd)"

	select_sdk
	fetch_inputs "${root}/inputs"
	install_tools

	local failed=""
	log "kekkai-build version=${kekkai_version}"
	(cd kekkai && cargo build --release --locked) || die 1 "kekkai did not build"
	(cd kekkai && cargo test --locked --no-fail-fast) || failed+=" kekkai"
	local kekkai_tar="kekkai-${kekkai_version}-aarch64-apple-darwin.tar.xz"
	tar -cJf "${out}/${kekkai_tar}" -C kekkai/target/release kekkai

	# Tests find Zed's assets from the checkout's root, which they know by its .git. The tarball has
	# none: without this, 237 tests failed for that alone (2026-12-25). Gone again before the bundle.
	log "zeo-tests crates=agent_sandbox,devtools_bridge"
	mkdir -p src/.git
	(cd src && cargo test --locked --no-fail-fast -p agent_sandbox -p devtools_bridge) ||
		failed+=" agent_sandbox/devtools_bridge"
	rm -rf src/.git

	log "bundle version=${pvr}"
	(cd src && RELEASE_VERSION="${pvr}" LK_CUSTOM_WEBRTC="${root}/inputs/webrtc/mac-arm64-release" \
		script/bundle-mac aarch64-apple-darwin) || die 1 "script/bundle-mac failed"
	local dmg="src/target/aarch64-apple-darwin/release/Zeo-aarch64.dmg"
	[[ -s "${dmg}" ]] || die 1 "bundle-mac left no ${dmg}"
	local zeo_dmg="Zeo-${pvr}-aarch64.dmg"
	cp "${dmg}" "${out}/${zeo_dmg}"

	{
		printf 'pvr=%s\nversion=%s\nzed_commit=%s\nkekkai=%s %s\n' \
			"${pvr}" "${pv}" "${zed_commit}" "${kekkai_version}" "${kekkai_commit}"
		printf 'macos=%s\n' "$(sw_vers -productVersion)"
		printf 'xcode=%s\n' "$(xcodebuild -version | tr '\n' ' ')"
		printf 'sdk=%s\n' "$(xcrun --sdk macosx --show-sdk-version)"
		printf 'rustc=%s\n' "$(cd src && rustc --version)"
		printf 'signing=ad hoc (unsigned, D4)\n'
	} >"${out}/build-info.txt"
	(cd "${out}" && shasum -a 256 "${zeo_dmg}" "${kekkai_tar}" build-info.txt >"SHA256SUMS-macos-${pvr}")
	log "done out=${out}"
	ls -la "${out}"
	[[ -z "${failed}" ]] || die 1 "it all built, but tests failed:${failed}"
}

# select_sdk -- bundle-mac needs a macOS SDK of 26 or newer; pick the newest Xcode 26+ when the
# selected one is older. Nothing to pick is an environment problem, not a build failure.
select_sdk() {
	local sdk
	sdk="$(xcrun --sdk macosx --show-sdk-version)"
	if ((${sdk%%.*} < 26)); then
		local xcode
		xcode="$(find /Applications -maxdepth 1 -name 'Xcode_2[6-9]*.app' | sort -V | tail -n 1)"
		[[ -n "${xcode}" ]] || die 2 "SDK ${sdk} is older than 26 and no Xcode 26+ is installed"
		DEVELOPER_DIR="${xcode}/Contents/Developer"
		export DEVELOPER_DIR
		sdk="$(xcrun --sdk macosx --show-sdk-version)"
	fi
	log "sdk version=${sdk} path=$(xcrun --sdk macosx --show-sdk-path)"
}

# fetch_inputs <dir> -- download each pinned input, check it, unpack the WebRTC build.
fetch_inputs() {
	local dir=$1 name url sum
	mkdir -p "${dir}"
	while IFS=$'\t' read -r name url sum; do
		case "${name}" in '' | \#*) continue ;; esac
		curl -fsSL --retry 3 -o "${dir}/${name}" "${url}" || die 1 "downloading ${name} failed"
		echo "${sum}  ${dir}/${name}" | shasum -a 256 -c --status || die 1 "hash mismatch: ${name}"
	done <build-inputs.lock
	mkdir -p "${dir}/webrtc"
	unzip -q "${dir}/webrtc-mac-arm64-release.zip" -d "${dir}/webrtc"
	[[ -d "${dir}/webrtc/mac-arm64-release" ]] || die 1 "the WebRTC archive has no mac-arm64-release/"
	log "inputs-checked"
}

install_tools() {
	cargo install --locked --git https://github.com/zed-industries/cargo-bundle.git \
		--rev "${CARGO_BUNDLE_REV}" cargo-bundle
	[[ "$(cargo -q bundle --help 2>&1 | head -n 1)" == "${CARGO_BUNDLE_VERSION}" ]] ||
		die 1 "cargo-bundle at ${CARGO_BUNDLE_REV} is not ${CARGO_BUNDLE_VERSION}: bundle-mac would install its own"
	cargo install --locked "cargo-about@${CARGO_ABOUT_VERSION}"
	log "tools cargo-bundle=${CARGO_BUNDLE_REV} cargo-about=${CARGO_ABOUT_VERSION}"
}

main "$@"
