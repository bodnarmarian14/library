# Practice environment — DevOps Foundations

A disposable sandbox for the exercises in the course. Nothing here touches
your real machine except through Docker.

## Start it

```
cd devenv
docker compose up -d
docker compose exec practice bash
```

Or open `courses/devops-foundations/devenv` in VS Code / Claude Code and
"Reopen in Container" — it uses the same `docker-compose.yml`.

## What's inside

| Tool | Why |
|---|---|
| Ubuntu 24.04 + standard CLI tools | `ip`, `ss`, `dig`, `traceroute`, `tcpdump`, `nmap`, `curl`, `strace`, `lsof`, `htop` |
| `supervisord` | stands in for `systemctl`/`journalctl` — see the caveat below |
| Docker CLI (socket-mounted) | `docker build/run/ps/logs/inspect` against sibling containers |
| `kubectl` + `kind` | a real, disposable Kubernetes cluster |
| `break.sh` | plants (and undoes) one fault at a time, see below |

Two other services come up alongside `practice`:

- **web** — a plain nginx, used in the networking chapter's "can't reach
  the server" exercise.
- **broken-api** — *intentionally* broken: `docker-compose.yml` doesn't
  set `DATABASE_URL`, so it exits immediately. Chapter 4's exercise is to
  find that with `docker compose logs`/`docker inspect` and fix the
  compose file (not the app).

## The systemd caveat

Real `systemd` doesn't run cleanly as PID 1 in a plain container, so this
box uses `supervisord` to manage a toy "web" service instead:

```
sudo supervisorctl status
sudo supervisorctl restart web
tail -f /var/log/supervisor/web.*.log
```

Wherever a lesson says `systemctl`/`journalctl`, that's what a real Linux
host or VM gives you — use the commands above here instead. The ideas
(check status, read logs, restart) are identical either way.

## break.sh — plant a fault on purpose

```
break.sh perm     # an app directory gets owned by the wrong user
break.sh dns      # api.internal resolves to the wrong address
break.sh disk     # /var/log fills up
break.sh conn     # port 9000 gets silently dropped
break.sh k8s      # deletes the ConfigMap a Deployment needs (needs kind, below)
break.sh final    # plants perm + dns + conn together, for the Chapter 7 project
break.sh reset    # undoes all of the above (except k8s — see below)
```

## Kubernetes exercises (kind)

```
kind create cluster --config k8s/kind-config.yaml
kubectl apply -f k8s/namespace.yaml -f k8s/configmap.yaml -f k8s/deployment.yaml
kubectl -n practice get pods
```

Then `break.sh k8s` to induce a `CrashLoopBackOff`, and
`kubectl apply -f k8s/configmap.yaml` to put it back.

## Incident log bundle

`incident/` has two real-looking log files for the "ask Claude to triage
a log bundle" exercise in Chapter 6 — read-only, nothing to run.
