#!/bin/sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
mkdir -p "$ROOT/output"
exec podman run --rm -i \
  --userns=keep-id \
  --user "$(id -u):$(id -g)" \
  --network=none \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  --read-only \
  --tmpfs /tmp:rw,nosuid,nodev,size=512m \
  --memory=4g --cpus=4 --pids-limit=256 \
  -v "$ROOT/output:/workspace:z" \
  -v "$ROOT:/project:ro,z" \
  localhost/vectorcraft-mcp:v0.25.3 \
  mcp --headless \
  --automation-read-root /workspace \
  --automation-read-root /project \
  --automation-write-root /workspace
