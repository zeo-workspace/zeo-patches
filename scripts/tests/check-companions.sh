#!/usr/bin/env bash
# check-companions.sh on fixtures: an ebuild that asks too little of one of the
# workspace's own packages is named, with the floor and the patch that needs it
# (hub proposal §6.83). The last half checks the real table's shape.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo="${ZP_REPO:-$(cd "${here}/../.." && pwd)}"
check="${repo}/scripts/check-companions.sh"
fail() {
	echo "FAIL: $*" >&2
	exit 1
}

tmp="$(mktemp -d)"
trap 'rm -rf "${tmp}"' EXIT

cat >"${tmp}/table" <<'EOF'
# a comment, then a blank line

app-crypt/kyomei      0.7.0     0292  both
sys-apps/kekkai       3.7.1-r1  0244  both
www-plugins/zeo-browser 0.3.0   0058  source
EOF

# write_ebuild <name> <RDEPEND lines...>
write_ebuild() {
	local name="$1"
	shift
	{
		echo 'RDEPEND="'
		printf '\t%s\n' "$@"
		echo '"'
	} >"${tmp}/${name}"
}

# run <ebuild> <kind> — the check's output in OUT, its exit in STATUS.
run() {
	STATUS=0
	OUT="$(bash "${check}" --table "${tmp}/table" --ebuild "${tmp}/$1" --kind "$2" 2>&1)" || STATUS=$?
}

# Every floor met, one of them exactly and one by a newer version.
write_ebuild met \
	'kyomei? ( >=app-crypt/kyomei-0.7.0 )' \
	'kekkai? ( || ( >=sys-apps/kekkai-3.7.2 >=sys-apps/ai-jail-3.5.0-r5 ) )' \
	'browser-extension? ( >=www-plugins/zeo-browser-0.3.1 )'
run met source
[[ "${STATUS}" == 0 && -z "${OUT}" ]] || fail "met floors reported: [${STATUS}] ${OUT}"

# A lower version is named with what it asks, what is needed and the patch.
write_ebuild low \
	'kyomei? ( >=app-crypt/kyomei-0.6.0 )' \
	'kekkai? ( >=sys-apps/kekkai-3.7.1-r1 )' \
	'browser-extension? ( >=www-plugins/zeo-browser-0.3.0 )'
run low source
[[ "${STATUS}" == 1 ]] || fail "a low floor exited ${STATUS}"
[[ "${OUT}" == "app-crypt/kyomei: requires >=0.6.0 (needs >=0.7.0, patch 0292)" ]] ||
	fail "a low floor said: ${OUT}"

# A revision counts: 3.7.1 is older than 3.7.1-r1.
write_ebuild revision \
	'>=app-crypt/kyomei-0.7.0' '>=sys-apps/kekkai-3.7.1' '>=www-plugins/zeo-browser-0.3.0'
run revision source
[[ "${STATUS}" == 1 && "${OUT}" == *"sys-apps/kekkai: requires >=3.7.1 (needs >=3.7.1-r1"* ]] ||
	fail "a missing revision passed: [${STATUS}] ${OUT}"

# 0.10.0 is newer than 0.7.0: compared as versions, not as text.
write_ebuild numeric \
	'>=app-crypt/kyomei-0.10.0' '>=sys-apps/kekkai-3.7.1-r1' '>=www-plugins/zeo-browser-0.3.0'
run numeric source
[[ "${STATUS}" == 0 ]] || fail "0.10.0 was read as older than 0.7.0: ${OUT}"

# Required at any version, and not required at all, are two different findings.
write_ebuild unversioned \
	'kyomei? ( app-crypt/kyomei )' '>=sys-apps/kekkai-3.7.1-r1' '>=www-plugins/zeo-browser-0.3.0'
run unversioned source
[[ "${STATUS}" == 1 && "${OUT}" == "app-crypt/kyomei: required at any version (needs >=0.7.0, patch 0292)" ]] ||
	fail "an unversioned dependency said: [${STATUS}] ${OUT}"
