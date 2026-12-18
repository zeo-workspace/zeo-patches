#!/usr/bin/env bash
# Answer whether an ebuild requires the workspace's own packages at the versions
# the series needs -- and, the other direction, whether their ebuilds block the
# Zeo they break.
#
#     check-companions.sh --table <file> --ebuild <file> --kind source|binary
#     check-companions.sh --table <file> --breaks <file> --overlay <dir>
#     check-companions.sh --table <file> --carried <patch>
#
# The table (`companions` at the repository root) names, per package, the lowest
# version a patch of the series works with. An ebuild that asks for less lets
# Portage update Zeo and leave the package behind, and the feature then fails at
# run time with nothing saying why (hub proposal §6.83).
#
# One line per package that falls short, on stdout. A package the ebuild names
# more than once is judged by its lowest requirement.
#
# --breaks reads the overlay and writes nothing to it (step 3 of §6.83). The
# breaks table (`companions-breaks`) names the versions of a package that break
# an older Zeo; every ebuild of that package from such a version on must carry
# `!<app-editors/zeo-<v>` and `!<app-editors/zeo-bin-<v>` with <v> at least the
# table's. An ebuild of a package listed in either table that blocks zeo or
# zeo-bin with no row is named too. One line per finding, on stdout.
#
# --carried reads the Zed patch that compiles the table into Zeo (0398, §6.83
# step 4: crates/project/companions, read with include_str!) and fails unless the
# file it adds is the table byte for byte. Zeo outside Portage checks what it
# finds against that copy, so a floor raised here and not there would be a
# floor Portage enforces and Zeo never mentions.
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

# The two packages a companion's blocker can name. Ordered: the binary one is
# the source one plus "-bin", and each is matched so that neither reads as the other.
readonly ZEO_TARGETS=("app-editors/zeo" "app-editors/zeo-bin")

