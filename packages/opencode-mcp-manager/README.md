# opencode-mcp-manager

Setup script that installs the MCP Manager subagent configuration into OpenCode projects.

## Usage

```bash
npx opencode-mcp-manager
npx opencode-mcp-manager --update
npx opencode-mcp-manager --remove
```

## What it does

- Detects the OpenCode config directory (`~/.config/opencode` or project `.opencode`)
- Installs the MCP Manager skill
- Installs the `/mcp-refresh` command
- Merges the `mcp-manager` agent into `oh-my-opencode.json`
- Tracks installed version for update/remove flows

## Development

```bash
npm run build
```