write_ebuild absent '>=sys-apps/kekkai-3.7.1-r1' '>=www-plugins/zeo-browser-0.3.0'
run absent source
[[ "${STATUS}" == 1 && "${OUT}" == "app-crypt/kyomei: not a dependency (needs >=0.7.0, patch 0292)" ]] ||
	fail "an absent dependency said: [${STATUS}] ${OUT}"

# A package named twice is judged by its lowest requirement.
write_ebuild twice \
	'>=app-crypt/kyomei-0.7.0' 'test? ( >=app-crypt/kyomei-0.5.0 )' \
	'>=sys-apps/kekkai-3.7.1-r1' '>=www-plugins/zeo-browser-0.3.0'
run twice source
[[ "${STATUS}" == 1 && "${OUT}" == *"requires >=0.5.0"* ]] || fail "the lower of two requirements passed"

# A commented line is not a requirement, and another package's name is not this one's.
write_ebuild lookalike \
	'# >=app-crypt/kyomei-0.7.0' '>=app-crypt/kyomei-bin-0.9.0' \
	'>=sys-apps/kekkai-3.7.1-r1' '>=www-plugins/zeo-browser-0.3.0'
run lookalike source
[[ "${STATUS}" == 1 && "${OUT}" == "app-crypt/kyomei: not a dependency"* ]] ||
	fail "a comment or kyomei-bin counted as kyomei: [${STATUS}] ${OUT}"

# The binary ebuild is not asked for a source-only package.
write_ebuild binary '>=app-crypt/kyomei-0.7.0' '>=sys-apps/kekkai-3.7.1-r1'
run binary binary
[[ "${STATUS}" == 0 ]] || fail "the binary ebuild was asked for a source-only package: ${OUT}"
run binary source
[[ "${STATUS}" == 1 && "${OUT}" == "www-plugins/zeo-browser: not a dependency"* ]] ||
	fail "the source ebuild was not asked for it: [${STATUS}] ${OUT}"

# What the check cannot compare is an environment problem, never a pass.
write_ebuild suffix \
	'>=app-crypt/kyomei-0.7.0_rc1' '>=sys-apps/kekkai-3.7.1-r1' '>=www-plugins/zeo-browser-0.3.0'
run suffix source
[[ "${STATUS}" == 2 && "${OUT}" == *"cannot compare: 0.7.0_rc1"* ]] ||
	fail "a suffixed version was compared: [${STATUS}] ${OUT}"
printf 'app-crypt/kyomei 0.7.0 0292\n' >"${tmp}/table.bad"
STATUS=0
OUT="$(bash "${check}" --table "${tmp}/table.bad" --ebuild "${tmp}/met" --kind source 2>&1)" || STATUS=$?
[[ "${STATUS}" == 2 ]] || fail "a row without its scope exited ${STATUS}"

# --- --breaks: a companion that breaks an older Zeo blocks it (§6.83 step 3).

ov="${tmp}/overlay"
mkdir -p "${ov}/app-crypt/kyomei" "${ov}/sys-apps/kekkai"
printf 'app-crypt/kyomei 0.4.0 0.42.0\n' >"${tmp}/breaks"

# write_companion <atom/name.ebuild> <RDEPEND lines...>
write_companion() {
	local path="${ov}/$1"
	shift
	{
		echo 'RDEPEND="'
		printf '\t%s\n' "$@"
		echo '"'
	} >"${path}"
}

# breaks — the --breaks check over ${ov}: its output in OUT, its exit in STATUS.
breaks() {
	STATUS=0
	OUT="$(bash "${check}" --table "${tmp}/table" --breaks "${tmp}/breaks" --overlay "${ov}" 2>&1)" || STATUS=$?
}

# Older than the row's version: nothing asked. From it on: both blockers, a
# snapshot suffix read as its release, a higher bound passing as blocking more.
write_companion app-crypt/kyomei/kyomei-0.3.0.ebuild 'dev-lang/go'
write_companion app-crypt/kyomei/kyomei-0.4.0.ebuild \
	'!<app-editors/zeo-0.42.0_p20261202' '!<app-editors/zeo-bin-0.42.0'
