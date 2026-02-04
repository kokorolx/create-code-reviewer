## ADDED Requirements

### Requirement: Code Reviewer Skill
The system SHALL provide a `code-reviewer` skill that performs framework-aware, rule-based code review.

#### Scenario: Load skill via slash command
- **WHEN** user invokes `/code-reviewer` or `review` command
- **THEN** the system SHALL load the code-reviewer skill instructions
- **AND** apply the configured review rules

#### Scenario: Review single file
- **WHEN** user requests review of a specific file path
- **THEN** the system SHALL analyze the file against configured rules
- **AND** generate a review report with findings

#### Scenario: Review directory
- **WHEN** user requests review of a directory
- **THEN** the system SHALL recursively analyze all supported files
- **AND** exclude files matching ignore patterns (node_modules, dist, etc.)
- **AND** generate a consolidated review report

#### Scenario: Review staged changes
- **WHEN** user requests review with `--staged` flag
- **THEN** the system SHALL analyze only git staged files
- **AND** generate a review report for the staged changes

#### Scenario: Review git diff
- **WHEN** user requests review with a git range (e.g., `HEAD~3..HEAD`)
- **THEN** the system SHALL analyze files changed in that range
- **AND** generate a review report for the changed files

### Requirement: Framework-Specific Rules
The system SHALL apply framework-specific review rules based on detected project type.

#### Scenario: Apply Next.js rules
- **WHEN** project is detected as Next.js
- **THEN** the system SHALL check for:
  - Server/Client component boundary violations
  - Missing "use client" directive with React hooks
  - Improper data fetching patterns
  - Missing next/image optimization
  - Metadata API usage

#### Scenario: Apply React rules
- **WHEN** project uses React
- **THEN** the system SHALL check for:
  - Rules of Hooks violations (conditional/loop hooks)
  - Missing key props in lists
  - Inline functions causing re-renders
  - Missing useCallback/useMemo for expensive operations

#### Scenario: Apply Vue 3 rules
- **WHEN** project is detected as Vue 3
- **THEN** the system SHALL check for:
  - Reactivity loss (reassigning ref/reactive)
  - Options API usage (prefer Composition API)
  - Missing v-bind key in v-for

#### Scenario: Apply TypeScript rules
- **WHEN** project uses TypeScript
- **THEN** the system SHALL check for:
  - `any` type usage
  - Non-null assertions (!)
  - Type assertions bypassing checks (`as unknown as`)
  - Missing return types on exported functions

#### Scenario: Apply Django rules
- **WHEN** project is detected as Django
- **THEN** the system SHALL check for:
  - N+1 query patterns (missing select_related/prefetch_related)
  - Raw SQL without parameterization
  - Missing CSRF protection
  - Unsafe template filters (|safe)

### Requirement: Rule Priority System
The system SHALL apply rules in priority order with higher priority rules taking precedence.

#### Scenario: Rule priority hierarchy
- **WHEN** multiple rules apply to the same code
- **THEN** the system SHALL apply rules in this priority order:
  1. AI Instructions (AGENTS.md, CLAUDE.md) - highest
  2. Custom rules (user-defined)
  3. Linting rules (ESLint, Biome)
  4. Framework rules (Next.js, React, etc.)
  5. Built-in rules (security, performance) - lowest

#### Scenario: AI instruction enforcement
- **WHEN** AGENTS.md or similar file contains coding rules
- **THEN** the system SHALL parse and enforce those rules
- **AND** flag violations as highest severity

### Requirement: Severity Classification
The system SHALL classify findings by severity level.

#### Scenario: Critical severity
- **WHEN** a finding represents a security vulnerability or data breach risk
- **THEN** the system SHALL classify it as CRITICAL
- **AND** recommend blocking merge until fixed

#### Scenario: Warning severity
- **WHEN** a finding represents a performance issue or potential bug
- **THEN** the system SHALL classify it as WARNING
- **AND** recommend fixing before merge

#### Scenario: Suggestion severity
- **WHEN** a finding represents a code quality improvement
- **THEN** the system SHALL classify it as SUGGESTION
- **AND** recommend considering the change

#### Scenario: Praise classification
- **WHEN** code demonstrates excellent patterns or practices
- **THEN** the system SHALL classify it as PRAISE
- **AND** highlight the positive finding

### Requirement: Review Report Generation
The system SHALL generate structured review reports.

#### Scenario: Generate markdown report
- **WHEN** review is complete
- **THEN** the system SHALL generate a markdown report containing:
  - Summary (file count, issue counts by severity)
  - Critical issues with code snippets and fixes
  - Warnings with explanations
  - Suggestions for improvement
  - Praise for good patterns
  - List of files reviewed

#### Scenario: Save report to file
- **WHEN** review is complete
- **THEN** the system SHALL save the report to `./reviews/` directory
- **AND** use filename pattern `{scope}_{timestamp}_review.md`

### Requirement: Requirement Context Fetching
The system SHALL fetch requirement context from external sources when provided.

#### Scenario: Fetch Linear issue context
- **WHEN** user provides a Linear issue link or ID (e.g., `LIN-123`)
- **THEN** the system SHALL fetch issue details via Linear MCP
- **AND** include requirements in review context
- **AND** check if implementation matches acceptance criteria

#### Scenario: Fetch GitHub issue context
- **WHEN** user provides a GitHub issue link
- **THEN** the system SHALL fetch issue details via GitHub MCP
- **AND** include requirements in review context

#### Scenario: Fetch GitHub PR context
- **WHEN** user provides a GitHub PR link
- **THEN** the system SHALL fetch PR details and changed files via GitHub MCP
- **AND** review the changed files against PR description

### Requirement: Review Configuration
The system SHALL support configuration via `.opencode/code-reviewer.json`.

#### Scenario: Load review configuration
- **WHEN** starting a review
- **THEN** the system SHALL load configuration from `.opencode/code-reviewer.json`
- **AND** apply configured rule settings

#### Scenario: Configure rule enablement
- **WHEN** configuration specifies rule enablement
- **THEN** the system SHALL enable/disable rules accordingly
- **AND** respect severity overrides

#### Scenario: Configure custom rules
- **WHEN** configuration includes custom rules
- **THEN** the system SHALL apply custom pattern matching
- **AND** report violations with configured messages
