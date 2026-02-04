# /skills-configure

Configure agent models and update OpenCode configuration files.

## Purpose

Interactively configure agent models in `opencode.json` and optionally `oh-my-opencode.json`. Ensures agents use correct providers (avoiding direct anthropic/openai if desired).

## When to Run

- After installing skills
- When switching providers (GitLab → GitHub Copilot)
- When agent routing uses wrong models
- To exclude specific providers

## Execution Steps

### Step 1: Detect Configurations

Check for existing config files:

- `~/.config/opencode/opencode.json`
- `~/.config/opencode/oh-my-opencode.json`

Report what was found.

### Step 2: Select Provider

Ask user to select primary provider:

| Provider       | Models Available                                                    |
| -------------- | ------------------------------------------------------------------- |
| GitLab Duo     | opus-4-5, sonnet-4-5, haiku-4-5, gpt-5-2-codex                      |
| GitHub Copilot | claude-opus-4.5, claude-sonnet-4.5, claude-haiku-4.5, gpt-5.2-codex |
| Google         | gemini-3-pro, gemini-3-flash                                        |
| Mixed          | Configure per agent                                                 |

### Step 3: Select Exclusions

Ask which providers to avoid:

- [ ] `anthropic/*` (direct Anthropic API)
- [ ] `openai/*` (direct OpenAI API)
- [ ] `opencode/*` (OpenCode Zen)

### Step 4: Ask About oh-my-opencode

If `oh-my-opencode.json` exists:

> "Also update oh-my-opencode.json? (Y/n)"

### Step 5: Generate Agent Configs

Map agents to appropriate model tiers:

| Agent                                   | Tier       | Example Model                   |
| --------------------------------------- | ---------- | ------------------------------- |
| oracle, ultrabrain, deep                | premium    | gitlab/duo-chat-opus-4-5        |
| plan, general, artistry, writing        | standard   | gitlab/duo-chat-sonnet-4-5      |
| explore, librarian, mcp-manager         | fast       | github-copilot/claude-haiku-4.5 |
| build, sisyphus-junior, quick, refactor | coding     | gitlab/duo-chat-gpt-5-2-codex   |
| multimodal-looker                       | multimodal | google/gemini-3-flash           |

### Step 6: Update opencode.json

```json
{
  "agent": {
    "explore": {
      "mode": "subagent",
      "model": "github-copilot/claude-haiku-4.5",
      "temperature": 0.1,
      "description": "Code quality and pattern analysis"
    },
    "sisyphus-junior": {
      "mode": "subagent",
      "model": "gitlab/duo-chat-gpt-5-2-codex",
      "temperature": 0.1,
      "description": "Primary coding implementation agent"
    }
  },
  "permission": {
    "skill": {
      "*": "allow",
      "mcp-management": "allow"
    }
  }
}
```

### Step 7: Update oh-my-opencode.json (if selected)

Sync agent models to oh-my-opencode.json agents section.

### Step 8: Report

```
Configuration Updated:

Provider: GitLab Duo (primary)
Excluded: anthropic/*, openai/*

Agents configured: 16
  - Premium tier: oracle, ultrabrain, deep
  - Standard tier: plan, general, artistry, writing
  - Fast tier: explore, librarian, mcp-manager
  - Coding tier: build, sisyphus-junior, quick, refactor

Files updated:
  ✅ ~/.config/opencode/opencode.json
  ✅ ~/.config/opencode/oh-my-opencode.json

Backups created:
  - opencode.json.backup
  - oh-my-opencode.json.backup
```
