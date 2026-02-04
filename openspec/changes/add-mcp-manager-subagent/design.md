# Design: MCP Manager Subagent

## Context

The current OpenCode architecture loads all MCP tool definitions into the main agent's context window at startup. With MetaMCP aggregating multiple MCP servers (chrome-devtools, github, graphql-tools, context7, sequential-thinking, etc.), this results in:

- 50+ tool definitions loaded upfront
- ~100-150K tokens consumed before any task begins
- Reduced effective context for actual work
- Higher API costs per request

**Stakeholders:**
- Main orchestrator agent (Sisyphus) - needs efficient tool access
- Subagents - may need MCP tools for specific tasks
- Users - want faster, cheaper responses

## Goals / Non-Goals

### Goals
1. Reduce main context MCP token usage by 80%+
2. Provide on-demand tool discovery and execution
3. Maintain full MCP functionality (no feature regression)
4. Enable intelligent tool selection based on task description
5. Support tool result filtering/summarization before returning to main agent
6. **NEW**: Provide `/mcp-refresh` command to cache and categorize tools locally

### Non-Goals
1. Replacing direct MCP access entirely (still available for simple cases)
2. Caching tool results across sessions (stateless per invocation)
3. Modifying MCP server configurations
4. ~~Supporting non-MetaMCP MCP servers (initially)~~ **REMOVED** - Now supports ALL MCP configurations via semantic categorization

## Decisions

### Decision 1: Dedicated Subagent vs Skill-Only Approach

**Decision:** Create a dedicated `mcp-manager` subagent with its own model configuration.

**Alternatives considered:**
- **Skill-only**: Just create a skill that any agent can load
  - Rejected: Skills don't have their own context window; tools would still bloat the calling agent's context
- **Code execution sandbox**: Execute MCP calls in a sandboxed environment
  - Rejected: Requires additional infrastructure; subagent approach works within existing OpenCode patterns

**Rationale:** A dedicated subagent has its own context window, isolating MCP tool definitions from the main agent. This matches the mrgoonie pattern and Anthropic's recommendations.

### Decision 2: Model Selection for MCP Manager

**Decision:** Use `gitlab/duo-chat-haiku-4-5` (fastest model) for mcp-manager.

**Rationale:**
- MCP tool selection is relatively simple pattern matching
- Speed is critical since this adds a delegation hop
- Lower cost per invocation
- Haiku's 73.3% SWE-bench is sufficient for tool routing

### Decision 3: Tool Discovery Strategy - Progressive Disclosure with Local Cache

**Decision:** Two-tier discovery with local cache file.

**Approach:**
1. **Tier 1 - Cached Metadata** (fast, offline):
   - `/mcp-refresh` command generates `.opencode/mcp-tools.json`
   - Contains tool IDs, descriptions, and categories
   - MCP Manager reads this first for routing decisions
   
2. **Tier 2 - Full Schema** (on-demand):
   - When a tool is selected, load full schema via `Tool.list()`
   - Only loads schemas for tools actually being used

**Cache File Location:** `.opencode/mcp-tools.json`

**Why local file vs in-memory:**
- Persists across sessions
- Can be version-controlled or shared
- Enables manual editing/customization of categories
- Works offline after initial refresh

### Decision 4: Tool Categorization - Semantic AI Analysis

**Decision:** Pure semantic categorization using AI analysis of tool names and descriptions. No prefix-based matching.

**Why NOT prefix-based:**
- Users have varying MCP configurations (MetaMCP, standalone servers, custom tools)
- Prefix only tells us the MCP server name, not what the tool DOES
- Custom servers have unpredictable naming conventions
- The goal is to categorize by FUNCTION, not by SOURCE

**Categorization Algorithm (Semantic):**
```
1. Agent enumerates ALL tools in its context
   └─ The agent can introspect its own function definitions
   
2. For each tool, extract:
   └─ id: Full tool identifier (e.g., "MetaMCP_chrome-devtools__click")
   └─ description: Tool description from function definition
   
3. AI analyzes ALL tools in a single holistic pass:
   └─ Groups tools by semantic similarity (what they DO)
   └─ Creates category names, descriptions, and routing keywords
   └─ Example: "click" + "Clicks on element" → browser-automation
   └─ Example: "post_message" + "Send to Slack" → communication
   
4. Output structured JSON with categories and tool mappings
```