write_companion app-crypt/kyomei/kyomei-0.10.0.ebuild \
	'!<app-editors/zeo-0.50.0' '!!<app-editors/zeo-bin-0.50.0'
write_companion sys-apps/kekkai/kekkai-3.7.1-r2.ebuild '!sys-apps/ai-jail'
breaks
[[ "${STATUS}" == 0 && -z "${OUT}" ]] || fail "met blockers reported: [${STATUS}] ${OUT}"

# A missing zeo-bin blocker is named; zeo's does not stand for it.
write_companion app-crypt/kyomei/kyomei-0.10.0.ebuild '!<app-editors/zeo-0.50.0'
breaks
[[ "${STATUS}" == 1 &&
	"${OUT}" == "app-crypt/kyomei/kyomei-0.10.0.ebuild: does not block app-editors/zeo-bin below 0.42.0 (breaks from 0.4.0)" ]] ||
	fail "a missing zeo-bin blocker said: [${STATUS}] ${OUT}"

# A bound lower than the table's blocks too little.
write_companion app-crypt/kyomei/kyomei-0.10.0.ebuild \
	'!<app-editors/zeo-0.41.9' '!<app-editors/zeo-bin-0.42.0'
breaks
[[ "${STATUS}" == 1 &&
	"${OUT}" == "app-crypt/kyomei/kyomei-0.10.0.ebuild: blocks app-editors/zeo below 0.41.9 (needs below 0.42.0, breaks from 0.4.0)" ]] ||
	fail "a low blocker said: [${STATUS}] ${OUT}"
write_companion app-crypt/kyomei/kyomei-0.10.0.ebuild \
	'!<app-editors/zeo-0.50.0' '!<app-editors/zeo-bin-0.50.0'

# A blocker with no row is named, in any form; a commented one is not a blocker.
write_companion sys-apps/kekkai/kekkai-3.7.1-r2.ebuild \
	'!sys-apps/ai-jail' '!<=app-editors/zeo-bin-0.40.0' '# !app-editors/zeo'
breaks
[[ "${STATUS}" == 1 &&
	"${OUT}" == "sys-apps/kekkai/kekkai-3.7.1-r2.ebuild: blocks app-editors/zeo-bin with no row in the breaks table" ]] ||
	fail "an unrecorded blocker said: [${STATUS}] ${OUT}"
write_companion sys-apps/kekkai/kekkai-3.7.1-r2.ebuild '!sys-apps/ai-jail'

# An empty table with a clean overlay passes; a malformed row is an environment problem.
printf '# no rows\n' >"${tmp}/breaks"
breaks
[[ "${STATUS}" == 1 && "${OUT}" == *"kyomei-0.4.0.ebuild: blocks app-editors/zeo with no row"* ]] ||
	fail "blockers left after their row went were not named: [${STATUS}] ${OUT}"
rm "${ov}"/app-crypt/kyomei/kyomei-0.{4,10}.0.ebuild
breaks
[[ "${STATUS}" == 0 && -z "${OUT}" ]] || fail "an empty table over a clean overlay: [${STATUS}] ${OUT}"
printf 'app-crypt/kyomei 0.4.0\n' >"${tmp}/breaks"
breaks
[[ "${STATUS}" == 2 ]] || fail "a row without its Zeo version exited ${STATUS}"

# The real breaks table parses (it may have no rows).
real_breaks="${repo}/companions-breaks"
if [[ -f "${real_breaks}" ]]; then
	STATUS=0
	OUT="$(bash "${check}" --table "${repo}/companions" --breaks "${real_breaks}" --overlay "${tmp}/empty-overlay" 2>&1)" || STATUS=$?
	[[ "${STATUS}" == 2 && "${OUT}" == *"no overlay"* ]] || fail "the real breaks table: [${STATUS}] ${OUT}"
	mkdir -p "${tmp}/empty-overlay"
	STATUS=0
	OUT="$(bash "${check}" --table "${repo}/companions" --breaks "${real_breaks}" --overlay "${tmp}/empty-overlay" 2>&1)" || STATUS=$?
	[[ "${STATUS}" == 0 ]] || fail "the real breaks table does not parse: [${STATUS}] ${OUT}"
