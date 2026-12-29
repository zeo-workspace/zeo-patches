#!/usr/bin/env bash
# series_without (scripts/series-without.sh): the series minus a group drops that group and the
# combined groups that need it (kyomei-kekkai with kekkai), and those whose `@needs` names it, keeps
# hyphenated single groups and the ungrouped head in order, and refuses a group the series does not have.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="${ZP_REPO:-$(cd "${here}/../.." && pwd)}"
script="${repo}/scripts/series-without.sh"
[[ -f "${script}" ]] || {
	echo "FAIL: ${script} not found" >&2; exit 1
}

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

cat >"${tmp}/series" <<'SERIES'
0001-base.patch
# @feature: claude-agent-acp-plus
0035-plus.patch
# @feature: kekkai
0057-jail.patch
# @feature: kyomei
0219-accounts.patch
# @feature: kyomei-kekkai
0218-jail-account.patch
# @feature: browser-extension
0058-browser.patch
# @feature: azukari
0270-azukari.patch
# @feature: azukari-kekkai
0271-azukari-jail.patch
# @feature: remote-access
# @needs: kekkai, browser-extension
# @platform: linux
0679-phone.patch
# @feature: phone-voice
# @needs: remote-access
0700-phone-voice.patch
SERIES

# shellcheck source=scripts/series-without.sh
source "${script}"
fail=0
check() {
	local label=$1 want=$2 got
	got="$(series_without "${tmp}/series" "$3" | tr '\n' ' ')"
	if [[ "${got}" != "${want}" ]]; then
		printf 'FAIL: %s: listed [%s], want [%s]\n' "${label}" "${got}" "${want}" >&2
		fail=1
	fi
}

check "without kekkai" \
	"0001-base.patch 0035-plus.patch 0219-accounts.patch 0058-browser.patch 0270-azukari.patch " kekkai
check "without kyomei" \
	"0001-base.patch 0035-plus.patch 0057-jail.patch 0058-browser.patch 0270-azukari.patch 0271-azukari-jail.patch 0679-phone.patch 0700-phone-voice.patch " kyomei
check "without two groups" \
	"0001-base.patch 0035-plus.patch 0057-jail.patch 0219-accounts.patch 0218-jail-account.patch " browser-extension,azukari
check "without nothing" \
	"0001-base.patch 0035-plus.patch 0057-jail.patch 0219-accounts.patch 0218-jail-account.patch 0058-browser.patch 0270-azukari.patch 0271-azukari-jail.patch 0679-phone.patch 0700-phone-voice.patch " ""
check "without a group that another needs, which a third needs" \
	"0001-base.patch 0035-plus.patch 0057-jail.patch 0219-accounts.patch 0218-jail-account.patch 0270-azukari.patch 0271-azukari-jail.patch " browser-extension

if series_without "${tmp}/series" kekai >/dev/null 2>&1; then
	echo "FAIL: an unknown group (typo 'kekai') was accepted" >&2
	fail=1
fi
printf '# @feature: a\n# @needs: kekai\n0001-a.patch\n' >"${tmp}/typo"
if series_without "${tmp}/typo" a >/dev/null 2>&1; then
	echo "FAIL: a group that needs an unknown one (typo 'kekai') was accepted" >&2
	fail=1
fi
((fail == 0)) || exit 1
echo "PASS: groups, their combined groups and those that need them dropped, the rest kept in order, a typo refused"
