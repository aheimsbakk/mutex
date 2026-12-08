# CODEBASE — mutex

Maps the BLUEPRINT.md components to physical files.

## Specs

- Target language: Bash (single-script constraint from the project).
- Dependency manager: none; system utilities only (`flock`).
- Lint: shellcheck.
- Naming: kebab-case for files and directories; the CLI keeps its existing
  name `mutex`.

## Directory Tree

```text
.
├── AGENTS.md                    # project master rules
├── BLUEPRINT.md                 # architecture specification
├── CHANGELOG.md                 # version history
├── CODEBASE.md                  # this file
├── CONTRIBUTING.md              # developer guide and script documentation
├── LICENSE                      # GPLv2
├── README.md                    # user documentation
├── VERSION                      # current semantic version
├── mutex                        # CLI: parser, validator, lock manager, executor
└── scripts/
    ├── bump-version.sh          # semver bump for VERSION
    ├── validate-changelog.sh    # changelog structure check
    └── verify-codebase-sync.sh  # validates registered paths below
```

## Component Mapping

| Blueprint component | Physical path |
|---|---|
| CLI frontend, lock name validator, usage reporter | `mutex` |
| Lock manager | `mutex` |
| Command executor | `mutex` |
| Sync verification | `scripts/verify-codebase-sync.sh` |

All CLI components share one file because of the project's single-script
constraint.

## Entry Points

- `./mutex` — the CLI (argument parsing, locking, command execution).
- `scripts/verify-codebase-sync.sh` — repository sync check.
- `scripts/bump-version.sh` — development tool: semver bump for `VERSION`.
- `scripts/validate-changelog.sh` — development tool: changelog structure check.

## Registered Files

The paths below must exist; scripts/verify-codebase-sync.sh verifies them.

- `mutex`
- `BLUEPRINT.md`
- `CHANGELOG.md`
- `CODEBASE.md`
- `CONTRIBUTING.md`
- `README.md`
- `VERSION`
- `scripts/bump-version.sh`
- `scripts/validate-changelog.sh`
- `scripts/verify-codebase-sync.sh`

## Language Rationale

- Bash was kept because the project requires a single script with no build or
  dependency tooling.
- Locking uses a variable file descriptor bound to a block (`{fd}<file` plus
  `flock`), so descriptor close — and lock release — happens exactly when the
  block ends or the process dies.
- `getopts` with a leading colon provides custom diagnostics for invalid and
  incomplete options.
- After `getopts`, the wrapped command is the positional-parameter slice
  `"${@:OPTIND}"`, executed directly; `eval` is forbidden by RULES.md II.5 and
  is not used.
