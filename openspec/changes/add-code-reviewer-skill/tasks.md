# Tasks: Add Code Reviewer Skill

## 1. NPX Package Setup
- [x] 1.1 Create `packages/create-code-reviewer/` directory structure
- [x] 1.2 Configure `package.json` with bin entry, dependencies (@clack/prompts, picocolors, conf)
- [x] 1.3 Configure `tsconfig.json` and `tsup.config.ts` for ESM build
- [x] 1.4 Create entry point `src/index.ts` with shebang

## 2. CLI Interactive Flow
- [x] 2.1 Implement AI tool selection prompt (OpenCode, Amp, Cursor, Claude)
- [x] 2.2 Implement scope selection prompt (project vs global)
- [x] 2.3 Implement project detection display with confirmation
- [x] 2.4 Implement MCP server selection (GitHub, GitLab, Linear, Jira)
- [x] 2.5 Implement secure token input with password masking
- [ ] 2.6 Implement custom rules input (optional) - SKIPPED: Can be added via config file

## 3. Project Detection
- [x] 3.1 Implement package manager detection (npm, yarn, pnpm, bun)
- [x] 3.2 Implement language detection (TypeScript, JavaScript, Python, Go, Rust)
- [x] 3.3 Implement framework detection (Next.js, React, Vue, Angular, Django, etc.)
- [x] 3.4 Implement styling detection (Tailwind, CSS Modules, styled-components)
- [x] 3.5 Implement testing detection (Vitest, Jest, Playwright, pytest)
- [x] 3.6 Implement linting detection (ESLint, Biome, Prettier, Ruff)
- [x] 3.7 Implement AI instructions detection (AGENTS.md, CLAUDE.md, .cursorrules)

## 4. Config Generators
- [x] 4.1 Implement OpenCode config generator (opencode.json)
- [x] 4.2 Implement Amp/Claude Desktop config generator (claude_desktop_config.json)
- [x] 4.3 Implement `.env` file generator with token storage
- [x] 4.4 Implement `.gitignore` updater (add .env if not present)
- [x] 4.5 Implement config merge logic (preserve existing settings)

## 5. MCP Server Configuration
- [x] 5.1 Define GitHub MCP server config template
- [x] 5.2 Define GitLab MCP server config template
- [x] 5.3 Define Linear MCP server config template
- [x] 5.4 Define Jira MCP server config template
- [x] 5.5 Implement MCP config injection into tool configs

## 6. Code Reviewer Skill
- [x] 6.1 Create `skills/code-reviewer/SKILL.md` with review workflow
- [x] 6.2 Create `references/security-patterns.md` (OWASP patterns)
- [x] 6.3 Create `references/performance-patterns.md` (N+1, memory leaks)
- [x] 6.4 Create `references/quality-patterns.md` (type safety, error handling)
- [x] 6.5 Create `references/framework-rules/` directory with per-framework rules

## 7. Framework-Specific Rules
- [x] 7.1 Create Next.js rules (Server/Client boundaries, data fetching, image optimization)
- [x] 7.2 Create React rules (hooks rules, performance, key props)
- [x] 7.3 Create Vue 3 rules (Composition API, reactivity)
- [x] 7.4 Create TypeScript rules (strict mode, no-any, null checks)
- [x] 7.5 Create Django rules (N+1 queries, security, migrations)
- [x] 7.6 Create Express/Node.js rules (async errors, security middleware)

## 8. Review Config Schema
- [x] 8.1 Define `.opencode/code-reviewer.json` schema
- [x] 8.2 Implement config file generator
- [x] 8.3 Implement rule priority system (AI > Custom > Lint > Framework > Built-in)

## 9. Skill Installation
- [x] 9.1 Implement skill file copying to target directory
- [x] 9.2 Implement skills-index.json updater
- [x] 9.3 Implement permission updater in opencode.json

## 10. Testing & Documentation
- [ ] 10.1 Test installation flow on fresh project - REQUIRES INTERACTIVE TERMINAL
- [ ] 10.2 Test with existing OpenCode config (merge behavior) - REQUIRES INTERACTIVE TERMINAL
- [ ] 10.3 Test framework detection accuracy - REQUIRES INTERACTIVE TERMINAL
- [ ] 10.4 Test MCP server configuration - REQUIRES INTERACTIVE TERMINAL
- [x] 10.5 Create README.md with usage examples

## 11. PR Code Reviewer Agent (v2.0.0) - NEW
- [x] 11.1 Enhance SKILL.md with smart tracing (LOGIC=deep, STYLE=shallow, REFACTOR=medium)
- [x] 11.2 Add 4 parallel subagent workflow (explore, oracle, librarian, general)
- [x] 11.3 Add iterative refinement (first pass → gap analysis → second pass → final)
- [x] 11.4 Add full context gathering (PR + files + callers/callees + tests + types)
- [x] 11.5 Add configurable output (local default, GitHub comment optional)
- [x] 11.6 Create `/review` slash command in `.opencode/command/review.md`
- [x] 11.7 Update skills-index.json with v2.0.0 metadata
- [x] 11.8 Test skill with simulated PR review (4 subagents, report generation)

## Dependencies
- Task 2 depends on Task 1 (CLI needs package setup)
- Task 4 depends on Task 3 (config generation needs detection)
- Task 5 depends on Task 4 (MCP config injected into tool configs)
- Task 9 depends on Task 6 (installation needs skill files)
- Task 10 depends on all above (testing needs complete implementation)
- Task 11 depends on Task 6 (enhances the base skill)

## Parallelizable Work
- Tasks 3.1-3.7 can run in parallel (independent detection modules)
- Tasks 6.1-6.5 can run in parallel (independent skill files)
- Tasks 7.1-7.6 can run in parallel (independent framework rules)
- Tasks 11.1-11.5 can run in parallel (independent skill enhancements)

## Summary
- **Completed**: 51/55 tasks
- **Skipped**: 1 task (custom rules input - can be done via config file)
- **Pending**: 4 tasks (interactive testing - requires terminal)

## Deliverables

### NPX Package
- `packages/create-code-reviewer/` - Interactive CLI installer
- Build: `npm run build` → `dist/index.js` (35KB)
- Usage: `npx create-code-reviewer`

### Skills
- `~/.config/opencode/skills/pr-code-reviewer/SKILL.md` - v2.0.0 with smart tracing
- Framework rules embedded in NPX package installer

### Slash Command
- `~/.config/opencode/.opencode/command/review.md` - `/review PR#123`

### Test Report
- `~/pr-reviews/test-pr-review_feature-fix-admin-bypass_2026-02-04.md` - Sample review output
