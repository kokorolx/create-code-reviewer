# /skills-list

List all installed OpenCode skills.

## Purpose

Display installed skills with their metadata, versions, and usage information.

## Execution Steps

### Step 1: Scan Skills Directory

```bash
ls ~/.config/opencode/skills/
```

For each directory, check for `SKILL.md` file.

### Step 2: Parse Skill Metadata

For each skill, extract from YAML frontmatter:

- `name`
- `description`
- `version` (from metadata)
- `compatibility`

### Step 3: Check Index Status

Read `~/.config/opencode/.opencode/skills-index.json` if exists:

- Show index age
- Show if skills are indexed

### Step 4: Display Results

```
Installed Skills
────────────────────────────────────────────────────────────

  mcp-management (v2.0.0)
  MCP tool routing and execution with semantic categorization
  Use with: mcp-manager agent

  pr-code-reviewer (v1.0.0)
  Senior-level PR code review with parallel subagents
  Use with: any agent

  ui-ux-pro-max (v1.0.0)
  UI/UX design intelligence with 50+ styles
  Use with: visual-engineering agent

────────────────────────────────────────────────────────────
Skills directory: ~/.config/opencode/skills/
Index: 3 skills, updated 2h ago

Commands:
  /skills-install   - Install new skills
  /skills-refresh   - Rebuild skills index
  /skills-configure - Configure agent models
```

## Output Format

For each skill show:

1. Name and version
2. Description (truncated to 70 chars)
3. Recommended agent to use with
4. Any compatibility notes