**Example AI Categorization:**
| Tool ID | Description | AI-Assigned Category |
|---------|-------------|---------------------|
| `MetaMCP_chrome-devtools__click` | "Clicks on the provided element" | browser-automation |
| `slack_post_message` | "Post a message to a Slack channel" | communication |
| `notion_create_page` | "Create a new Notion page" | productivity |
| `custom_db_query` | "Execute SQL query on database" | database |

**Why single holistic pass:**
- AI sees all tools together, enabling consistent categorization
- Cross-tool context helps identify patterns
- Cost: ~$0.01 for 50-100 tools (~4K tokens)
- Avoids category drift from per-tool analysis

### Decision 5: Skill Structure - 3-Tier Progressive Disclosure

**Decision:** Structure the `mcp-management` skill using Anthropic's 3-tier progressive disclosure architecture.

**Why this matters:**
- A monolithic 1000+ line SKILL.md loads entirely when activated, wasting tokens
- With progressive disclosure, only ~200 lines load initially
- Detailed references load on-demand when specific functionality is needed
- Achieves 4-5x token efficiency improvement

**Skill Structure:**
```
skills/mcp-management/
├── SKILL.md                    # ≤200 lines - Entry point
│   ├── YAML frontmatter        # Level 1: ~100 tokens (always loaded)
│   └── Body                    # Level 2: <5k tokens (when activated)
├── references/                 # Level 3: On-demand
│   ├── tool-categories.md      # Category definitions and keywords
│   ├── tool-execution.md       # How to execute MCP tools
│   ├── result-handling.md      # Summarization patterns
│   └── error-handling.md       # Error recovery procedures
└── assets/
    └── tools.json              # Cached tool catalog (generated)
```

**YAML Frontmatter (Level 1):**
```yaml
---
name: mcp-management
description: >-
  MCP tool routing and execution. Use when needing browser automation,
  GitHub operations, GraphQL queries, documentation lookup, or sequential
  reasoning. Delegates to mcp-manager subagent for context isolation.
---
```

**SKILL.md Body Requirements (Level 2):**
- Maximum 200 lines
- Quick reference table with links to references/
- Core routing decision tree
- Navigation map to detailed documentation
- No detailed implementation (that goes in references/)

**References (Level 3):**
| File | Content | Lines |
|------|---------|-------|
| `tool-categories.md` | Category definitions, keywords, tool lists | 200-300 |
| `tool-execution.md` | How to call tools, parameter handling | 200-300 |
| `result-handling.md` | Summarization rules, filtering patterns | 200-300 |
| `error-handling.md` | Error recovery, fallback procedures | 200-300 |

### Decision 6: /mcp-refresh Command Implementation

**Decision:** Slash command that instructs the agent to introspect and semantically categorize its available tools.

**Implementation:**
```markdown
# .opencode/command/mcp-refresh.md
---
description: Index and semantically categorize all available MCP tools
---
```

**Workflow:**
```
Step 1: Tool Enumeration (Agent Introspection)
├─ Agent lists ALL tools it has access to from its function definitions
├─ No special API needed - agent already knows its tools
└─ Extract: tool_id, description for each tool

Step 2: Semantic Categorization (AI Analysis)
├─ Send all tools (id + description) to AI in single prompt
├─ AI groups tools by semantic similarity (what they DO)
├─ AI generates for each category:
│   ├─ name: Short identifier (e.g., "browser-automation")
│   ├─ description: What this category does
│   └─ keywords: 5-10 routing keywords
└─ Cost: ~$0.01 for 50-100 tools

Step 3: Generate Cache File
├─ Write structured JSON to .opencode/mcp-tools.json
├─ Include both category index and tool lookup
└─ Optimized for O(1) routing lookups

Step 4: Report Summary
└─ "Indexed X tools into Y categories: browser-automation (15), communication (8), ..."
```

**AI Categorization Prompt Template:**
```
You have access to the following tools. Analyze each tool's name and description,
then group them into semantic categories based on what they DO (not where they come from).

Tools:
- tool_id_1: "description 1"
- tool_id_2: "description 2"
...

For each category, provide:
1. name: Short identifier (lowercase, hyphenated)
2. description: One sentence describing the category's purpose
3. keywords: 5-10 words for routing user requests to this category
4. tools: List of tool IDs belonging to this category

Output as JSON.
```

