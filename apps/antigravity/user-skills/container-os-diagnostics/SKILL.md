---
name: container-os-diagnostics
description: >-
  Docker/Compose OS & network SRE guardrails (PID 1 reaping, DNS/TLS stalls,
  D-state mounts, pipe deadlocks). Use when writing Dockerfiles/Compose or
  debugging hung containers.
---

# Container & OS-Level Diagnostics Skill

Apply these low-level systems and networking guardrails whenever building, running, or debugging Docker / container workloads. Pair with **`bounded-subprocess-execution`** whenever invoking container CLI commands or subprocesses.

---

## 1. Hardened Container Defaults (Least Privilege & Safety)

- **Non-root user:** Always create and switch to an unprivileged `USER` in the `Dockerfile` (e.g., `useradd --create-home --shell /usr/sbin/nologin app`).
- **Read-only root filesystem:** Run batch/untrusted jobs with `--read-only` and explicitly mount writable scratch space via RAM-backed `tmpfs`:
  `--tmpfs /tmp:rw,noexec,nosuid,size=512m`
- **Drop capabilities & prevent escalation:** Always pass `--cap-drop=ALL --security-opt=no-new-privileges:true`.
- **Network isolation for offline stages:** Use `--network=none` for classification, reporting, parsing, or static checks that should never make sockets.
- **PID 1 reaping (`--init`):** Use `docker run --init` (or `init: true` in Compose) whenever a container spawns child processes so orphaned grandchildren are reaped cleanly and don't pile up as zombies (`Z` state) or ignore `SIGTERM`.
- **Pinned, maintained images:** Pin explicit version tags or digests (never rely on `:latest` in production); never ship archived/unmaintained upstream images (e.g., use **Garage** or **SeaweedFS**, not archived MinIO CE).
- **Secret boundaries:** Never bake PATs, keys, or `.env` into image layers; mount via `--env-file` (`chmod 600`) or Docker secrets.

---

## 2. Hidden Blocking & "Liar" Calls Inside Containers

Before trusting any command inside a container to be "local and fast," check for these five traps:

1. **NSS / DNS stalls:** `id`, `ls -l`, `getpwuid()`, or `getaddrinfo()` can block over Unix sockets (`sssd`/`systemd-resolved`) and wait on broken DNS search domains.
2. **Stale bind/NFS/SMB mounts (`D` state):** A thread stuck in `TASK_UNINTERRUPTIBLE` (`D`) inside the kernel VFS ignores **even `SIGKILL` (`kill -9`)**. Check `/proc/<pid>/wchan` before blaming Docker.
3. **Half-open TCP keepalive black holes:** Default Linux `net.ipv4.tcp_keepalive_time` is **7,200s (2h)**. Always configure app/CLI low-speed and connect timeouts (e.g., `GIT_HTTP_LOW_SPEED_LIMIT=1000`, `GIT_HTTP_LOW_SPEED_TIME=15`, `AbortController`, `CURLOPT_TIMEOUT`).
4. **PTY / pager starvation:** Never allocate `-t` on headless/CI runs where `isatty(1)` causes `git log`, `psql`, or `man` to spawn `less` and wait forever for `q`. Always sever stdin (`< /dev/null`) and set `PAGER=cat`.
5. **Lazy promisor fetches:** On partial clones (`--filter=blob:none`), `git ls-tree -l` / `git diff` silently fetch missing blobs over the network. Always set `GIT_NO_LAZY_FETCH=1`.

---

## 3. Pipe Deadlocks & Process-Tree Cleanup

- **Never drain `stdout` and `stderr` sequentially.** Use `communicate()`, async multiplexing (`epoll` on Linux, `kqueue` on macOS, named pipes + `FILE_FLAG_OVERLAPPED`/IOCP on Windows), or redirect streams to temp files.
- **Remember OS pipe buffer sizes:** ~64 KiB Linux (`pipe2`), 16–64 KiB macOS, ~4 KiB default Windows (`CreatePipe`).
- **Orphaned grandchildren hold write-end FDs open:** Even after a child exits (`Z` state), `read()` will never see EOF if a grandchild inherited the pipe's write FD. Always start children in their own process group (`start_new_session=True` / `setsid`) and kill the **entire group** (`-PGID` on POSIX, `taskkill /T` or Win32 Job Objects on Windows).

---

## 4. Live Container Forensics Cheatsheet (Before Increasing Timeouts)

When a container or Compose service stalls, **diagnose first—never blindly bump timeouts**:

| What to Check | Command |
| :--- | :--- |
| Running processes inside container | `docker top <container> -eo pid,ppid,stat,wchan:24,cmd` |
| Kernel wait state (`D` vs `S`) | `docker exec <container> cat /proc/<pid>/wchan` |
| Open pipes / sockets / FDs | `lsof -p <pid>` · `ss -tupn` |
| Live syscalls *(when permitted)* | `strace -f -p <pid>` |
| Prove strictly offline (Linux) | `unshare -rn -- <cmd> [args...]` *(hidden sockets fail with `ENETUNREACH`)* |
| Validate Compose syntax & ports | `docker compose config -q` · `docker ps --format "table {{.Names}}\t{{.Ports}}\t{{.Status}}"` |
| Check volume/port collisions | Verify host ports aren't already bound by another Compose stack before `up -d` |

---

## 5. Compose & Startup Checklist

- Gate dependent services (`keycloak`, `app`) behind real **healthchecks** (`pg_isready`, HTTP live check) using `depends_on: condition: service_healthy`.
- Know that **IdP/DB seed imports** (like Keycloak `--import-realm`) skip overwriting already-populated schemas—when changing realm clients/roles, reset the schema or apply via API/CLI explicitly.
- Keep **dev** (`npm run dev` on host → Dockerized Postgres/Keycloak) and **prod** (app in its own container alongside Postgres/Keycloak/Garage) clearly separated.
- Cleanly stop stacks with `docker compose stop` (preserves volumes/data) rather than `down -v` unless a full wipe is intended.
