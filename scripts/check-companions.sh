#!/usr/bin/env bash
# Answer whether an ebuild requires the workspace's own packages at the versions
# the series needs.
#
#     check-companions.sh --table <file> --ebuild <file> --kind source|binary
#
# The table (`companions` at the repository root) names, per package, the lowest
# version a patch of the series works with. An ebuild that asks for less lets
# Portage update Zeo and leave the package behind, and the feature then fails at
# run time with nothing saying why (hub proposal §6.83).
#
# One line per package that falls short, on stdout. A package the ebuild names
# more than once is judged by its lowest requirement.
#
# Exit: 0 every floor is met · 1 at least one is not · 2 environment problem.

set -euo pipefail

# shellcheck source=scripts/lib.sh
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

# Plain dotted versions with an optional revision are all the table and the
# ebuilds use for these packages, and all `sort -V` is trusted with here: it
# orders 3.7.1 < 3.7.1-r1 < 3.7.2 as Portage does, but knows nothing of
# _alpha/_p suffixes, so anything else is refused rather than compared wrongly.
readonly VERSION_SHAPE='^[0-9]+(\.[0-9]+)*(-r[0-9]+)?$'

usage() {
	printf 'usage: %s --table <file> --ebuild <file> --kind source|binary\n' "${0##*/}" >&2
	exit 2
}

# version_at_least <have> <need> — true when <have> is <need> or newer.
version_at_least() {
	local have="$1" need="$2" lowest
	lowest="$(printf '%s\n%s\n' "${have}" "${need}" | sort -V | head -n 1)"
	[[ "${lowest}" == "${need}" ]]
}

# required_versions <ebuild> <atom> — every version the ebuild asks of <atom>
# with `>=`, one per line. Comment lines are not requirements.
required_versions() {
	local ebuild="$1" atom="$2"
	grep -vE '^[[:space:]]*#' "${ebuild}" |
		grep -oE ">=${atom}-[0-9][0-9A-Za-z._-]*" |
		sed -E "s|^>=${atom}-||" || true
}

# names_atom <ebuild> <atom> — true when the ebuild depends on <atom> at all,
# versioned or not. The atom must end there: `kekkai` is not `kekkai-bin`.
names_atom() {
	local ebuild="$1" atom="$2"
	# Read from a process substitution, not a pipe: under pipefail `grep -q`
	# leaving early kills the writer and the pipe reports that as a failure.
	grep -qE "(^|[^A-Za-z0-9_/+.-])(>=|<=|=|~|<|>)?${atom}(-[0-9][0-9A-Za-z._-]*)?([^A-Za-z0-9_+.-]|\$)" \
		< <(grep -vE '^[[:space:]]*#' "${ebuild}")
}

main() {
	local table="" ebuild="" kind=""
	while (($# > 0)); do
		(($# >= 2)) || usage
		case "$1" in
		--table) table="$2" ;;
		--ebuild) ebuild="$2" ;;
		--kind) kind="$2" ;;
		*) usage ;;
		esac
		shift 2
	done
	[[ -n "${table}" && -n "${ebuild}" ]] || usage
	[[ "${kind}" == "source" || "${kind}" == "binary" ]] || usage
	[[ -f "${table}" ]] || die 2 "no companions table: ${table}"
	[[ -f "${ebuild}" ]] || die 2 "no ebuild: ${ebuild}"

	local short=0 rows=0 line atom minimum patch scope extra
	while IFS= read -r line || [[ -n "${line}" ]]; do
		line="${line%%#*}"
		[[ -n "${line//[[:space:]]/}" ]] || continue
		read -r atom minimum patch scope extra <<<"${line}"
		[[ -n "${scope:-}" && -z "${extra:-}" ]] ||
			die 2 "${table}: expected '<atom> <minimum> <patch> <scope>', got: ${line}"
		[[ "${minimum}" =~ ${VERSION_SHAPE} ]] ||
			die 2 "${table}: ${atom}: a minimum this check cannot compare: ${minimum}"
		[[ "${scope}" == "both" || "${scope}" == "source" ]] ||
			die 2 "${table}: ${atom}: scope must be 'both' or 'source', got: ${scope}"
		rows=$((rows + 1))
		[[ "${kind}" == "binary" && "${scope}" == "source" ]] && continue

		if ! names_atom "${ebuild}" "${atom}"; then
			printf '%s: not a dependency (needs >=%s, patch %s)\n' "${atom}" "${minimum}" "${patch}"
			short=1
			continue
		fi

		local -a found=()
		mapfile -t found < <(required_versions "${ebuild}" "${atom}")
		if ((${#found[@]} == 0)); then
			printf '%s: required at any version (needs >=%s, patch %s)\n' "${atom}" "${minimum}" "${patch}"
			short=1
			continue
		fi

		local version
		for version in "${found[@]}"; do
			[[ "${version}" =~ ${VERSION_SHAPE} ]] ||
				die 2 "${ebuild##*/}: ${atom}: a version this check cannot compare: ${version}"
			if ! version_at_least "${version}" "${minimum}"; then
				printf '%s: requires >=%s (needs >=%s, patch %s)\n' "${atom}" "${version}" "${minimum}" "${patch}"
				short=1
			fi
		done
	done <"${table}"

	((rows > 0)) || die 2 "${table}: no rows"
	return "${short}"
}

main "$@"