fi

# --- --carried: the Zed patch compiling the table in carries it unchanged (§6.83 step 4).

# carrier <file> <table> — a format-patch that creates crates/project/companions
# with <table>'s lines, after an unrelated file.
carrier() {
	local out="$1" source="$2" count
	count="$(wc -l <"${source}")"
	{
		printf 'From 0 Mon Sep 17 00:00:00 2001\nSubject: [PATCH] x\n---\n\n'
		printf 'diff --git a/x.rs b/x.rs\nindex 1..2 100644\n--- a/x.rs\n+++ b/x.rs\n@@ -1 +1 @@\n-a\n+b\n'
		printf 'diff --git a/crates/project/companions b/crates/project/companions\nnew file mode 100644\n'
		printf 'index 0000000..1111111\n--- /dev/null\n+++ b/crates/project/companions\n@@ -0,0 +1,%s @@\n' "${count}"
		sed 's/^/+/' "${source}"
	} >"${out}"
}

# carried <patch> — the --carried check against ${tmp}/table: OUT and STATUS.
carried() {
	STATUS=0
	OUT="$(bash "${check}" --table "${tmp}/table" --carried "$1" 2>&1)" || STATUS=$?
}

carrier "${tmp}/same.patch" "${tmp}/table"
carried "${tmp}/same.patch"
[[ "${STATUS}" == 0 && -z "${OUT}" ]] || fail "an identical copy: [${STATUS}] ${OUT}"

sed 's/0\.7\.0/0.6.0/' "${tmp}/table" >"${tmp}/table.stale"
carrier "${tmp}/stale.patch" "${tmp}/table.stale"
carried "${tmp}/stale.patch"
[[ "${STATUS}" == 1 && "${OUT}" == "stale.patch: its crates/project/companions is not the companions table"* ]] ||
	fail "a stale copy: [${STATUS}] ${OUT}"

# A copy edited in place (a second hunk) is not a copy this check can read whole.
{
	cat "${tmp}/same.patch"
	printf '@@ -3,0 +4 @@\n+y\n'
} >"${tmp}/edited.patch"
carried "${tmp}/edited.patch"
[[ "${STATUS}" == 1 && "${OUT}" == *"does not create crates/project/companions in one hunk" ]] ||
	fail "an edited copy: [${STATUS}] ${OUT}"

# A patch that edits the file instead of creating it carries no whole copy.
grep -v '^new file mode' "${tmp}/same.patch" >"${tmp}/modified.patch"
carried "${tmp}/modified.patch"
[[ "${STATUS}" == 1 && "${OUT}" == *"does not create crates/project/companions in one hunk" ]] ||
	fail "a modified, not created, copy: [${STATUS}] ${OUT}"

# The real table: every row parses, and every patch it names is a patch number.
real="${repo}/companions"
[[ -f "${real}" ]] || fail "${real} not found"
rows=0
while read -r atom minimum patch scope extra; do
	[[ -z "${atom}" || "${atom}" == \#* ]] && continue
	rows=$((rows + 1))
	[[ "${atom}" == */* ]] || fail "companions: not an atom: ${atom}"
	[[ "${minimum}" =~ ^[0-9]+(\.[0-9]+)*(-r[0-9]+)?$ ]] || fail "companions: ${atom}: minimum ${minimum}"
	[[ "${patch}" =~ ^[0-9]{4}$ ]] || fail "companions: ${atom}: patch ${patch}"
	[[ "${scope}" == "both" || "${scope}" == "source" ]] || fail "companions: ${atom}: scope ${scope}"
	[[ -z "${extra}" ]] || fail "companions: ${atom}: trailing text: ${extra}"
done <"${real}"
((rows > 0)) || fail "companions has no rows"

echo "ok: check-companions (${rows} rows in the real table)"