usage() {
	printf 'usage: %s --table <file> --ebuild <file> --kind source|binary\n' "${0##*/}" >&2
	printf '       %s --table <file> --breaks <file> --overlay <dir>\n' "${0##*/}" >&2
	printf '       %s --table <file> --carried <patch>\n' "${0##*/}" >&2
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

# uncommented <ebuild> — the ebuild without its comment lines.
uncommented() {
	grep -vE '^[[:space:]]*#' "$1" || true
}

# blocker_versions <ebuild> <target> — every <v> of a `!<target-v` (or `!!<`)
# blocker, one per line, with a Zeo snapshot suffix (_pYYYYMMDD) dropped: that
# only lowers the bound, so a blocker read this way never passes for more than
# it blocks. `app-editors/zeo-` followed by a digit is never zeo-bin.
blocker_versions() {
	local ebuild="$1" target="$2"
	uncommented "${ebuild}" |
		grep -oE "!!?<${target}-[0-9][0-9A-Za-z._-]*" |
		sed -E "s|^!!?<${target}-||; s|_p[0-9]+||" || true
}

# blocks_target <ebuild> <target> — true when the ebuild blocks <target> in any
# form: versioned or not, weak or strong, any operator.
blocks_target() {
	local ebuild="$1" target="$2"
	grep -qE "!!?(<=|>=|<|>|=|~)?${target}(-[0-9][0-9A-Za-z._-]*)?([^A-Za-z0-9_+.-]|\$)" \
		< <(uncommented "${ebuild}")
}

# table_atoms <file> — the first column of every row of a table.
table_atoms() {
	local line atom
	while IFS= read -r line || [[ -n "${line}" ]]; do
		line="${line%%#*}"
		[[ -n "${line//[[:space:]]/}" ]] || continue
		read -r atom _ <<<"${line}"
		printf '%s\n' "${atom}"
	done <"$1"
}

# check_breaks <companions> <breaks> <overlay> — the --breaks mode.
check_breaks() {
	local table="$1" breaks="$2" overlay="$3"
	[[ -f "${table}" ]] || die 2 "no companions table: ${table}"
	[[ -f "${breaks}" ]] || die 2 "no breaks table: ${breaks}"
	[[ -d "${overlay}" ]] || die 2 "no overlay: ${overlay}"

	local -A from=() below=()
	local line atom first zeo extra
	while IFS= read -r line || [[ -n "${line}" ]]; do
		line="${line%%#*}"
		[[ -n "${line//[[:space:]]/}" ]] || continue
		read -r atom first zeo extra <<<"${line}"
		[[ -n "${zeo:-}" && -z "${extra:-}" ]] ||
			die 2 "${breaks}: expected '<atom> <from> <zeo-below>', got: ${line}"
		[[ "${atom}" == */* ]] || die 2 "${breaks}: not an atom: ${atom}"
		[[ "${first}" =~ ${VERSION_SHAPE} ]] ||
			die 2 "${breaks}: ${atom}: a version this check cannot compare: ${first}"
		[[ "${zeo}" =~ ${VERSION_SHAPE} ]] ||
			die 2 "${breaks}: ${atom}: a Zeo version this check cannot compare: ${zeo}"
		[[ -z "${from[${atom}]:-}" ]] || die 2 "${breaks}: ${atom} has two rows"
		from["${atom}"]="${first}"
		below["${atom}"]="${zeo}"
	done <"${breaks}"

	local short=0 ebuild name version target found
	local -a atoms=()
	mapfile -t atoms < <({
		table_atoms "${table}"
		table_atoms "${breaks}"
	} | sort -u)
	for atom in "${atoms[@]}"; do
		[[ -d "${overlay}/${atom}" ]] || continue
		for ebuild in "${overlay}/${atom}"/*.ebuild; do
			[[ -f "${ebuild}" ]] || continue
			name="${ebuild##*/}"
			version="${name%.ebuild}"
			version="${version#"${atom##*/}"-}"
			[[ "${version}" =~ ${VERSION_SHAPE} ]] ||
				die 2 "${atom}/${name}: a version this check cannot compare: ${version}"
			local covered=0
			if [[ -n "${from[${atom}]:-}" ]] && version_at_least "${version}" "${from[${atom}]}"; then
				covered=1
			fi
			for target in "${ZEO_TARGETS[@]}"; do
				if ((covered == 0)); then
					if blocks_target "${ebuild}" "${target}"; then
						printf '%s/%s: blocks %s with no row in the breaks table\n' "${atom}" "${name}" "${target}"
						short=1
					fi
					continue
				fi
				local -a versions=()
				mapfile -t versions < <(blocker_versions "${ebuild}" "${target}")
				if ((${#versions[@]} == 0)); then
					printf '%s/%s: does not block %s below %s (breaks from %s)\n' \
						"${atom}" "${name}" "${target}" "${below[${atom}]}" "${from[${atom}]}"
					short=1
					continue
				fi
				for found in "${versions[@]}"; do
					[[ "${found}" =~ ${VERSION_SHAPE} ]] ||
						die 2 "${atom}/${name}: a ${target} blocker this check cannot compare: ${found}"
					if ! version_at_least "${found}" "${below[${atom}]}"; then
						printf '%s/%s: blocks %s below %s (needs below %s, breaks from %s)\n' \
							"${atom}" "${name}" "${target}" "${found}" "${below[${atom}]}" "${from[${atom}]}"
						short=1
					fi
				done
			done
		done
	done
	return "${short}"
}

# The path the Zed patch gives the carried table (0398).
readonly CARRIED_PATH="crates/project/companions"

# carried_copy <patch> — the content the patch gives ${CARRIED_PATH}, when it
# creates that file in one hunk; nothing, and status 1, when it does not.
carried_copy() {
	awk -v path="${CARRIED_PATH}" '
		/^diff --git / { inside = ($4 == "b/" path); created = 0; next }
		!inside { next }
		/^new file mode / { created = 1; next }
		/^@@ / { if (!created || hunks++) bad = 1; body = 1; next }
		body && /^\+/ { print substr($0, 2); next }
		body && /^\\ No newline/ { next }
		body { bad = 1 }
		END { exit (hunks == 1 && !bad) ? 0 : 1 }
	' "$1"
}

# check_carried <table> <patch> — the --carried mode.
check_carried() {
	local table="$1" patch="$2" copy
	[[ -f "${table}" ]] || die 2 "no companions table: ${table}"
	[[ -f "${patch}" ]] || die 2 "no patch: ${patch}"
	if ! copy="$(carried_copy "${patch}")"; then
		printf '%s: does not create %s in one hunk\n' "${patch##*/}" "${CARRIED_PATH}"
		return 1
	fi
	if [[ "${copy}" != "$(<"${table}")" ]]; then
		printf '%s: its %s is not the companions table -- refresh it from the table\n' \
			"${patch##*/}" "${CARRIED_PATH}"
		return 1
	fi
	return 0
}

main() {
	local table="" ebuild="" kind="" breaks="" overlay="" carried=""
	while (($# > 0)); do
		(($# >= 2)) || usage
		case "$1" in
		--table) table="$2" ;;
		--ebuild) ebuild="$2" ;;
		--kind) kind="$2" ;;
		--breaks) breaks="$2" ;;
		--overlay) overlay="$2" ;;
		--carried) carried="$2" ;;
		*) usage ;;
		esac
		shift 2
	done
	if [[ -n "${carried}" ]]; then
		[[ -n "${table}" && -z "${ebuild}${kind}${breaks}${overlay}" ]] || usage
		check_carried "${table}" "${carried}"
		return
	fi
	if [[ -n "${breaks}" || -n "${overlay}" ]]; then
		[[ -n "${table}" && -n "${breaks}" && -n "${overlay}" && -z "${ebuild}" && -z "${kind}" ]] || usage
		check_breaks "${table}" "${breaks}" "${overlay}"
		return
	fi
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
