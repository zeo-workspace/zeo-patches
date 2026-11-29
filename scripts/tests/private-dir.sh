#!/usr/bin/env bash
# Finding Z4 of the 0.31.0 security review: the build and release scripts used fixed names under
# the shared /var/tmp, and `mkdir -p` accepts a directory someone else made first. This checks
# zp_private_dir (scripts/private-dir.sh) on fixtures, and that no script still defaults to one
# of those names.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="${ZP_REPO:-$(cd "${here}/../.." && pwd)}"
fail() {
	echo "FAIL: $*" >&2
	exit 1
}

# The defaults first: this half fails on the scripts as they were.
for script in scripts/test.sh scripts/release-windows.sh release/windows/guest.sh \
	release/windows/build-answers.sh; do
	[[ -f "${repo}/${script}" ]] || fail "${script} not found"
	if grep -nE '(:-|=)"?/var/tmp/zeo' "${repo}/${script}"; then
		fail "${script} still defaults to a fixed name under /var/tmp"
	fi
	grep -q 'zp_private_dir' "${repo}/${script}" || fail "${script} does not check its directory"
done

lib="${repo}/scripts/private-dir.sh"
[[ -f "${lib}" ]] || fail "${lib} not found"
# shellcheck source=scripts/private-dir.sh
source "${lib}"

tmp="$(mktemp -d)"
trap 'chmod -R u+rwx "${tmp}" 2>/dev/null; rm -rf "${tmp}"' EXIT

# A missing directory is made, with its parents, and is 0700.
zp_private_dir "${tmp}/new/deeper" 2>/dev/null || fail "a missing directory was not created"
[[ "$(stat -c '%a' "${tmp}/new/deeper")" == 700 ]] || fail "a new directory is not 0700"

# One of ours that only we can write is accepted as it is.
mkdir -m 0755 "${tmp}/mine"
zp_private_dir "${tmp}/mine" 2>/dev/null || fail "our own 0755 directory was refused"

# Writable by group or others: someone else could plant files in it.
mkdir "${tmp}/open" && chmod 0777 "${tmp}/open"
if zp_private_dir "${tmp}/open" 2>"${tmp}/err"; then fail "a 0777 directory was accepted"; fi
grep -q 'writable by group or others' "${tmp}/err" || fail "no reason for the 0777 refusal"
mkdir "${tmp}/group" && chmod 0770 "${tmp}/group"
if zp_private_dir "${tmp}/group" 2>/dev/null; then fail "a group-writable directory was accepted"; fi

# A symlink can point anywhere, even at a directory of ours.
ln -s "${tmp}/mine" "${tmp}/link"
if zp_private_dir "${tmp}/link" 2>"${tmp}/err"; then fail "a symlink was accepted"; fi
grep -q 'symlink' "${tmp}/err" || fail "no reason for the symlink refusal"

# Not a directory at all.
: >"${tmp}/file"
if zp_private_dir "${tmp}/file" 2>/dev/null; then fail "a regular file was accepted"; fi

# A parent others can write, without the sticky bit, lets them rename ours away and put theirs in.
mkdir "${tmp}/shared" && chmod 0777 "${tmp}/shared"
mkdir -m 0700 "${tmp}/shared/ours"
if zp_private_dir "${tmp}/shared/ours" 2>"${tmp}/err"; then
	fail "a directory under a non-sticky world-writable parent was accepted"
fi
grep -q 'not sticky' "${tmp}/err" || fail "no reason for the parent refusal"
# The same parent with the sticky bit, as /var/tmp has, is fine.
chmod 1777 "${tmp}/shared"
zp_private_dir "${tmp}/shared/ours" 2>/dev/null || fail "a directory under a sticky parent was refused"

echo "PASS: zp_private_dir and the script defaults"
