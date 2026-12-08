# Contributing

Developer guide for the mutex project. User documentation lives in `README.md`.

## Requirements

- Bash 4.1 or newer
- util-linux (provides `flock`)
- shellcheck (optional lint)

## Repository Layout

See `CODEBASE.md` for the file-to-component mapping.

## Scripts

### scripts/verify-codebase-sync.sh

Checks that every path listed under "Registered Files" in `CODEBASE.md`
exists on disk. Run it after adding, moving, or deleting files.

Usage (no arguments):

```text
scripts/verify-codebase-sync.sh
```

Exit 0 when all registered paths exist; exit 1 and list missing paths on
stderr otherwise.

### scripts/bump-version.sh

Bumps the semantic version in `VERSION` and prints the new version. Starts
from `0.0.0` when `VERSION` does not exist yet.

Usage:

```text
scripts/bump-version.sh patch|minor|major
```

Use `patch` for bug fixes, `minor` for new features, and `major` for breaking
changes. Exits 1 on a bad argument or `VERSION` content that is not
`MAJOR.MINOR.PATCH`.

### scripts/validate-changelog.sh

Checks that `CHANGELOG.md` follows the required structure: top heading
`# Changelog`, version headings `## [X.Y.Z] - YYYY-MM-DD`, and `why`,
`model`, and `tags` metadata in every version section.

Usage (no arguments):

```text
scripts/validate-changelog.sh
```

Exit 0 when valid; exit 1 and print errors to stderr otherwise.

## Tests

The project has no automated test framework. Verify changes manually:

1. Lint: `shellcheck mutex scripts/verify-codebase-sync.sh`
2. Functional: run the concurrency example from `README.md`; the `lock` and
   `release` output must not interleave.
3. Sync: `scripts/verify-codebase-sync.sh`
