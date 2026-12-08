#!/bin/bash
#
# verify-codebase-sync.sh - check that every path registered in CODEBASE.md
# exists on disk. Run after adding, moving, or deleting files.
#
# Usage: scripts/verify-codebase-sync.sh   (no arguments)
# Exit:  0 - all registered paths exist
#        1 - a registered path is missing, or the registry is unreadable

set -u

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
codebase="$repo_root/CODEBASE.md"

if [[ ! -f "$codebase" ]]; then
	echo "verify-codebase-sync: missing file: $codebase" >&2
	exit 1
fi

# Read only the registry section so prose elsewhere in CODEBASE.md cannot
# inject false paths.
registry="$(sed -n '/^## Registered Files$/,/^## /p' "$codebase")"

# Extract only list entries of the form "- `path`" so prose in the section
# cannot inject false paths. The backticks in the pattern are literal;
# single quotes deliberately prevent any expansion.
# shellcheck disable=SC2016
paths="$(printf '%s\n' "$registry" | sed -nE 's/^- `([^`]+)`$/\1/p')"
if [[ -z "$paths" ]]; then
	echo "verify-codebase-sync: no registered paths found under '## Registered Files' in $codebase" >&2
	exit 1
fi

missing=0
while IFS= read -r path; do
	if [[ ! -e "$repo_root/$path" ]]; then
		echo "verify-codebase-sync: registered path missing: $path" >&2
		missing=1
	fi
done <<<"$paths"

if [[ "$missing" -eq 0 ]]; then
	echo "verify-codebase-sync: OK - all registered paths exist"
fi

exit "$missing"
