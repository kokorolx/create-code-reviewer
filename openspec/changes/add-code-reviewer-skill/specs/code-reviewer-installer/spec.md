## ADDED Requirements

### Requirement: NPX Interactive Installer
The system SHALL provide an NPX package `create-code-reviewer` that interactively installs the code-reviewer skill and configures MCP integrations.

#### Scenario: Fresh installation on new project
- **WHEN** user runs `npx create-code-reviewer` in a project directory
- **THEN** the installer SHALL detect project characteristics (language, framework, linting)
- **AND** prompt for AI tool selection (OpenCode, Amp, Cursor, Claude)
- **AND** prompt for installation scope (project or global)
- **AND** prompt for MCP server selection (GitHub, GitLab, Linear, Jira)
- **AND** securely collect API tokens using masked input
- **AND** generate appropriate configuration files
- **AND** install the code-reviewer skill files

#### Scenario: Installation with existing config
- **WHEN** user runs installer in a project with existing OpenCode/Amp config
- **THEN** the installer SHALL merge new settings with existing config
- **AND** preserve existing MCP server configurations
- **AND** create backup of original config before modification

### Requirement: Project Detection
The system SHALL automatically detect project characteristics from file system analysis.

#### Scenario: Detect package manager
- **WHEN** analyzing a project directory
- **THEN** the system SHALL detect package manager from lock files:
  - `pnpm-lock.yaml` → pnpm
  - `yarn.lock` → yarn
  - `package-lock.json` → npm
  - `bun.lockb` → bun

#### Scenario: Detect framework from config files
- **WHEN** analyzing a project directory
- **THEN** the system SHALL detect framework from config files:
  - `next.config.{js,ts,mjs}` → Next.js
  - `nuxt.config.{js,ts}` → Nuxt
  - `svelte.config.js` → SvelteKit
  - `angular.json` → Angular
  - `astro.config.mjs` → Astro
  - `manage.py` → Django

#### Scenario: Detect framework from dependencies
- **WHEN** config files are not present
- **THEN** the system SHALL detect framework from package.json dependencies:
  - `next` → Next.js
  - `vue` → Vue
  - `react` → React
  - `@angular/core` → Angular
  - `express` → Express
  - `fastify` → Fastify

#### Scenario: Detect AI instructions
- **WHEN** analyzing a project directory
- **THEN** the system SHALL detect AI instruction files:
  - `AGENTS.md`
  - `CLAUDE.md`
  - `.cursorrules`
  - `.windsurfrules`
  - `CONVENTIONS.md`

### Requirement: Multi-Tool Config Generation
The system SHALL generate configuration files appropriate for the selected AI tool.

#### Scenario: Generate OpenCode config
- **WHEN** user selects OpenCode as the AI tool
- **THEN** the system SHALL generate/update `.opencode/opencode.json` or `~/.config/opencode/opencode.json`
- **AND** add MCP server configurations to the `mcp` section
- **AND** add skill permissions to the `permission.skill` section

#### Scenario: Generate Amp/Claude Desktop config
- **WHEN** user selects Amp or Claude Desktop as the AI tool
- **THEN** the system SHALL generate/update the platform-specific config:
  - macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`
  - Windows: `%APPDATA%\Claude\claude_desktop_config.json`
  - Linux: `~/.config/Claude/claude_desktop_config.json`
- **AND** add MCP server configurations to the `mcpServers` section

### Requirement: Secure Token Management
The system SHALL handle API tokens securely without exposing them in config files.

#### Scenario: Collect tokens with masked input
- **WHEN** prompting for API tokens (GitHub, Linear, etc.)
- **THEN** the system SHALL use password-masked input
- **AND** validate token format before accepting

#### Scenario: Store tokens in environment file
- **WHEN** tokens are collected
- **THEN** the system SHALL store them in `.env` file
- **AND** add `.env` to `.gitignore` if not already present
- **AND** create `.env.example` template without actual values
- **AND** reference tokens in config files using `${env.TOKEN_NAME}` syntax

### Requirement: MCP Server Configuration
The system SHALL configure MCP servers for selected integrations.

#### Scenario: Configure GitHub MCP
- **WHEN** user selects GitHub integration
- **THEN** the system SHALL add GitHub MCP server config:
  - Command: `npx @anthropic/mcp-server-github@latest`
  - Environment: `GITHUB_TOKEN` from `.env`

#### Scenario: Configure Linear MCP
- **WHEN** user selects Linear integration
- **THEN** the system SHALL add Linear MCP server config:
  - URL: `https://mcp.linear.app/mcp`
  - Authorization: `LINEAR_API_KEY` from `.env`

#### Scenario: Configure GitLab MCP
- **WHEN** user selects GitLab integration
- **THEN** the system SHALL add GitLab MCP server config:
  - Command: `npx @anthropic/mcp-server-gitlab@latest`
  - Environment: `GITLAB_TOKEN` from `.env`

#### Scenario: Configure Jira MCP
- **WHEN** user selects Jira integration
- **THEN** the system SHALL add Jira MCP server config:
  - Command: `npx @anthropic/mcp-server-jira@latest`
  - Environment: `JIRA_TOKEN`, `JIRA_EMAIL`, `JIRA_URL` from `.env`
