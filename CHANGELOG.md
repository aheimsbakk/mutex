# Changelog

## [0.1.1] - 2026-12-08

- **why:** /var/lock is root-only on many systems, so ordinary users could not create lock files
- **model:** qwen4-35b-a3b-ud-q6_k_xl
- **tags:** portability, lock-directory, fix

### Fixed

- Lock files now live in `/tmp` (`LOCK_DIR` in `mutex`), so the tool works for ordinary users on systems where `/var/lock` is root-only

### Changed

- `README.md` and `BLUEPRINT.md` document the new lock path

## [0.1.0] - 2026-12-08

- **why:** comply with RULES.md — no eval (II.5), validated input, clear failures
- **model:** qwen4-35b-a3b-ud-q6_k_xl
- **tags:** security, cli, breaking-change

### Added

- Lock name validation in `mutex`: only letters, digits, `.`, `-`, `_` are allowed
- Up-front failure checks for missing `flock`, unwritable lock files, missing commands, and incomplete options
- Architecture and contributor docs: `BLUEPRINT.md`, `CODEBASE.md`, `CONTRIBUTING.md`
- Helper scripts under `scripts/` for sync verification, version bumping, and changelog validation

### Changed

- **Breaking:** the wrapped command runs directly from argv without a shell; pass command and arguments as separate words, or wrap shell syntax in `sh -c '...'`
- `-h` prints help and exits 0 instead of 1

### Security

- Removed `eval` from `mutex`; arguments are no longer re-parsed as shell code
- Lock names can no longer escape `/var/lock` through path separators or spaces
