# Change: Add MCP Manager Subagent for Context-Efficient Tool Management

## Why

Currently, MCP tools are loaded directly into the main agent's context window, consuming significant tokens even when tools aren't being used. With dozens of MCP servers (MetaMCP aggregates many), tool definitions alone can consume 100K+ tokens before any work begins. This creates:

1. **Context bloat**: Tool definitions occupy valuable context space
2. **Increased latency**: More tokens = slower responses
3. **Higher costs**: Token consumption scales with tool count
4. **Reduced capacity**: Less room for actual task context

Based on Anthropic's "Code execution with MCP" article and mrgoonie's "mcp-manager" pattern, we can solve this by delegating MCP tool management to a specialized subagent that:
- Loads tools on-demand rather than upfront
- Processes tool results in its own context window
- Returns only relevant results to the main agent
- Keeps the main context "pristine and clean"

**Key Architecture Principle**: The skill follows Anthropic's **3-tier progressive disclosure** architecture:

| Level | Content | When Loaded | Token Cost |
|-------|---------|-------------|------------|
| **Level 1: Metadata** | YAML frontmatter (name, description) | Always at startup | ~100 tokens |
| **Level 2: Instructions** | SKILL.md body (≤200 lines) | When skill activates | <5k tokens |
| **Level 3: Resources** | references/, scripts/, assets/ | On-demand as needed | Unlimited |

This ensures the skill itself doesn't bloat context—only relevant content loads when needed.

## What Changes

- **ADDED**: New `mcp-manager` subagent in `oh-my-opencode.json`
- **ADDED**: New `mcp-management` skill with 3-tier progressive disclosure structure:
  ```
  skills/mcp-management/
  ├── SKILL.md                    # ≤200 lines - Entry point with routing logic
  ├── references/
  │   ├── tool-categories.md      # Category definitions and keywords
  │   ├── tool-execution.md       # How to execute MCP tools
  │   ├── result-handling.md      # Summarization patterns
  │   └── error-handling.md       # Error recovery procedures
  └── assets/
      └── tools.json              # Cached tool catalog (generated)
  ```
- **ADDED**: New `/mcp-refresh` slash command to index and semantically categorize tools
- **ADDED**: Tool cache file at `.opencode/mcp-tools.json` with AI-categorized tool metadata
- **ADDED**: New capability spec for MCP Manager behavior
- **ADDED**: Setup script for easy installation (`npx opencode-mcp-manager`)
- **MODIFIED**: Sisyphus delegation rules to route MCP tool calls through mcp-manager

## Distribution Strategy

**Why not a plugin?**
OpenCode plugins **cannot register agents** — they can only add tools, hooks, and auth. The core value of MCP Manager is the subagent pattern (isolating MCP tools in a separate context window), which requires agent registration via configuration.

**Solution: Setup Script + Configuration**

```bash
# Install MCP Manager
npx opencode-mcp-manager

# Update to latest version
npx opencode-mcp-manager --update

# Remove MCP Manager
npx opencode-mcp-manager --remove
```

The setup script will:
1. Copy `skills/mcp-management/` directory (SKILL.md + references/) to correct location
2. Copy `.opencode/command/mcp-refresh.md` to correct location
3. Merge `mcp-manager` agent into `oh-my-opencode.json`
4. Initialize `.opencode/mcp-tools.json` cache (optional)
5. Track version for future updates

## Skill Architecture: 3-Tier Progressive Disclosure

The `mcp-management` skill follows Anthropic's recommended architecture:

### Level 1: YAML Frontmatter (Always Loaded ~100 tokens)
```yaml
---
name: mcp-management
description: >-
  MCP tool routing and execution. Use when needing browser automation,
  GitHub operations, GraphQL queries, documentation lookup, or sequential
  reasoning. Delegates to mcp-manager subagent for context isolation.
---
```

### Level 2: SKILL.md Body (Loaded When Activated <5k tokens)
- ≤200 lines maximum
- Quick reference table linking to references/
- Core routing logic and decision tree
- Navigation map to detailed documentation

### Level 3: References (Loaded On-Demand)
```
references/
├── tool-categories.md      # 200-300 lines - Category definitions
├── tool-execution.md       # 200-300 lines - Execution patterns
├── result-handling.md      # 200-300 lines - Summarization rules
└── error-handling.md       # 200-300 lines - Error recovery
```

**Why This Matters**: A monolithic 1000+ line SKILL.md would load entirely when activated, consuming tokens even for irrelevant sections. With progressive disclosure, only the ~200 line entry point loads initially, and specific references load only when needed.

