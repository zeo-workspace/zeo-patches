#!/usr/bin/env bash
# Point a prepared Zed tree's workspace at the GPUI unpacked inside it.
#
#     gpui-in-tree.sh <tree>
#
# Since Zed 2b464f8ca (2026-12-09) GPUI is a git dependency on
# zed-industries/gpui. The series patches six of its crates, so prepare-tree.sh
# (and the ebuild's src_prepare) put the pinned revision at <tree>/gpui, and
# patch 0314 turns the git dependencies into path dependencies on it. This is
# how that patch's diff is made, and remade: its Cargo.toml and Cargo.lock hunks
# carry the pinned `rev`, so every GPUI bump conflicts there, and the answer is
# to run this on the new baseline and commit, not to resolve by hand.
#
# Three edits, all textual and all checked:
#   Cargo.toml   every `git = "https://github.com/zed-industries/gpui", rev = "…"`
#                becomes `path = "gpui/crates/<crate>"`;
#   Cargo.toml   `exclude = ["gpui"]` in [workspace]: GPUI is a workspace of its
#                own, and a path dependency inside this directory would otherwise
#                be claimed as a member of this one;
#   Cargo.lock   the GPUI packages lose their `source` line, which is how cargo
#                records a path dependency -- the release builds run --locked.
#
# Exit: 0 rewritten · 1 the tree does not look as expected · 2 usage.

set -euo pipefail

GPUI_URL='https://github.com/zed-industries/gpui'

die() {
	printf 'gpui-in-tree: %s\n' "$2" >&2
	exit "$1"
}

(($# == 1)) || die 2 "usage: ${0##*/} <tree>"
tree="$1"
[[ -f "${tree}/Cargo.toml" && -f "${tree}/Cargo.lock" ]] || die 2 "no Cargo.toml and Cargo.lock in ${tree}"
[[ -f "${tree}/gpui/Cargo.toml" ]] || die 1 "no GPUI at ${tree}/gpui (prepare-tree.sh puts it there)"

before="$(grep -c "git = \"${GPUI_URL}\", rev = \"[0-9a-f]\{40\}\"" "${tree}/Cargo.toml" || true)"
((before > 0)) || die 1 "Cargo.toml names no ${GPUI_URL} dependency"

# Each crate's directory is looked up, not assumed: derive_refineable lives
# under refineable/. Since GPUI 66c3bc71 (Zed 3eac46f5, 2026-12-11) some
# dependencies are renamed packages -- `http_client = { package =
# "gpui_http_client", git = ... }` -- so the crate is looked up by its package
# name when the entry gives one, and the `package =` key is kept.
while IFS=' ' read -r name pkg; do
	dir="$(grep -lx "name = \"${pkg}\"" "${tree}"/gpui/crates/*/Cargo.toml "${tree}"/gpui/crates/*/*/Cargo.toml 2>/dev/null | head -n1)"
	[[ -n "${dir}" ]] || die 1 "GPUI has no crate named ${pkg}"
	dir="$(dirname "${dir}")"
	dir="${dir#"${tree}/"}"
	sed -i "/^${name} = { /s|git = \"${GPUI_URL}\", rev = \"[0-9a-f]\{40\}\"|path = \"${dir}\"|" "${tree}/Cargo.toml"
done < <(sed -n \
	-e "s|^\([A-Za-z0-9_-]*\) = { package = \"\([A-Za-z0-9_-]*\)\", git = \"${GPUI_URL}\", rev = .*|\1 \2|p" \
	-e "s|^\([A-Za-z0-9_-]*\) = { git = \"${GPUI_URL}\", rev = .*|\1 \1|p" \
	"${tree}/Cargo.toml")

if grep -q "${GPUI_URL}" "${tree}/Cargo.toml"; then
	die 1 "Cargo.toml still names ${GPUI_URL} after the rewrite"
fi

grep -q '^exclude = \["gpui"\]$' "${tree}/Cargo.toml" ||
	sed -i '0,/^resolver = "2"$/s//resolver = "2"\nexclude = ["gpui"]/' "${tree}/Cargo.toml"
grep -q '^exclude = \["gpui"\]$' "${tree}/Cargo.toml" || die 1 "[workspace] has no 'resolver = \"2\"' line to add exclude after"

sed -i "\|^source = \"git+${GPUI_URL}?rev=[0-9a-f]\{40\}#[0-9a-f]\{40\}\"\$|d" "${tree}/Cargo.lock"
if grep -q "${GPUI_URL}" "${tree}/Cargo.lock"; then
	die 1 "Cargo.lock still names ${GPUI_URL} after the rewrite"
fi

printf 'gpui-in-tree: %d dependencies now read from %s/gpui\n' "${before}" "${tree}"
