# mutex

## Problem

Automating often results in gluing together bits and pieces of new and old code. Some of this code may not be ready to run in parallel. To avoid race conditions, these pieces can be wrapped in a locking mechanism that ensures only one runs at a time.

## Solution

In this case it is solved by using the file system locking mechanism.

    mutex [-h] -n name -- command arg1 arg2 .. argN

      -n name       lock name, creates a file under /var/lock/mutex_${name}
      --            command to run with its arguments

    Mutex locks in bash implemented with flock.
    All processes started under the same lock name run mutually exclusive.

The command runs directly, without a shell. Pass the command and its arguments as separate words; wrap shell syntax in `sh -c '...'`. The wrapper exits with the wrapped command's exit status.

## Test

See how it works

    for i in {1..25}; do ./mutex -n test -- sh -c "echo -n lock $i,; sleep .3; echo release $i" & done

###### vim: spell spelllang=en:
