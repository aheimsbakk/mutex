#!/bin/bash
#
# validate-changelog.sh - check CHANGELOG.md against the structure required
# by the wrap-up process (Keep a Changelog style with version metadata).
#
# Usage: scripts/validate-changelog.sh   (no arguments)
# Exit:  0 - changelog is valid
#        1 - validation errors (printed to stderr)

set -u

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
changelog="$repo_root/CHANGELOG.md"

if [[ ! -f "$changelog" ]]; then
	echo "validate-changelog: missing file: $changelog" >&2
	exit 1
fi

errors=0

fail() {
	echo "validate-changelog: $1" >&2
	errors=$((errors + 1))
}

# The first non-empty line must be the top-level heading.
head_line="$(grep -m1 -v '^[[:space:]]*$' "$changelog")"
if [[ "$head_line" != "# Changelog" ]]; then
	fail "first heading must be '# Changelog'"
fi

# Every '##' heading must be a version section: '## [X.Y.Z] - YYYY-MM-DD'.
version_sections=0
while IFS= read -r heading; do
	version_sections=$((version_sections + 1))
	if [[ ! "$heading" =~ ^##\ \[[0-9]+\.[0-9]+\.[0-9]+\]\ -\ [0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
		fail "invalid version heading: $heading"
	fi
done < <(grep -E '^## ' "$changelog")

if [[ "$version_sections" -eq 0 ]]; then
	fail "no version sections found"
fi

# Each version section must carry why, model, and tags metadata bullets.
missing_versions="$(awk '
    /^## / {
        if (seen && (!why || !model || !tags)) print ver
        seen = 1; ver = $2; why = 0; model = 0; tags = 0
        next
    }
    /\*\*why:\*\*/   { why = 1 }
    /\*\*model:\*\*/ { model = 1 }
    /\*\*tags:\*\*/  { tags = 1 }
    END {
        if (seen && (!why || !model || !tags)) print ver
    }
' "$changelog")"

while IFS= read -r ver; do
	[[ -z "$ver" ]] && continue
	fail "version section $ver misses why/model/tags metadata"
done <<<"$missing_versions"

if [[ "$errors" -gt 0 ]]; then
	exit 1
fi

echo "validate-changelog: OK - changelog structure is valid"
exit 0
