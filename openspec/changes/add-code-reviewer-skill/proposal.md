# Change: Add Code Reviewer Skill with NPX Installer

## Why

Current code review in AI assistants is generic and doesn't leverage project-specific rules (ESLint, TypeScript strict mode, AI instructions like AGENTS.md). Teams need a code reviewer that:
1. Understands their specific framework (Next.js, React, Vue, Django, etc.)
2. Enforces their linting rules and AI coding conventions
3. Integrates with their issue trackers (Linear, GitHub, Jira) for requirement context
4. Works across multiple AI tools (OpenCode, Amp/Claude Desktop, Cursor)

## What Changes

- **NEW**: `create-code-reviewer` NPX package for interactive installation
- **NEW**: `code-reviewer` skill with framework-aware review logic
- **NEW**: Project detection system (language, framework, styling, testing, linting)
- **NEW**: Framework-specific rule sets (Next.js, React, Vue, TypeScript, Django, etc.)
- **NEW**: MCP server configuration wizard (GitHub, GitLab, Linear, Jira)
- **NEW**: Rule-aware review that checks against ESLint, TypeScript, and AI instructions
- **NEW**: Requirement fetching from Linear/GitHub issues for context-aware reviews

## Impact

- Affected specs: NEW `code-reviewer-skill`, NEW `code-reviewer-installer`
- Affected code:
  - `packages/create-code-reviewer/` - NPX installer package
  - `skills/code-reviewer/` - Skill files (SKILL.md, references/)
- Dependencies:
  - `@clack/prompts` - Interactive CLI
  - `picocolors` - Terminal colors
  - `conf` - Config storage
