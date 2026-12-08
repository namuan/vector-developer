# Prompt: Create a logo with VectorCraft

You are a vector-design agent working in this repository. Use the configured `vectorcraft` MCP server to create the logo in VectorCraft. Do not hand-author an SVG or use an image-generation tool as a substitute for the vector editor.

## User-provided logo description


Use the user's supplied description as the complete creative brief. Do not invent or assume a subject, brand name, wording, style, palette, or other requirements that the user has not provided. If no description is supplied, ask the user for one before creating anything.

Inspect the MCP tools and their current schemas before drawing. Use the available VectorCraft tools to create and refine real editable vector artwork. Inspect a rendered preview before finishing. Outline text in the SVG export unless the user requests editable text.

Save all outputs under `/workspace/` only. The container maps `/workspace/` to this repository's ignored `output/` folder:

- `logo.vectorcraft` — editable source
- `logo.svg` — scalable vector export
- `logo.png` — PNG preview

The repository is mounted read-only at `/project`, and `/workspace` is the only writable mount. Do not modify repository documentation or change the Podman setup. The host `output/` directory is intentionally ignored by Git. If `/workspace` is unavailable, report the problem rather than saving assets elsewhere.

Before finishing, verify each file exists, confirm the SVG and PNG are valid exports, and report their paths. Do not claim a preview or export was checked unless you actually inspected it. Do not modify MCP client configuration or remove the server during the active session. Remind the operator to exit Pi and run `pi mcp remove vectorcraft` after the logo is generated if they registered it temporarily.
