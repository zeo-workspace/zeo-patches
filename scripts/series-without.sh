# shellcheck shell=bash
# series_without <series> <groups> -- the series minus the named groups (comma-separated), and
# minus every combined group that needs one of them, in series order.
#
# A combined group is one named <a>-<b> where <a> and <b> are both groups of the same series:
# kyomei-kekkai is what applies when kyomei AND kekkai are on, so it goes with either. Other
# hyphenated names (claude-agent-acp-plus, browser-extension) are single groups and stay.
# Patches before the first `@feature` line belong to no group and always stay.
#
# A group with a `# @needs: <group>[, <group>...]` line goes with any of those too: what the ebuild's
# REQUIRED_USE ties for a group whose name does not say it (remote-access needs kekkai and
# browser-extension).
#
# Why: test.sh applies every group at once, so a group that quietly needs another one builds
# there and breaks only in a selection without it. USE="kyomei -kekkai" did not compile from
# Zeo 0.50.0 to 0.59.0 (0292 needed 0178's signature, the page tests 0057's tempfile) and no
# check saw it; `test.sh <PF> --without=kekkai` is the check.
#
# Exit: 0 listed · 2 no such series, or a group it does not have, asked for or needed (a typo would
# test the full series and pass for the wrong reason).
series_without() {
	local series=$1 wanted=$2 line trimmed group="" name
	[[ -f "${series}" ]] || {
		echo "series_without: no series file: ${series}" >&2
		return 2
	}
	local -A known=() dropped=() needs=()
	while IFS= read -r line || [[ -n "${line}" ]]; do
		if [[ "${line}" =~ ^#[[:space:]]*@feature:[[:space:]]*([^[:space:]]+) ]]; then
			group="${BASH_REMATCH[1]}"
			known["${group}"]=1
		elif [[ -n "${group}" && "${line}" =~ ^#[[:space:]]*@needs:[[:space:]]*(.*[^[:space:]]) ]]; then
			needs["${group}"]+=" ${BASH_REMATCH[1]//,/ }"
		fi
	done <"${series}"
	for group in "${!needs[@]}"; do
		for name in ${needs[${group}]}; do
			[[ -n "${known[${name}]:-}" ]] || {
				echo "series_without: '${group}' needs a group the series does not have: '${name}'" >&2
				return 2
			}
		done
	done
	for name in ${wanted//,/ }; do
		[[ -n "${known[${name}]:-}" ]] || {
			echo "series_without: the series has no group '${name}'" >&2
			return 2
		}
		dropped["${name}"]=1
	done
	# A combined group goes when either half went.
	local i a b
	for group in "${!known[@]}"; do
		[[ -n "${dropped[${group}]:-}" ]] && continue
		for ((i = 1; i < ${#group}; i++)); do
			[[ "${group:i:1}" == - ]] || continue
			a="${group:0:i}" b="${group:i+1}"
			if [[ -n "${known[${a}]:-}" && -n "${known[${b}]:-}" ]] &&
				[[ -n "${dropped[${a}]:-}" || -n "${dropped[${b}]:-}" ]]; then
				dropped["${group}"]=1
			fi
		done
	done
	# So does a group that needs one that went, and one that needs that one.
	local more=1
	while ((more)); do
		more=0
		for group in "${!needs[@]}"; do
			[[ -n "${dropped[${group}]:-}" ]] && continue
			for name in ${needs[${group}]}; do
				[[ -n "${dropped[${name}]:-}" ]] || continue
				dropped["${group}"]=1
				more=1
				break
			done
		done
	done
	group=""
	while IFS= read -r line || [[ -n "${line}" ]]; do
		trimmed="${line#"${line%%[![:space:]]*}"}"
		trimmed="${trimmed%"${trimmed##*[![:space:]]}"}"
		[[ -z "${trimmed}" ]] && continue
		if [[ "${trimmed}" == '#'* ]]; then
			[[ "${trimmed}" =~ ^#[[:space:]]*@feature:[[:space:]]*([^[:space:]]+) ]] && group="${BASH_REMATCH[1]}"
			continue
		fi
		[[ -n "${group}" && -n "${dropped[${group}]:-}" ]] && continue
		printf '%s\n' "${trimmed}"
	done <"${series}"
}
