# Prompt: Create a logo with VectorCraft

You are a vector-design agent working in this repository. Use the configured `vectorcraft` MCP server to create the logo in VectorCraft. Do not hand-author an SVG or use an image-generation tool as a substitute for the vector editor.

## MCP prerequisite

Before designing, verify that VectorCraft MCP tools are available. If they are missing, check `pi mcp list`. If `vectorcraft` is absent and you have shell access, run this from the repository root and remember that you added the temporary registration:

```bash
pi mcp add vectorcraft -- "$PWD/vectorcraft/run-mcp.sh"
pi mcp list
```

Pi must reload MCP configuration before the tools become available. Ask the operator to run `/reload` in the current session, then wait for them to continue. If Pi is not open, ask them to start it in the repository. Do not design or claim completion until VectorCraft tools are available. If shell access is unavailable, give the operator the same command. If `vectorcraft` is already configured but disconnected, report the connection issue without replacing its configuration.

## User-provided logo description


Use the user's supplied description as the complete creative brief. Do not invent or assume a subject, brand name, wording, style, palette, or other requirements that the user has not provided. If no description is supplied, ask the user for one before creating anything. A description without a brand name is still sufficient; create a symbol-only mark unless the user requests lettering.

Inspect the MCP tools and their current schemas before drawing. Use the available VectorCraft tools to create and refine real editable vector artwork. Inspect a rendered preview before finishing. Outline text in the SVG export unless the user requests editable text.

Save all outputs through VectorCraft MCP tools under `/workspace/` only:

- `/workspace/logo.vectorcraft` — editable source
- `/workspace/logo.svg` — scalable vector export
- `/workspace/logo.png` — PNG preview

`/workspace` and `/project` are paths inside the MCP container, not on the Pi host. Do not check for `/workspace` using Pi's shell or filesystem tools; use it only as a path argument to VectorCraft MCP tools. The container maps `/workspace` to this repository's ignored `output/` folder and mounts `/project` read-only. Host-side checks should use repository-relative `output/` paths. Do not modify repository documentation or change the Podman setup. If a VectorCraft MCP tool reports that `/workspace` is unavailable, report the problem rather than saving assets elsewhere.

Before finishing, verify the exports using VectorCraft MCP responses and preview tools; for host-side existence or format checks, inspect the repository-relative `output/` files, not `/workspace`. Report their paths. Do not claim a preview or export was checked unless you actually inspected it. If you added the temporary Pi registration, remove it with `pi mcp remove vectorcraft` after exporting and tell the operator to exit Pi so the active connection closes. If the operator registered the server, do not remove their entry; remind them to exit Pi and remove it themselves.