**When to run:**
- First time setup (cache doesn't exist)
- After adding/removing MCP servers
- After installing new MCP tools
- When routing seems incorrect

### Decision 7: Result Handling

**Decision:** MCP Manager filters and summarizes results before returning.

**Approach:**
- For large results (>1000 chars): Summarize key information
- For file operations: Return path/status, not full content
- For data queries: Return relevant subset, not full dataset
- Always include: Success/failure status, key identifiers, actionable next steps

### Decision 8: Error Handling

**Decision:** Fail gracefully with actionable error messages.

**Approach:**
- Tool not found: Suggest similar tools or ask for clarification
- Tool execution failed: Return error details and potential fixes
- Timeout: Return partial results if available
- Cache missing: Auto-run refresh or prompt user
- Never silently fail

## Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                     /mcp-refresh Command                         │
│                                                                  │
│  1. Mcp.status() → Get connected servers                        │
│  2. Tool.list(provider, model) → Get all tools                  │
│  3. Categorize by prefix + keywords                              │
│  4. Write .opencode/mcp-tools.json                              │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│              .opencode/mcp-tools.json (Cache)                    │
│                                                                  │
│  {                                                               │
│    "categories": {                                               │
│      "browser": { tools: [...], keywords: [...] },              │
│      "github": { tools: [...], keywords: [...] },               │
│      ...                                                         │
│    }                                                             │
│  }                                                               │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Main Agent (Sisyphus)                         │
│                                                                  │
│  Context: Task description, code, conversation history           │
│  NO MCP tool definitions loaded                                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ delegate_task(
                              │   subagent_type="mcp-manager",
                              │   load_skills=["mcp-management"],
                              │   prompt="Take screenshot of current page"
                              │ )
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                   MCP Manager Subagent                           │
│                                                                  │
│  Model: gitlab/duo-chat-haiku-4-5 (fast)                        │
│  Skills: mcp-management                                          │
│                                                                  │
│  1. Read .opencode/mcp-tools.json                               │
│  2. Parse task: "screenshot" → browser category                  │
│  3. Find tool: chrome-devtools__take_screenshot                  │
│  4. Load full schema (on-demand)                                 │
│  5. Execute: MetaMCP_chrome-devtools__take_screenshot()          │
│  6. Process result: Extract file path                            │
│  7. Return: "Screenshot saved to /path/screenshot.png"           │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Returns concise result
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Main Agent (Sisyphus)                         │
│                                                                  │
│  Receives: "Screenshot saved to /path/screenshot.png"            │
│  Context remains clean, continues with task                      │
└─────────────────────────────────────────────────────────────────┘
```

## Tool Cache Schema

```typescript
interface McpToolCache {
  version: string;                    // Schema version (2.0.0 for semantic)
  generated_at: string;               // ISO timestamp
  tool_count: number;                 // Total tools indexed
  
  // Category index - for discovering categories and their keywords
  categories: {
    [categoryId: string]: {
      name: string;                   // Human-readable name
      description: string;            // What this category does
      keywords: string[];             // Routing keywords (5-10)
      tools: string[];                // Tool IDs in this category
    }
  };
  
  // Tool lookup - for O(1) access by tool ID
  tools: {
    [toolId: string]: {
      category: string;               // Category this tool belongs to
      description: string;            // Tool description
    }
  };
}
```

**Example Cache:**
```json
{
  "version": "2.0.0",
  "generated_at": "2026-01-27T03:00:00Z",
  "tool_count": 75,
  "categories": {
    "browser-automation": {
      "name": "Browser Automation",
      "description": "Web page interaction, screenshots, DOM manipulation",
      "keywords": ["screenshot", "click", "navigate", "page", "browser", "element"],
      "tools": ["MetaMCP_chrome-devtools__take_screenshot", "MetaMCP_chrome-devtools__click"]
    },
    "communication": {
      "name": "Communication",
      "description": "Messaging and notifications across platforms",
      "keywords": ["message", "send", "post", "channel", "notify", "chat"],
      "tools": ["slack_post_message", "slack_list_channels", "discord_send"]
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

**Why this schema:**
- `categories` → O(1) lookup by category, keyword matching for routing
- `tools` → O(1) lookup by tool ID
- No `uncategorized` bucket - AI categorizes everything
- No `mcp_servers` - irrelevant for semantic categorization

## Risks / Trade-offs

### Risk 1: Latency Overhead
- **Risk:** Adding a subagent hop increases response time
- **Mitigation:** Use fastest model (Haiku), optimize prompt for quick routing, use cached metadata
- **Acceptable because:** Overall context reduction speeds up main agent responses

### Risk 2: Tool Selection Errors
- **Risk:** MCP Manager might select wrong tool
- **Mitigation:** Include tool descriptions in cache, allow main agent to specify tool hints
- **Acceptable because:** Can always fall back to direct MCP access for critical operations

### Risk 3: Stale Cache
- **Risk:** Tool cache becomes outdated when MCP servers change
- **Mitigation:** 
  - Auto-detect cache staleness via `mcp.tools.changed` event
  - Prompt user to run `/mcp-refresh` when tools not found
  - Include `refreshed_at` timestamp for visibility
- **Acceptable because:** MCP servers rarely change mid-session

### Risk 4: Result Loss
- **Risk:** Summarization might lose important details
- **Mitigation:** Include "full_result" option for when complete data is needed
- **Acceptable because:** Most MCP operations don't need full result in main context

### Risk 5: Skill Maintenance
- **Risk:** Tool categories become outdated as MCP servers change
- **Mitigation:** Use dynamic tool discovery, categories are hints not hard rules
- **Acceptable because:** MetaMCP provides tool listing, categories just optimize routing

## Distribution Strategy

### Decision 9: Setup Script vs Plugin

**Decision:** Use a setup script (`npx opencode-mcp-manager`) instead of a plugin.

**Why not a plugin?**
OpenCode plugins **cannot register agents**. The plugin API supports:
- ✅ Custom tools (`tool` hook)
- ✅ Chat hooks (`chat.message`, `chat.params`)
- ✅ Tool execution hooks (`tool.execute.before/after`)
- ✅ Authentication (`auth` hook)
- ❌ **Agent registration** (not supported)

The core value of MCP Manager is the **subagent pattern** — isolating MCP tools in a separate context window. This requires agent registration, which is only possible via configuration (`oh-my-opencode.json`).

**Setup Script Approach:**
```bash
# Install
npx opencode-mcp-manager

# Update
npx opencode-mcp-manager --update

# Remove
npx opencode-mcp-manager --remove
```

**What the setup script does:**
1. Copies `skills/mcp-management/` directory (SKILL.md + references/) to correct location
2. Copies `.opencode/command/mcp-refresh.md` to correct location
3. Merges `mcp-manager` agent into `oh-my-opencode.json`
4. Tracks version for future updates
5. Supports update and remove commands

**Comparison:**
| Aspect | Plugin | Setup Script |
|--------|--------|--------------|
| Agent Registration | ❌ Not supported | ✅ Via config merge |
| npm Distribution | ✅ Yes | ✅ Yes (npx) |
| Easy Install | ✅ One line | ✅ One line |
| Updates | ✅ npm update | ✅ --update flag |
| Customization | ⚠️ Limited | ✅ Edit config files |
| Transparency | ⚠️ Packaged code | ✅ Visible files |

**Future Migration Path:**
If OpenCode adds agent registration to the plugin API, we can migrate to a full plugin approach while maintaining backward compatibility.

## Migration Plan

### Phase 1: Add Infrastructure (This Change)
1. Create configuration files (skill, command, agent config)
2. Create setup script npm package (`opencode-mcp-manager`)
3. Publish to npm
4. Document usage patterns

### Phase 2: Gradual Adoption
1. Update Sisyphus prompt to prefer mcp-manager for MCP operations
2. Monitor token usage and latency
3. Gather feedback on tool selection accuracy

### Phase 3: Optimization (Future)
1. Add tool result caching if beneficial
2. Implement parallel tool execution
3. Add tool usage analytics
4. Auto-refresh on `mcp.tools.changed` event
5. Migrate to plugin if agent registration becomes available

## Open Questions

1. **Should mcp-manager support batch tool operations?**
   - Initial: No, keep it simple
   - Future: Consider if common patterns emerge

2. **Should we disable direct MCP access for main agent?**
   - Initial: No, keep as fallback
   - Future: Evaluate based on adoption

3. **How to handle tools that require multi-step interaction (e.g., browser navigation)?**
   - Initial: MCP Manager handles full interaction sequence
   - Return final state to main agent

4. **Should cache be auto-refreshed on startup?**
   - Initial: No, manual refresh via command
   - Future: Consider auto-refresh if cache is >24h old
