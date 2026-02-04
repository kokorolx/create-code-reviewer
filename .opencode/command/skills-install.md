# /skills-install

Install OpenCode skills to `~/.config/opencode/skills/`.

## Purpose

Copy skill files from the bundled package or remote source to the global skills directory. Skills provide specialized instructions that can be loaded by agents via `load_skills` parameter.

## Available Skills

| Skill              | Version | Description                                         |
| ------------------ | ------- | --------------------------------------------------- |
| `mcp-management`   | 2.0.0   | MCP tool routing with semantic categorization       |
| `pr-code-reviewer` | 1.0.0   | Senior-level PR code review with parallel subagents |
| `ui-ux-pro-max`    | 1.0.0   | UI/UX design intelligence with 50+ styles           |

## Execution Steps

### Step 1: Check Existing Skills

```bash
ls -la ~/.config/opencode/skills/
```

List currently installed skills and their versions.

### Step 2: Prompt for Selection

Ask user which skills to install:

- Show available skills with descriptions
- Mark already installed skills
- Allow multi-select

### Step 3: Install Skills

For each selected skill:

1. Create directory: `~/.config/opencode/skills/{skill-name}/`
2. Copy `SKILL.md` and any reference files
3. Verify installation

### Step 4: Update Permissions

Add skill permissions to `opencode.json`:

```json
{
  "permission": {
    "skill": {
      "*": "allow",
      "mcp-management": "allow",
      "pr-code-reviewer": "allow",
      "ui-ux-pro-max": "allow"
    }
  }
}
```

### Step 5: Refresh Index

Run `/skills-refresh` to update the skills index.

### Step 6: Report

```
Skills Installed:

  ✅ mcp-management (v2.0.0)
  ✅ pr-code-reviewer (v1.0.0)
  ⏭️ ui-ux-pro-max (skipped)

Location: ~/.config/opencode/skills/
Run /skills-list to see all installed skills.
```

## Usage After Installation

```python
delegate_task(
  subagent_type="mcp-manager",
  load_skills=["mcp-management"],
  prompt="Take a screenshot"
)
```
