# Design: Code Reviewer Skill Architecture

## Context

AI coding assistants (OpenCode, Amp, Cursor, Claude) lack project-aware code review capabilities. Generic reviews miss framework-specific issues (e.g., Next.js Server/Client component boundaries, React hooks rules, Django N+1 queries) and don't enforce team conventions defined in ESLint configs or AI instruction files (AGENTS.md).

**Stakeholders:**
- Developers using AI coding assistants
- Teams with established coding conventions
- Projects using issue trackers (Linear, GitHub, Jira)

**Constraints:**
- Must work across multiple AI tools with different config formats
- Must be installable via `npx` without global dependencies
- Must detect project context automatically
- Must not require manual rule configuration for common frameworks

## Goals / Non-Goals

**Goals:**
- Provide framework-aware code review that understands Next.js, React, Vue, Django, etc.
- Auto-detect project language, framework, linting, and AI instructions
- Support multiple AI tools (OpenCode, Amp/Claude Desktop) with unified installer
- Enable requirement context fetching from Linear, GitHub, Jira
- Generate actionable review reports with severity levels

**Non-Goals:**
- Replace ESLint/Biome (we leverage them, not replace)
- Support every framework (start with top 10, extensible)
- Real-time linting (this is batch review, not IDE integration)
- Automated code fixes (suggestions only)

## Decisions

### Decision 1: NPX Interactive Installer
**What:** Create `npx create-code-reviewer` as the installation method
**Why:** 
- Zero global dependencies required
- Interactive prompts guide users through setup
- Can detect project context and suggest appropriate options
- Follows established patterns (create-next-app, create-vite)

**Alternatives considered:**
- Global npm package: Requires `npm install -g`, version conflicts
- Manual installation: Error-prone, poor DX
- VS Code extension: Limits to one editor

### Decision 2: Framework Detection via File Analysis
**What:** Detect framework by analyzing config files and package.json dependencies
**Why:**
- Config files (next.config.ts, nuxt.config.ts) are definitive indicators
- Package.json dependencies provide fallback detection
- No runtime analysis needed

**Detection priority:**
1. Config files (most specific): `next.config.ts` → Next.js
2. Package.json dependencies: `"next"` → Next.js
3. File patterns: `manage.py` + `settings.py` → Django

### Decision 3: Rule Hierarchy
**What:** Apply rules in priority order: AI Instructions > Custom > Linting > Framework > Built-in
**Why:**
- AI instructions (AGENTS.md) represent team's explicit coding standards
- Custom rules are project-specific overrides
- Linting rules are already configured by the team
- Framework rules catch common mistakes
- Built-in rules (security, performance) are universal

### Decision 4: Multi-Tool Config Generation
**What:** Generate tool-specific configs (opencode.json, claude_desktop_config.json)
**Why:**
- Each tool has different config format and location
- Unified installer abstracts these differences
- Users don't need to know tool-specific details

**Config locations:**
| Tool | Config Path |
|------|-------------|
| OpenCode | `.opencode/opencode.json` or `~/.config/opencode/opencode.json` |
| Amp/Claude | `~/Library/Application Support/Claude/claude_desktop_config.json` (macOS) |

### Decision 5: MCP for External Integrations
**What:** Use MCP servers for GitHub, GitLab, Linear, Jira integration
**Why:**
- MCP is the standard protocol for AI tool integrations
- Existing MCP servers available for major platforms
- Consistent interface across different services

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Framework detection false positives | Confirm detection with user, allow manual override |
| Token security (API keys) | Store in `.env` (gitignored), never in config files |
| Config file conflicts | Merge with existing config, don't overwrite |
| MCP server availability | Graceful degradation if MCP not configured |
| Framework rule maintenance | Version rules separately, allow community contributions |

## Migration Plan

**For new users:**
1. Run `npx create-code-reviewer`
2. Follow interactive prompts
3. Start using `/code-reviewer` command

**For existing OpenCode users:**
1. Run installer, select "project" scope
2. Installer detects existing config, merges new settings
3. Existing MCP servers preserved

**Rollback:**
- Delete `.opencode/code-reviewer.json`
- Remove skill from `skills/` directory
- Revert MCP config changes (backup created during install)

## Open Questions

1. **Should we support custom framework rule plugins?**
   - Defer to v2, start with built-in rules only

2. **How to handle monorepos with multiple frameworks?**
   - Detect at workspace root, allow per-package overrides

3. **Should review reports be stored or ephemeral?**
   - Default to stored in `./reviews/`, configurable
