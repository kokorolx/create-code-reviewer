# Project Context

## Purpose
This repository is an OpenCode configuration and specification set for Sisyphus — an AI agent orchestration system that coordinates multiple specialized agents to perform software development tasks. The core goal is to provide a robust orchestration layer and conventions so human operators and higher-level orchestrators can safely delegate coding, research, and verification work to autonomous sub-agents (for example: sisyphus-junior, explore, oracle, librarian). 

Primary objectives:
- Define and enforce delegation rules and agent roles so work is split clearly between orchestration, exploration/research, and implementation.
- Provide OpenSpec-driven change management (proposals, deltas, validation) so specs remain the source of truth.
- Provide developer-facing conventions (code style, testing gates, git workflow) to make agent-produced changes auditable and low-risk.

## Tech Stack
- OpenCode / OpenSpec — project and specification tooling and conventions (openspec validate, changes/specs layout).
- TypeScript — primary implementation language for agent adapters, utilities and CI tooling.
- Node.js — runtime for TypeScript-built tooling and local agent harnesses.
- AI models & backends — multi-model orchestration is supported and commonly used models in this project include Claude Sonnet 4.5, GPT-5 family models, and DeepSeek R1 (these are orchestration targets; actual availability depends on credentials and endpoints configured in the environment).
- OpenCode skills and MCP integrations — Playwright (for browser automation in verification tasks), git/gh CLI integrations for PR workflows, and other skill modules referenced by the agents.
- LSP tooling — language-server diagnostics (lsp_diagnostics) are used as part of verification before commits.

## Project Conventions

### Code Style
- Language: TypeScript is the canonical language for code in this repository. When adding new code, follow existing TypeScript idioms and patterns used elsewhere in the project.
- Formatting: Use a single opinionated formatter (pre-existing projects typically use Prettier). Keep line lengths and indentation consistent with the repository defaults.
- Types: Prefer explicit, well-named types and interfaces. Avoid unsafe constructs; the repository policy forbids patterns like `as any` and `@ts-ignore` in committed code.
- Naming: Use descriptive, kebab-case for file and directory names where appropriate; use camelCase for local variables and PascalCase for exported types/classes.
- Comments: Prefer self-documenting code. When documenting behavior required by specs, reference the exact spec path (e.g. `openspec/specs/<capability>/spec.md`).

### Architecture Patterns
- Multi-agent orchestration: The repo implements the Sisyphus pattern — a single orchestration agent (Sisyphus) coordinates specialized agents.
  - Roles: 
    - orchestator (sisyphus): plans, sequences work, enforces delegation rules and policies.
    - implementer (sisyphus-junior): executes code-level changes, runs tests, and implements tasks under orchestration constraints.
    - explorer / librarian / oracle: specialized agents for research, documentation lookup, and reasoning tasks.
- Delegation rules: Orchestration code should assign research/exploration tasks to dedicated explorer agents and reserve implementation/commits to junior implementation agents. The orchestrator must not delegate implementation to external agents that bypass the project's verification rules.
- Spec-driven development: Requirements live in openspec/specs and changes are proposed under openspec/changes. Use `openspec validate` to ensure deltas comply with spec formatting and scenarios.

### Testing Strategy
- Specification validation: The first-line tests are spec validations (openspec validate --strict) — every change proposal must include correctly formatted deltas and scenarios.
- LSP diagnostics: Run lsp_diagnostics on changed files to catch type errors and editor-level issues before creating commits or PRs.
- Automated verification: Where applicable, use Playwright-based integration tests (via the Playwright skill) for browser automation, and CI jobs must run unit/integration test suits for any runtime code introduced.
- CI gates: Continuous integration should run the following checks on PRs: openspec validate, lsp_diagnostics/typecheck, test suite, and any linters/formatters configured in repo.
- Human review: Because agents can generate code, every non-trivial change must be reviewed by a human and accompanied by an openspec change that documents the intent and scenarios.

### Git Workflow
- Branching: Use short-lived branches named after the change-id (kebab-case, verb-led) or the task/issue (e.g., `add-feature-x`, `fix-typo-in-specs`). For openspec-driven work prefer `changes/<change-id>` branch names.
- Changes and PRs: Proposals live under `openspec/changes/<change-id>/` and the implementation branch/PR should reference the same change-id. Include the change-id in the PR title and description.
- Commit messages: Keep commits focused and small. Use imperative, present-tense messages (e.g., "add openspec delta for X"). When applicable, reference the change-id and spec file paths.
- Review & merge: Create a Pull Request for human review. CI must pass (spec validation, lsp diagnostics, tests) before merging. Do not amend published commits unnecessarily; prefer new commits for fixes unless explicitly requested.

## Domain Context
This project operates in the domain of AI-assisted software development and agent orchestration. Important domain facts:
- Multi-agent orchestration: Tasks are decomposed into research, planning, and implementation. Each role is handled by specialized agent types to reduce risk.
- Safety and auditability: Because agents may author code, the system emphasizes auditable specs, human-in-the-loop review, and reproducible verification steps (spec validations, LSP checks, test runs).
- Delegation semantics: The orchestrator (Sisyphus) is responsible for planning and delegation decisions. Implementation agents (sisyphus-junior) perform code changes but must follow repository gates and cannot autonomously bypass human review or validation.
- OpenSpec as source-of-truth: Requirements and acceptance criteria are encoded in openspec/specs/*; every behavioral change must be accompanied by a spec delta under openspec/changes/*.

## Important Constraints
- Model & credential access: Access to Claude Sonnet, GPT-5, DeepSeek R1, or any hosted model depends on external credentials and quota — never embed secrets in the repo.
- Determinism & provenance: Agent outputs must be reproducible where possible; record prompts, model versions, and key parameters in change metadata when applicable.
- Non-delegation of certain actions: Orchestration policies in this project explicitly forbid automated agents from performing certain high-risk operations (for example, merging PRs to protected branches or pushing secrets). Implement safeguards in orchestration code.
- Spec format restrictions: openspec requires exact formatting for scenarios and requirement blocks. Validation will fail for malformed scenario headers or missing scenarios.

## External Dependencies
- AI model endpoints and providers (Claude, GPT family, DeepSeek R1) — required for agent reasoning and generation tasks; availability and cost depend on external providers.
- GitHub (or equivalent Git platform) and the gh CLI for PR creation and repository interactions.
- Playwright and browser runtimes for browser-based verification tasks invoked via the Playwright skill.
- Node.js/npm (or yarn) for installing and running TypeScript-based tooling.
- CI system (GitHub Actions, GitLab CI, or other) to run openspec validate, typechecks, tests, and linters on PRs.