**Architecture Flow:**
```
┌─────────────────────────────────────────────────────────────────┐
│              npx opencode-mcp-manager (Setup Script)            │
│                                                                  │
│  1. Copies skill file to skills/mcp-management/SKILL.md         │
│  2. Copies command to .opencode/command/mcp-refresh.md          │
│  3. Merges agent config into oh-my-opencode.json                │
│  4. Supports --update and --remove flags                        │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     /mcp-refresh Command                         │
│  1. Agent enumerates ALL tools in its context (introspection)   │
│  2. Extract tool name + description for each tool               │
│  3. AI semantically categorizes tools (single holistic pass)    │
│  4. Generate categories with keywords for routing               │
│  5. Save to .opencode/mcp-tools.json                            │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Main Agent (Sisyphus)                         │
│  Context: Task description, code, conversation history           │
│  NO MCP tool definitions loaded                                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ delegate_task(subagent_type="mcp-manager", ...)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                   MCP Manager Subagent                           │
│  1. Read .opencode/mcp-tools.json (if exists)                   │
│  2. Match task to tool category                                  │
│  3. Load only relevant tool definitions                          │
│  4. Execute tool call(s)                                         │
│  5. Filter/summarize results                                     │
│  6. Return concise result to main agent                          │
└─────────────────────────────────────────────────────────────────┘
```

**Tool Cache Format (.opencode/mcp-tools.json):**
```json
{
  "version": "2.0.0",
  "generated_at": "2026-01-27T02:00:00Z",
  "tool_count": 75,
  "categories": {
    "browser-automation": {
      "name": "Browser Automation",
      "description": "Web page interaction, screenshots, DOM manipulation, navigation",
      "keywords": ["screenshot", "click", "navigate", "page", "browser", "DOM", "element", "form"],
      "tools": ["MetaMCP_chrome-devtools__take_screenshot", "MetaMCP_chrome-devtools__click"]
    },
    "version-control": {
      "name": "Version Control",
      "description": "Git operations, pull requests, issues, code review",
      "keywords": ["PR", "pull request", "issue", "commit", "branch", "merge", "review", "git"],
      "tools": ["MetaMCP_github-zengaming__get_pull_request", "MetaMCP_github-zengaming__list_issues"]
    },
    "communication": {
      "name": "Communication",
      "description": "Messaging, channels, notifications across platforms",
      "keywords": ["message", "channel", "post", "send", "notify", "chat"],
      "tools": ["slack_post_message", "slack_list_channels"]
    }
  },
  "tools": {
    "MetaMCP_chrome-devtools__take_screenshot": {
      "category": "browser-automation",
      "description": "Take a screenshot of the page or element"
    },
    "slack_post_message": {
      "category": "communication", 
      "description": "Post a message to a Slack channel"
    }
  }
}
```

**Key Design Principles:**
1. **Semantic categorization** - Tools are grouped by what they DO, not where they come from
2. **AI-generated categories** - No hardcoded prefix patterns; AI analyzes each tool's name + description
3. **Generic for all users** - Works with any MCP configuration (MetaMCP, standalone servers, custom tools)
4. **Single holistic pass** - All tools analyzed together for consistent categorization (~$0.01 cost)

## Impact

- **Affected specs**: None existing (new capability)
- **Affected code**: 
  - `oh-my-opencode.json` - Add mcp-manager agent config
  - `skills/mcp-management/` - New skill directory with 3-tier structure:
    - `SKILL.md` - Entry point (≤200 lines)
    - `references/` - Detailed documentation (loaded on-demand)
    - `assets/` - Tool cache and templates
  - `.opencode/command/mcp-refresh.md` - New slash command
  - `.opencode/mcp-tools.json` - Tool cache file (generated)
- **New npm package**: `opencode-mcp-manager` (setup script)
- **Token savings**: Estimated 80-95% reduction in MCP-related context usage
- **Skill token efficiency**: 4-5x improvement via progressive disclosure (200 lines vs 1000+ lines)
- **Performance**: Slight latency increase for tool calls (subagent overhead), but overall faster due to smaller main context
- **Breaking changes**: None - existing direct MCP calls still work, this is an optimization layer

## Why Setup Script Instead of Plugin?

| Aspect | Plugin | Setup Script |
|--------|--------|--------------|
| Agent Registration | ❌ Not supported | ✅ Via config merge |
| npm Distribution | ✅ Yes | ✅ Yes (npx) |
| Easy Install | ✅ One line | ✅ One line |
| Updates | ✅ npm update | ✅ --update flag |
| Customization | ⚠️ Limited | ✅ Edit config files |
| Transparency | ⚠️ Packaged code | ✅ Visible files |

**Future**: If OpenCode adds agent registration to the plugin API, we can migrate to a full plugin approach.
