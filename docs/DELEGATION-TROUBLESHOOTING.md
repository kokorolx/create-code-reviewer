# Delegation Troubleshooting Guide

## Problem: Subagents Return Empty Responses or Use Wrong Provider

### Symptoms
- `delegate_task(category='quick', ...)` completes but produces no output
- Session shows empty assistant messages
- Tasks complete in ~14s but nothing happens
- Subagents use `anthropic` provider when you don't have it configured

### Root Causes

#### 1. Hardcoded Fallback Chain
The `CATEGORY_MODEL_REQUIREMENTS` in oh-my-opencode has hardcoded fallback chains that only include:
- `anthropic`
- `openai`
- `google`
- `github-copilot`
- `opencode`
- `zai-coding-plan`

**`gitlab` is NOT in the fallback chain!**

#### 2. Stale Connected Providers Cache
Location: `~/.cache/oh-my-opencode/connected-providers.json`

This cache may list providers as "connected" even if they're not functional (no API key, wrong config, etc.). The fallback chain uses this cache to select providers.

#### 3. Config Not Reloaded
Changes to `oh-my-opencode.json` require OpenCode restart to take effect.

---

## Solutions

### Quick Fix: Run the Automation Script
```bash
~/.config/opencode/scripts/fix-delegation-providers.sh
```

### Manual Fix

#### Step 1: Add `categories` section to oh-my-opencode.json
Add this to `~/.config/opencode/oh-my-opencode.json`:

```json
{
  "categories": {
    "quick": {
      "model": "gitlab/duo-chat-gpt-5-2-codex",
      "description": "Trivial tasks"
    },
    "visual-engineering": {
      "model": "gitlab/duo-chat-gpt-5-2-codex",
      "description": "Frontend, UI/UX"
    },
    "ultrabrain": {
      "model": "gitlab/duo-chat-opus-4-5",
      "description": "Deep reasoning"
    },
    "deep": {
      "model": "gitlab/duo-chat-opus-4-5",
      "description": "Autonomous problem-solving"
    },
    "artistry": {
      "model": "gitlab/duo-chat-sonnet-4-5",
      "description": "Creative approaches"
    },
    "unspecified-low": {
      "model": "github-copilot/claude-haiku-4.5",
      "description": "Low effort tasks"
    },
    "unspecified-high": {
      "model": "gitlab/duo-chat-sonnet-4-5",
      "description": "High effort tasks"
    },
    "writing": {
      "model": "gitlab/duo-chat-sonnet-4-5",
      "description": "Documentation"
    }
  }
}
```

#### Step 2: Update Connected Providers Cache
Edit `~/.cache/oh-my-opencode/connected-providers.json`:

```json
{
  "connected": [
    "gitlab",
    "github-copilot",
    "cli-proxy-api"
  ],
  "updatedAt": "2026-02-02T17:10:00.000Z"
}
```

Remove any providers you don't have functional API keys for:
- Remove `anthropic` if no Anthropic API key
- Remove `openai` if no OpenAI API key
- Remove `google` if no Google AI API key
- Remove `perplexity` if no Perplexity API key

#### Step 3: Restart OpenCode
The config is loaded at startup, so restart is required.

---

## Verification

After fixing, test with:
```
delegate_task(category='quick', load_skills=[], description='Test', prompt='Create /home/agent/test.txt with content "test"')
```

Check the file was created:
```bash
cat /home/agent/test.txt
```

---

## Available Providers Reference

### Your Configured Providers
| Provider | Models | Status |
|----------|--------|--------|
| `gitlab` | duo-chat-opus-4-5, duo-chat-sonnet-4-5, duo-chat-gpt-5-2-codex | Active |
| `github-copilot` | claude-haiku-4.5, gpt-5.2-codex | Active |
| `cli-proxy-api` | qwen3-coder-plus, gemini-2.5-flash, etc. | Active |

### Model Format
Always use `provider/model` format:
- `gitlab/duo-chat-gpt-5-2-codex`
- `github-copilot/claude-haiku-4.5`
- `cli-proxy-api/qwen3-coder-plus`

---

## Related Files
- Config: `~/.config/opencode/oh-my-opencode.json`
- OpenCode config: `~/.config/opencode/opencode.json`
- Providers cache: `~/.cache/oh-my-opencode/connected-providers.json`
- Fix script: `~/.config/opencode/scripts/fix-delegation-providers.sh`

---

## Date: 2026-02-02
## Issue discovered while: Delegating Java DI Hello World task to subagents
