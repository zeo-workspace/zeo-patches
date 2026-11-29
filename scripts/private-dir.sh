#!/usr/bin/env bash
# zp_private_dir <dir> — make sure <dir> is a directory only this user controls, creating it
# (mode 0700) when it is missing. Sourced by lib.sh and by release/windows/{guest,build-answers}.sh,
# which do not load lib.sh.
#
# Why (finding Z4 of the 0.31.0 security review, hub docs/assets/security-review-0.31.0-2026-11-27/):
# the build and release scripts defaulted to fixed names under the shared /var/tmp, and `mkdir -p`
# accepts a directory that already exists. Another local account could create /var/tmp/zeo-test or
# /var/tmp/zeo-win first and plant sources, a symlinked `.part` download or a ready-made dist/ that
# the next build or release would use as its own. So a directory is accepted only when it is not a
# symlink, is owned by this user and is writable by nobody else, and when its parent is ours or
# root's and, if others can write there, sticky (as /var/tmp is), so nobody can swap it out.
#
# Returns 0, or 1 with the reason on stderr; the caller decides how to stop.

zp_private_dir() {
	local dir="$1" uid mode parent puid pmode
	uid="$(id -u)"
	if [[ -L "${dir}" ]]; then
		printf 'refusing %s: it is a symlink\n' "${dir}" >&2
		return 1
	fi
	if [[ ! -e "${dir}" ]]; then
		# Parents with the umask (they are checked below only one level up), the directory
		# itself 0700.
		mkdir -p -- "$(dirname -- "${dir}")" && mkdir -m 0700 -- "${dir}" || return 1
	fi
	if [[ ! -d "${dir}" ]]; then
		printf 'refusing %s: not a directory\n' "${dir}" >&2
		return 1
	fi
	read -r puid mode < <(stat -c '%u %a' -- "${dir}") || return 1
	if [[ "${puid}" != "${uid}" ]]; then
		printf 'refusing %s: owned by uid %s, not by this user (uid %s)\n' "${dir}" "${puid}" "${uid}" >&2
		return 1
	fi
	# Octal mode: the group and other write bits are 020 and 002.
	if (((8#${mode} & 8#022) != 0)); then
		printf 'refusing %s: writable by group or others (mode %s); chmod go-w it\n' "${dir}" "${mode}" >&2
		return 1
	fi
	parent="$(dirname -- "$(realpath -- "${dir}")")"
	read -r puid pmode < <(stat -c '%u %a' -- "${parent}") || return 1
	if [[ "${puid}" != "${uid}" && "${puid}" != 0 ]]; then
		printf 'refusing %s: its parent %s is owned by uid %s\n' "${dir}" "${parent}" "${puid}" >&2
		return 1
	fi
	# Others may write the parent only when it is sticky (01000), as /var/tmp and /tmp are.
	if (((8#${pmode} & 8#022) != 0 && (8#${pmode} & 8#1000) == 0)); then
		printf 'refusing %s: its parent %s is writable by others and not sticky (mode %s)\n' \
			"${dir}" "${parent}" "${pmode}" >&2
		return 1
	fi
	return 0
}
