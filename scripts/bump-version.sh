#!/bin/bash
#
# bump-version.sh - bump the semantic version stored in VERSION.
#
# Usage: scripts/bump-version.sh [patch|minor|major]
# Exit:  0 - new version written to VERSION and printed
#        1 - bad argument or invalid VERSION content

set -u

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
version_file="$repo_root/VERSION"

case "${1:-}" in
patch | minor | major) ;;
*)
	echo "usage: $(basename "$0") [patch|minor|major]" >&2
	exit 1
	;;
esac

# A missing VERSION means this is the first bump; start from 0.0.0.
current="0.0.0"
if [[ -f "$version_file" ]]; then
	current="$(tr -d '[:space:]' <"$version_file")"
fi

if [[ ! "$current" =~ ^([0-9]+)\.([0-9]+)\.([0-9]+)$ ]]; then
	echo "bump-version: invalid version in VERSION: '$current'" >&2
	echo "bump-version: expected format MAJOR.MINOR.PATCH" >&2
	exit 1
fi

major="${BASH_REMATCH[1]}"
minor="${BASH_REMATCH[2]}"
patch="${BASH_REMATCH[3]}"

case "$1" in
major)
	major=$((major + 1))
	minor=0
	patch=0
	;;
minor)
	minor=$((minor + 1))
	patch=0
	;;
patch) patch=$((patch + 1)) ;;
esac

new_version="$major.$minor.$patch"
printf '%s\n' "$new_version" >"$version_file"
echo "$new_version"
