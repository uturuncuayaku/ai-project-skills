---
name: bounded-subprocess-execution
description: >-
  Fail-fast, non-interactive, timeout-bounded execution for CLI/Git/subprocesses
  (Linux/macOS/Windows). Use for non-trivial commands, partial-clone Git, or
  diagnosing hangs (exit 124/137).
---

# Bounded Subprocess Execution

Treat every subprocess as potentially **network-bound**, **interactive**, and **capable of leaking child processes**. A "hang" is almost always one of three failure modes:
1. **TTY starvation:** A headless process blocks on `stdin` waiting for a prompt, password, or pager.
2. **Circular IPC deadlock / leaked FDs:** Two processes block on full OS pipe buffers (~64 KiB Linux, 16–64 KiB macOS, ~4 KiB default Windows), or an orphaned grandchild keeps an inherited pipe file descriptor open after the parent exits.
3. **Hidden / lazy I/O:** A seemingly local command silently triggers network, DNS, or promisor remote fetches (e.g., `git ls-tree -l` on a `--filter=blob:none` clone) and stalls until TCP keepalive expires.

## 1. Execution Rules

- **Use the bundled wrapper for non-trivial commands:**
  - **Linux / macOS:** `./scripts/run-bounded -t <sec> -- <cmd> [args...]` (or `run-bounded` if installed on `PATH`).
  - **Windows:** `pwsh -File .\scripts\run-bounded.ps1 -Timeout <sec> -- <cmd> [args...]` (use `powershell.exe -ExecutionPolicy Bypass -File ...` if on Windows PowerShell 5.1 with restricted policy).
  - **Timeout defaults:** Use `30` seconds for fast checks (status, grep, ls-tree, lint) and `120` seconds for builds, installs, or explicit network fetches.
- **Never run lazy-fetching Git commands unguarded:** On `--filter=blob:none` clones, never invoke `git ls-tree -l`, `git diff`, or `git grep` without `GIT_NO_LAZY_FETCH=1` and a hard timeout.
- **Force non-interactive contracts** (if invoking a command directly without the wrapper):
  - Sever `stdin` with `< /dev/null` (POSIX) or `< NUL` (Windows).
  - Export:
    ```bash
    GIT_TERMINAL_PROMPT=0
    GIT_NO_LAZY_FETCH=1
    GIT_HTTP_LOW_SPEED_LIMIT=1000
    GIT_HTTP_LOW_SPEED_TIME=15
    CI=true
    DEBIAN_FRONTEND=noninteractive
    PAGER=cat
    ```
- **Verify strictly offline behavior (Linux):** When testing whether a command secretly touches the network, isolate it in an empty rootless network namespace:
  ```bash
  unshare -rn -- <cmd> [args...]
  ```
  Any hidden socket call fails immediately with `ENETUNREACH`.

## 2. Writing Subprocess Code (Python / Shell / Node)

When generating or reviewing scripts that spawn child processes:
- **Never drain `stdout` and `stderr` sequentially.** Multiplex reads concurrently (`subprocess.communicate()`, async I/O, `epoll`/`kqueue`) or redirect to separate files/temp files to avoid pipe-buffer deadlocks.
- **Always tear down the full process tree.** Start children in a new process group (POSIX: `start_new_session=True` / `setsid`) and signal the negative PGID (`-PGID`), or use `taskkill /T` / Win32 Job Objects (`JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE`) on Windows.
- **Avoid process substitution (`tee`) inside timeout wrappers** unless the subshell lifecycle is managed, as it can hold FDs open after the main child dies.
- **Use idle timeouts for long streaming scans.** For healthy multi-minute pipelines (e.g., scanning thousands of repositories), reset the timer whenever output arrives on `stdout`/`stderr` instead of using a short wall-clock timeout.

## 3. Triage on Timeout or Hang (Do Not Blindly Retry)

If a command exits with **`124`** (graceful `SIGTERM` timeout) or **`137`** (forced `SIGKILL` after grace period), **stop and diagnose before retrying**:

1. Check the last 30 lines of `stderr` printed by `run-bounded` for password prompts, pager output, or missing-blob fetch errors.
2. Narrow the cause using the table below:

| Diagnostic | Linux | macOS | Windows |
| :--- | :--- | :--- | :--- |
| **Kernel wait state** | `cat /proc/<pid>/wchan` (check `D` state in `ps`) | `sample <pid> 1` | Resource Monitor -> **Analyze Wait Chain** |
| **Live syscalls** | `strace -f -p <pid>` | `dtruss -p <pid>` *(SIP off)* | Sysinternals **ProcMon** |
| **Open pipes / sockets** | `lsof -p <pid>` / `ss -tupn` | `lsof -p <pid>` | Sysinternals **Process Explorer** / `handle.exe` |

3. Fix the root cause (pass non-interactive flags, disable pagers, set `GIT_NO_LAZY_FETCH=1`, narrow the target scope, or fix pipe draining) **before** increasing `-t`.

## 4. Anti-Patterns to Reject

- Running `kill -9 <parent_pid>` alone without killing the process group/tree.
- Passing `--foreground` to GNU `timeout` when expecting child processes to be cleaned up.
- Relying on default OS TCP keepalive timeouts (often 2+ hours) for stalled HTTP/SSH transfers.
- Blindly bumping `-t 30` to `-t 300` without confirming whether the process is making forward progress.
