#!/usr/bin/env bash
# Stage the input tarball of a Zeo macOS (arm64) build -- the host half of the platforms
# proposal's M3 (hub docs/ZEO-PLATFORMS-PROPOSAL.md). The build itself runs on a GitHub macOS
# runner (zeo's .github/workflows/macos-build.yml): the Xcode/SDK licence restricts the SDK to
# Apple hardware, and there is no Mac here. Everything that can be decided here is, so the
# runner only fetches its pinned inputs, compiles, tests and bundles.
#
#     release-macos.sh <PF> --kekkai <prepared kekkai tree>
#
#   1. the CHANGELOG gate, as release-windows.sh
#   2. the Zed archive and the pinned GPUI from DISTDIR, the release's patch selection for macOS
#      (release/portable/release-patches.sh: every default group whose @platform names macos),
#      the brand PNGs from the overlay's files/ (cargo-bundle makes the .icns from them, 0315),
#      RELEASE_CHANNEL=zeo -> src/
#   3. kekkai's tree at its `series` branch (git archive: what is committed, nothing else) ->
#      kekkai/
#   4. release/macos/build.sh and build-inputs.lock, and BUILD-ENV (data, never sourced)
#   5. one tarball and its sha256, in ${ZP_MACOS_DIR:-~/.cache/zeo-mac/release}/<PF>/
#
# It never publishes. The tarball reaches the runner only once the operator, asked, uploads it
# where the workflow can fetch it; the workflow checks it against the sha256 printed here.
#
# Exit: 0 written · 1 a step or a check failed · 2 environment problem.

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
# shellcheck source=release/portable/release-patches.sh
source "$(dirname "${BASH_SOURCE[0]}")/../release/portable/release-patches.sh"

log() { printf 'release-macos event=%s\n' "$*"; }

main() {
	local pf="" kekkai=""
	while (($# > 0)); do
		case "$1" in
		--kekkai)
			kekkai="${2:?--kekkai needs a prepared kekkai tree}"
			shift
			;;
		-*) die 2 "unknown option: $1" ;;
		*) pf="$1" ;;
		esac
		shift
	done
	[[ -n "${pf}" && -n "${kekkai}" ]] || die 2 "usage: release-macos.sh <PF> --kekkai <prepared kekkai tree>"
	resolve_version "${pf}"
	local chain
	chain="$(_zp_chain_root)"
	export ZP_CHANGELOG="${ZP_CHANGELOG:-${chain}/zeo/CHANGELOG.md}"
	local changelog_status=0
	bash "$(dirname "${BASH_SOURCE[0]}")/check-changelog.sh" "${pf}" || changelog_status=$?
	case "${changelog_status}" in
	0) ;;
	1) die 1 "refusing to stage ${pf}: write its CHANGELOG.md section first (zeo/docs/RELEASING.md)" ;;
	*) die 2 "cannot check the changelog for ${pf}" ;;
	esac

	local pvr="${pf#zeo-}" pv
	pv="${pvr%-r[0-9]*}"
	local here="${ZP_REPO}/release/macos"
	local macos_dir="${ZP_MACOS_DIR:-${HOME}/.cache/zeo-mac/release}"
	zp_private_dir "${macos_dir}" || die 2 "unsafe ZP_MACOS_DIR ${macos_dir}"
	local root="${macos_dir}/${pf}"
	local patches="${ZP_REPO}/patches/${pf}"
	local files="${ZP_OVERLAY}/${ZP_CATEGORY_PATH}/files"

	[[ -f "${ZP_DISTFILE}" ]] || die 2 "Zed archive missing: ${ZP_DISTFILE} (ebuild ... fetch first)"
	[[ -z "${ZP_GPUI_DISTFILE}" || -f "${ZP_GPUI_DISTFILE}" ]] ||
		die 2 "GPUI archive missing: ${ZP_GPUI_DISTFILE} (ebuild ... fetch first)"
	[[ -f "${patches}/series" ]] || die 2 "no series: ${patches}/series"
	[[ -f "${files}/app-icon-zeo.png" && -f "${files}/app-icon-zeo@2x.png" ]] || die 2 "icons missing from ${files}"
	git -C "${kekkai}" rev-parse --verify -q series >/dev/null ||
		die 2 "${kekkai} has no series branch (kekkai/scripts/verify.sh prepares one)"
	local kekkai_commit kekkai_version
	kekkai_commit="$(git -C "${kekkai}" rev-parse series)"
	kekkai_version="$(git -C "${kekkai}" show series:Cargo.toml | sed -n 's/^version = "\([^"]*\)"$/\1/p' | head -n 1)"
	[[ "${kekkai_version}" =~ ^[0-9]+\.[0-9]+\.[0-9]+ ]] || die 2 "no version in ${kekkai}'s Cargo.toml"
	grep -q '^name = "kekkai"$' <<<"$(git -C "${kekkai}" show series:Cargo.toml)" ||
		die 2 "${kekkai}'s series branch is not renamed to kekkai (kekkai-rename missing?)"

	local stage="${root}/zeo-src-${pvr}-macos"
	rm -rf "${stage}"
	mkdir -p "${stage}/src" "${stage}/kekkai"
	log "preparing-tree dir=${stage}/src"
	tar -xzf "${ZP_DISTFILE}" -C "${stage}/src" --strip-components=1
	# The pinned GPUI goes inside the tree before the series, as the ebuild does (0314).
	if [[ -n "${ZP_GPUI_DISTFILE}" ]]; then
		mkdir "${stage}/src/gpui"
		tar -xzf "${ZP_GPUI_DISTFILE}" -C "${stage}/src/gpui" --strip-components=1
	fi
	local applied=() patch
	while IFS= read -r patch; do
		(cd "${stage}/src" && patch -p1 --no-backup-if-mismatch --quiet <"${patches}/${patch}") ||
			die 1 "${patch} does not apply"
		applied+=("${patch}")
	done < <(release_patches "${patches}/series" macos)
	log "series-applied count=${#applied[@]}"
	cp "${files}/app-icon-zeo.png" "${files}/app-icon-zeo@2x.png" "${stage}/src/crates/zed/resources/"
	echo "zeo" >"${stage}/src/crates/zed/RELEASE_CHANNEL"
	# Seconds here instead of a failed compile on the runner: Linux never runs sql!'s SQLite check.
	python3 -I "${ZP_REPO}/scripts/check-sql-tokens.py" "${stage}/src" ||
		die 1 "a sql!/query! body has a numeric literal glued to an identifier (list above)"

	git -C "${kekkai}" archive --format=tar series | tar -xf - -C "${stage}/kekkai"
	log "kekkai version=${kekkai_version} commit=${kekkai_commit}"

	install -m 0755 "${here}/build.sh" "${stage}/build.sh"
	install -m 0644 "${here}/build-inputs.lock" "${stage}/build-inputs.lock"
	printf 'PVR=%s\nPV=%s\nZED_COMMIT=%s\nKEKKAI_VERSION=%s\nKEKKAI_COMMIT=%s\n' \
		"${pvr}" "${pv}" "${ZP_COMMIT}" "${kekkai_version}" "${kekkai_commit}" >"${stage}/BUILD-ENV"
	printf '%s\n' "${applied[@]}" >"${stage}/PATCHES"

	local tarball="${root}/zeo-src-${pvr}-macos.tar.gz"
	tar -czf "${tarball}" -C "${root}" "zeo-src-${pvr}-macos"
	rm -rf "${stage}"
	local sum
	sum="$(sha256sum "${tarball}" | cut -d' ' -f1)"
	printf '%s  %s\n' "${sum}" "$(basename "${tarball}")" >"${tarball}.sha256"
	log "written tarball=${tarball} sha256=${sum} patches=${#applied[@]}"
	printf '\nNext, each step only on the operator'"'"'s yes:\n'
	printf '  1. upload %s where the runner can fetch it\n' "$(basename "${tarball}")"
	printf '  2. run zeo'"'"'s macos-build workflow with src_url=<that URL> src_sha256=%s\n' "${sum}"
}

main "$@"
