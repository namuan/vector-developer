# VectorCraft on Podman: deployment reference

This is the technical companion to the repository's [Pi quick start](README.md). Follow the README for the one-time build and the temporary Pi registration used during a logo task. This document explains the tested container boundary, platform notes, optional GUI, and troubleshooting without repeating the setup commands.

## Tested baseline

The headless deployment was built and tested on macOS with rootless Podman 5.8.2 on arm64, using an 8 GiB Podman machine. It uses VectorCraft `v0.25.3` at commit `c390b247d77ec5ee50ac5e2bde6acb41c7fa8b9d`. CLI startup, runtime libraries, MCP initialization and tool discovery, drawing, host-mounted SVG export, and the launcher's filesystem restrictions were verified. The optional GUI has not been tested. Other source revisions, architectures, Podman versions, and GUI images need their own validation.

## Architecture and data flow

```mermaid
flowchart LR
    A[Pi session] -->|stdio, on demand| B[Rootless Podman MCP container]
    B -->|read-only| C[Repository at /project]
    B -->|read/write| D[Ignored output/ at /workspace]
```

The README adds a user-level Pi MCP registration before the task and removes it after Pi exits; the entry does not expire automatically. No Claude Code configuration is required.

The repository contains the Containerfile and launcher for the pinned build. The upstream source checkout under `vectorcraft/build/upstream/` is intentionally ignored by Git and must be cloned locally before building. The image remains in Podman's local image store; it is not published with this repository.

## Runtime security boundary

The repository launcher, [`vectorcraft/run-mcp.sh`](vectorcraft/run-mcp.sh), applies these restrictions:

| Control | Effect |
|---|---|
| Rootless Podman, `keep-id`, explicit host UID/GID | Avoids running as root and preserves file ownership |
| `--network=none` | Blocks container network access while the MCP server is running |
| Dropped capabilities and `no-new-privileges` | Reduces privilege escalation paths |
| Read-only container filesystem and bounded `/tmp` tmpfs | Prevents writes to the container image filesystem |
| CPU, memory, and PID limits | Bounds runtime resource use |
| Repository mounted read-only at `/project` | Allows project inspection without container writes to project files |
| Ignored `output/` mounted read/write at `/workspace` | Keeps generated files local and writable |
| Automation read roots `/project` and `/workspace`; write root `/workspace` | Restricts VectorCraft automation writes to output |

The launcher also sets a 4 GiB container memory limit. On macOS or Windows, the Podman VM needs enough memory for both its own overhead and the build; the tested VM had 8 GiB. Image building needs network access for the base images and Rust dependencies, but the running MCP container does not.

Do not mount the host home directory, Podman socket, SSH credentials, or unrelated secrets. The optional GUI container below has separate security considerations and is not covered by the headless boundary.

## Optional browser GUI

The headless Pi workflow does not require a GUI. The LinuxServer.io Craft Apps image is only a candidate for manual artwork inspection; its VectorCraft contents, architecture support, ports, and permissions have not been validated here. Review its current documentation before use. Browser-streamed desktops may expose a terminal and may have no authentication by default. Bind to loopback only and never expose the default configuration to the internet.

A starting point, not a verified command, is:

```bash
mkdir -p vectorcraft/config output
podman run -d \
  --name=craft-apps \
  --shm-size=1gb \
  -p 127.0.0.1:3001:3001 \
  -e PUID="$(id -u)" \
  -e PGID="$(id -g)" \
  -e TZ=UTC \
  -v "$PWD/vectorcraft/config:/config:Z" \
  -v "$PWD/output:/workspace:z" \
  lscr.io/linuxserver/craft-apps:latest
```

Pin a validated image digest instead of `latest` for repeatable use. Check the image's documented UID/GID behavior before adjusting permissions. Do not recursively change host ownership as a first troubleshooting step. Avoid editing the same document in the GUI and MCP process at the same time; the shared directory is file exchange, not live collaborative editing.

## Platform and troubleshooting notes

- **Podman machine on macOS or Windows:** Start a machine before building or running. If builds run out of memory, stop the machine and increase its memory; the tested build used an 8 GiB machine.
- **Linux:** Use rootless Podman and confirm the service is available with `podman info`.
- **Build errors:** Confirm the ignored upstream checkout is at the exact commit supplied to `VECTORCRAFT_REF`; check available memory and network access for image/package downloads.
- **MCP connection errors:** Run `pi mcp list`; inspect `/mcp` in Pi. After changing the Pi MCP configuration while Pi is open, run `/reload`.
- **Permission errors:** Check host ownership, UID/GID mapping, and SELinux mount labels. Do not disable SELinux or run privileged as a workaround.
- **Missing fonts or libraries:** Check the runtime packages in the `Containerfile` and compare with the selected VectorCraft revision.
- **GUI problems:** Treat the candidate image as unverified; consult its current logs and documentation before changing permissions or exposing ports.

For the temporary Pi MCP lifecycle, build command, and output locations, use the [README quick start](README.md) as the source of truth.

## References

- VectorCraft source: https://github.com/storytold/vectorcraft
- VectorCraft releases: https://github.com/storytold/vectorcraft/releases
- Development documentation: https://github.com/storytold/vectorcraft/blob/main/docs/development.md
- Cargo manifest: https://github.com/storytold/vectorcraft/blob/main/Cargo.toml
- LinuxServer.io Craft Apps: https://docs.linuxserver.io/images/docker-craft-apps/
- Podman run reference: https://docs.podman.io/en/stable/markdown/podman-run.1.html
- MCP specification: https://modelcontextprotocol.io/specification/
