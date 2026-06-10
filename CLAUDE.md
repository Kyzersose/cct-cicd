# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This repo is a self-hosted GitLab CE + GitLab Runner stack managed with Docker Compose. It runs a local CI/CD environment where the runner uses Docker-in-Docker via a mounted socket.

## Common Commands

```bash
# Start the stack (GitLab takes 3–5 minutes to become healthy)
docker compose up -d

# Tail logs for GitLab or the runner
docker compose logs -f gitlab
docker compose logs -f gitlab-runner

# Stop the stack
docker compose down

# Register a runner after GitLab is healthy and you have a token from Admin > CI/CD > Runners
./register-runner.sh <glrt-token>

# Verify registered runners
docker exec gitlab-runner gitlab-runner list

# Open a shell in the GitLab container (e.g., to run gitlab-rails console)
docker exec -it gitlab bash
```

## Architecture

- **`docker-compose.yml`** — defines two services on a shared `gitlab-net` bridge network:
  - `gitlab` — GitLab CE, configured inline via `GITLAB_OMNIBUS_CONFIG`. Puma workers and Sidekiq concurrency are reduced for local use; Prometheus is disabled.
  - `gitlab-runner` — waits for `gitlab` to pass its healthcheck before starting. Mounts `/var/run/docker.sock` so CI jobs can run Docker executor jobs on the host.
- **`.env`** — hostname and port overrides consumed by `docker-compose.yml`. The `GITLAB_ROOT_PASSWORD` line is intentionally commented out; uncomment it only before the very first `docker compose up`.
- **`register-runner.sh`** — one-time setup script. Uses GitLab 16+ runner authentication tokens (`glrt-` prefix). Must be run after the stack is healthy.

## Key Configuration Notes

- The GitLab hostname (`GITLAB_HOSTNAME`) must match whatever DNS/hosts entry you use to reach it in a browser. The runner registers against the same URL.
- All persistent data (config, logs, data, runner config) lives in named Docker volumes — data survives `docker compose down` but is lost on `docker compose down -v`.
- SSH is exposed on port 2222 (mapped to container port 22) to avoid conflicts with the host SSH daemon.
- The runner is tagged `docker,local` and runs untagged jobs, so any `.gitlab-ci.yml` job without an explicit `tags:` block will be picked up.
