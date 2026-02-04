# /skills-refresh

Re-index all installed skills and create a unified skill registry.

## Purpose

Create a skill index in `~/.config/opencode/.opencode/skills-index.json` by scanning all skill directories and extracting metadata from SKILL.md files. This enables fast skill discovery and routing.

## When to Run

- After installing new skills (`/skills-install`)
- After manually adding/removing skills
- When skill routing seems incorrect
- Periodically to keep index fresh

## Execution Steps

### Step 1: Scan Skill Directories

Search these locations for `SKILL.md` files:

1. `~/.config/opencode/skills/*/SKILL.md` (global)
2. `.opencode/skills/*/SKILL.md` (project)
3. `~/.claude/skills/*/SKILL.md` (Claude-compatible global)
4. `.claude/skills/*/SKILL.md` (Claude-compatible project)

### Step 2: Extract Metadata

For each SKILL.md found, parse YAML frontmatter:

```yaml
---
name: skill-name
description: "Skill description"
compatibility: "OpenCode with any MCP server"
metadata:
  author: Sisyphus
  version: "2.0.0"
---
```

Also scan markdown body for:

- Trigger phrases (from "When to Use" sections)
- Categories (from tool/category references)
- Agent associations

### Step 3: Build Routing Rules

Create routing rules based on:

- Skill triggers → skill name mapping
- Agent → applicable skills mapping

### Step 4: Write Index File

Write `~/.config/opencode/.opencode/skills-index.json`:

```json
{
  "version": "1.0.0",
  "generated_at": "2026-02-02T10:00:00Z",
  "description": "Global skill index for OpenCode",
  "skill_count": 3,
  "skills": {
    "mcp-management": {
      "name": "mcp-management",
      "description": "MCP tool routing...",
      "path": "~/.config/opencode/skills/mcp-management/SKILL.md",
      "version": "2.0.0",
      "triggers": ["MCP", "browser", "screenshot", "GitHub API"]
    }
  },
  "routing_rules": {
    "by_trigger": {
      "mcp": "mcp-management",
      "browser": "mcp-management",
      "pr review": "pr-code-reviewer"
    },
    "by_agent": {
      "mcp-manager": ["mcp-management"],
      "visual-engineering": ["ui-ux-pro-max"]
    }
  }
}
```

### Step 5: Report Summary

```
Skills Index Refreshed:

Skills Found:
  - mcp-management (v2.0.0)
  - pr-code-reviewer (v1.0.0)
  - ui-ux-pro-max (v1.0.0)

Summary:
  - Total skills: 3
  - Global skills: 3
  - Project skills: 0
  - Index: ~/.config/opencode/.opencode/skills-index.json

Routing rules generated for 12 triggers.
```

## Related Commands

- `/skills-install` - Install new skills
- `/skills-list` - List installed skills
- `/skills-configure` - Configure agent models
- `/mcp-refresh` - Refresh MCP tools cache
