# BLUEPRINT — mutex

Language-agnostic architecture for the mutex command-line tool. The project
constraint is that the tool stays a single script file; this document remains
implementation-agnostic.

## System Goals

- Run arbitrary commands with mutual exclusion across concurrent processes,
  using named file locks.
- Guarantee that, for a given lock name, at most one wrapped command runs at a
  time; all others wait.
- Propagate the wrapped command's exit status to the caller unchanged.
- Fail fast with actionable messages when the environment cannot provide
  locking.

## Constraints

- The tool must remain a single script file; no module splitting.
- No network access, no persistent configuration, no secrets.

## Component Hierarchy

1. CLI frontend — receives the invocation, parses options, validates input,
   prints usage and help.
   1. Lock name validator — enforces the safe character set for lock names.
   2. Usage reporter — renders help and usage text on errors and on `-h`.
2. Lock manager — maps a lock name to a lock file path; ensures the file
   exists and is writable; acquires and releases an exclusive advisory lock.
3. Command executor — runs the wrapped command as a child process while the
   lock is held; passes standard streams through; returns the child's exit
   status.

## Data Flow

1. The caller invokes the CLI with a lock name and a command with arguments.
2. The CLI frontend validates the invocation: required options present, lock
   name safe, at least one command word given.
3. The lock manager verifies that the locking dependency is available and that
   the lock file can be created and written.
4. The lock manager acquires an exclusive advisory lock on the lock file,
   blocking until it is granted.
5. The command executor runs the command directly — no shell interpretation —
   while the lock is held.
6. When the command finishes, or the holding process terminates for any
   reason, the operating system releases the lock.
7. The CLI exits with the command's exit status.

## State Management

- Persistent state: one empty lock file per lock name, located in the system
  lock directory, named `mutex_<name>`. No other persistent state.
- Runtime state: the operating system's advisory lock on the lock file, bound
  to the holding process. It is released automatically when the process exits,
  including after a crash.
- No shared mutable memory across processes; all coordination flows through
  the lock file.

## Contracts

### Entry Point

- One executable command-line program: `mutex`.

### Input Schema

- Option `-n` followed by one value: the lock name. Required, exactly once.
- Option `-h`: print help and exit successfully. No value.
- Separator `--` (optional): ends option parsing; the following words form
  the command.
- Command: one or more words, executed as given, without shell parsing.

### Lock Name Schema

- Non-empty.
- Allowed characters: upper and lower case letters, digits, `.`, `-`, `_`.
- Path separators, spaces, and all other characters are rejected.

### Output

- Usage, help, and error messages go to standard error.
- The wrapped command's standard output and standard error pass through
  untouched.

### Exit Codes

- `0` — the wrapped command succeeded.
- `1` — usage error, invalid input, or environment failure (see Error
  Boundaries).
- Any other value — the wrapped command's own exit status.

### Error Boundaries

Each failure produces one clear message naming the cause and the fix, then
exit code 1:

- Missing or unknown option; missing option argument.
- Missing lock name.
- Invalid lock name.
- No command given.
- Locking dependency unavailable.
- Lock file not writable.
- Lock acquisition failed.

## External Dependencies

- Bash 4.1 or newer (variable file descriptors).
- `flock(1)` from util-linux.
- System lock directory `/var/lock`, writable by the invoking user (on the
  target platform a symlink to `/run/lock`).
- No authentication, no hardware, no network services, no environment
  secrets.
