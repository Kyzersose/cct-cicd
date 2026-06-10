#!/usr/bin/env bash
# Run this AFTER GitLab is healthy and you have a runner authentication token.
#
# GitLab 16+ workflow:
#   1. Log in to GitLab as root
#   2. Go to Admin > CI/CD > Runners > New instance runner
#   3. Copy the token (starts with "glrt-")
#   4. Run this script:  ./register-runner.sh <token>

set -euo pipefail

TOKEN=${1:?"Usage: $0 <runner-auth-token>"}
GITLAB_URL=${GITLAB_URL:-"http://gitlab.local"}

docker exec -it gitlab-runner gitlab-runner register \
  --non-interactive \
  --url "${GITLAB_URL}" \
  --token "${TOKEN}" \
  --executor "docker" \
  --docker-image "alpine:latest" \
  --docker-volumes "/var/run/docker.sock:/var/run/docker.sock" \
  --description "local-docker-runner" \
  --tag-list "docker,local" \
  --run-untagged="true" \
  --locked="false"

echo ""
echo "Runner registered. Verify with:"
echo "  docker exec gitlab-runner gitlab-runner list"
