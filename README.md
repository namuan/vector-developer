# VectorCraft on Podman

A practical guide to running VectorCraft's headless MCP server in a rootless Podman container. Generated logo files are kept locally in `output/` and are excluded from Git publishing.

## Contents

- [`vectorcraft-podman-mcp-guide.md`](vectorcraft-podman-mcp-guide.md) — build, harden, connect, and validate a headless VectorCraft MCP container; includes an optional GUI path.
- [`agent-prompt.md`](agent-prompt.md) — reusable, intentionally blank-brief prompt for an LLM agent to create and validate a user-described logo through VectorCraft MCP.
- [`vectorcraft/build/Containerfile`](vectorcraft/build/Containerfile) — local headless image build recipe.
- [`vectorcraft/run-mcp.sh`](vectorcraft/run-mcp.sh) — rootless Podman MCP launcher for a client configured to use it.
- [`LICENSE`](LICENSE) — MIT License.

## Quick start: Pi Coding Harness + Podman

Run these commands from the root of the cloned repository. Pi, Podman, and Git should already be installed. The image build needs internet access; no additional host packages are installed. The local VectorCraft source checkout is intentionally ignored by Git and must be fetched separately.

### 1. Start Podman

On macOS or Windows, initialize and start a machine if one does not already exist:

```bash
podman machine init --memory 8192 --cpus 5
podman machine start
```

If a machine already exists but has too little memory, stop it, set its resources, and start it again:

```bash
podman machine stop
podman machine set --memory 8192 --cpus 5
podman machine start
```

On Linux, make sure the rootless Podman service is available. In either case, verify `podman info` succeeds.

### 2. Fetch the pinned source and build the image

```bash
VECTORCRAFT_REF=c390b247d77ec5ee50ac5e2bde6acb41c7fa8b9d
git clone https://github.com/storytold/vectorcraft.git vectorcraft/build/upstream
git -C vectorcraft/build/upstream checkout --detach "$VECTORCRAFT_REF"
podman build \
  --build-arg VECTORCRAFT_REF="$VECTORCRAFT_REF" \
  -t localhost/vectorcraft-mcp:v0.25.3 \
  -f vectorcraft/build/Containerfile \
  vectorcraft/build
```

The pinned checkout and generated files stay local and are excluded from Git. The build may take a while.

### 3. Temporarily register the server with Pi

For the server to be ready from Pi's first turn, register it just before the task:

```bash
mkdir -p output
chmod 700 vectorcraft/run-mcp.sh
pi mcp add vectorcraft -- "$PWD/vectorcraft/run-mcp.sh"
pi mcp list
```

`pi mcp add` adds a user-level entry in `~/.pi/agent/mcp.json`; it does not alter Claude configuration. Run it from the repository root so Pi records the correct absolute launcher path. If Pi is already open, run `/reload`. If you skip this step, `agent-prompt.md` can add the missing entry when shell access is available, then ask you to `/reload` before it continues.

### 4. Generate the logo, then remove the server

Start Pi in this repository with `pi`. Provide your logo brief and, if useful, the instructions in [`agent-prompt.md`](agent-prompt.md). Exported artwork goes to the local `output/` directory, which is ignored by Git. The container mounts the repository read-only and `output/` as its only writable host directory.

If the agent prompt added the entry, it removes the registration after exporting; exit Pi to close the active connection. If you registered it manually, exit Pi and remove it yourself:

```bash
pi mcp remove vectorcraft
pi mcp list
```

Confirm `vectorcraft` is absent from the list; other MCP servers may remain configured. This keeps VectorCraft unavailable to later Pi sessions unless you register it again.

## Validation

The headless setup is validated for the pinned macOS/arm64 baseline; the optional browser GUI is not. See the [deployment reference](vectorcraft-podman-mcp-guide.md) for validation details and the container security boundary. The upstream checkout, Podman image, and generated artwork stay local. No MCP server is currently registered; use the temporary Pi workflow above when needed.

## License and trademark

This project is licensed under the [MIT License](LICENSE). The logo's brand name is illustrative and has not been cleared as a trademark.
