## ADDED Requirements

### Requirement: MCP Manager Subagent

The system SHALL provide an `mcp-manager` subagent that manages MCP tool discovery, selection, and execution on behalf of other agents, keeping MCP tool definitions out of the main agent's context window.

#### Scenario: Tool Discovery and Selection
- **WHEN** the main agent delegates an MCP-related task to mcp-manager with a task description
- **THEN** mcp-manager SHALL read the cached tool metadata from `.opencode/mcp-tools.json` if available
- **AND** mcp-manager SHALL analyze the task to identify required tool categories
- **AND** mcp-manager SHALL search available MCP tools matching the task requirements
- **AND** mcp-manager SHALL load only the relevant tool definitions into its context
- **AND** mcp-manager SHALL select the most appropriate tool(s) for the task

#### Scenario: Tool Execution
- **WHEN** mcp-manager has selected appropriate tool(s)
- **THEN** mcp-manager SHALL execute the tool(s) with correct parameters
- **AND** mcp-manager SHALL handle tool execution errors gracefully
- **AND** mcp-manager SHALL return a concise summary of results to the calling agent

#### Scenario: Result Filtering
- **WHEN** a tool returns a large result (>1000 characters)
- **THEN** mcp-manager SHALL summarize the key information
- **AND** mcp-manager SHALL preserve essential identifiers and actionable data
- **AND** mcp-manager SHALL indicate that the result was summarized

#### Scenario: Tool Not Found
- **WHEN** no matching tool is found for the requested task
- **THEN** mcp-manager SHALL return an error message explaining the limitation
- **AND** mcp-manager SHALL suggest alternative approaches if available
- **AND** mcp-manager SHALL suggest running `/mcp-refresh` if cache may be stale
- **AND** mcp-manager SHALL NOT fail silently

### Requirement: MCP Refresh Command

The system SHALL provide a `/mcp-refresh` slash command that fetches, categorizes, and caches MCP tool definitions locally.

#### Scenario: Initial Cache Creation
- **WHEN** a user runs `/mcp-refresh` and no cache exists
- **THEN** the system SHALL call the OpenCode SDK to list all available MCP tools
- **AND** the system SHALL categorize tools by server prefix and keywords
- **AND** the system SHALL write the cache to `.opencode/mcp-tools.json`
- **AND** the system SHALL report the number of tools cached and categories created

#### Scenario: Cache Refresh
- **WHEN** a user runs `/mcp-refresh` and a cache already exists
- **THEN** the system SHALL fetch fresh tool definitions from MCP servers
- **AND** the system SHALL update the cache file with new data
- **AND** the system SHALL preserve the `refreshed_at` timestamp
- **AND** the system SHALL report any new or removed tools

#### Scenario: MCP Server Unavailable
- **WHEN** `/mcp-refresh` is run but MCP servers are not connected
- **THEN** the system SHALL report which servers are unavailable
- **AND** the system SHALL suggest checking MCP configuration
- **AND** the system SHALL NOT overwrite existing cache with empty data

### Requirement: Tool Cache File

The system SHALL maintain a tool cache file at `.opencode/mcp-tools.json` with categorized tool metadata.

#### Scenario: Cache File Format
- **WHEN** the cache file is created or updated
- **THEN** the file SHALL contain a `version` field for schema versioning
- **AND** the file SHALL contain a `refreshed_at` ISO timestamp
- **AND** the file SHALL contain a `categories` object with tool groupings
- **AND** each category SHALL have `description`, `keywords`, and `tools` arrays
- **AND** the file SHALL contain an `uncategorized` array for unmatched tools
- **AND** the file SHALL contain a `tool_count` for quick reference

#### Scenario: Tool Metadata
- **WHEN** a tool is added to the cache
- **THEN** the tool entry SHALL include `id` (full tool identifier)
- **AND** the tool entry SHALL include `description` (tool description)
- **AND** the tool entry SHALL include `category` (assigned category name)
- **AND** the tool entry SHALL include `server` (MCP server name)
- **AND** the tool entry SHALL NOT include full parameter schemas (loaded on-demand)

### Requirement: MCP Management Skill

The system SHALL provide an `mcp-management` skill that equips agents with knowledge of MCP tool categories, discovery patterns, and execution best practices.

#### Scenario: Skill Loading
- **WHEN** an agent loads the mcp-management skill
- **THEN** the agent SHALL have access to tool category definitions
- **AND** the agent SHALL have access to tool routing logic
- **AND** the agent SHALL have access to result handling guidelines
- **AND** the agent SHALL know how to read the `.opencode/mcp-tools.json` cache

#### Scenario: Tool Category Routing
- **WHEN** the skill is loaded and a task is received
- **THEN** the agent SHALL match task keywords to tool categories
- **AND** the agent SHALL prioritize tools from the most relevant category
- **AND** the agent SHALL fall back to broader search if no category matches

#### Scenario: Cache Miss Handling
- **WHEN** the skill is loaded but `.opencode/mcp-tools.json` does not exist
- **THEN** the agent SHALL suggest running `/mcp-refresh` to create the cache
- **AND** the agent MAY proceed with dynamic tool discovery as fallback

### Requirement: Context Efficiency

The mcp-manager subagent SHALL minimize context usage in the main agent by handling all MCP tool definitions and intermediate results in its own context window.

#### Scenario: Main Agent Context Preservation
- **WHEN** the main agent delegates MCP work to mcp-manager
- **THEN** the main agent's context SHALL NOT contain MCP tool definitions
- **AND** the main agent's context SHALL only contain the delegation request and final result
- **AND** intermediate tool results SHALL remain in mcp-manager's context

#### Scenario: Token Efficiency
- **WHEN** mcp-manager processes a tool request
- **THEN** mcp-manager SHALL load only tools relevant to the current task
- **AND** mcp-manager SHALL NOT load the full tool catalog
- **AND** the total tokens used SHALL be less than loading all tools upfront

### Requirement: Error Handling

The mcp-manager subagent SHALL handle errors gracefully and provide actionable feedback.

#### Scenario: Tool Execution Failure
- **WHEN** a tool execution fails
- **THEN** mcp-manager SHALL capture the error details
- **AND** mcp-manager SHALL return a clear error message to the calling agent
- **AND** mcp-manager SHALL suggest potential fixes or alternatives

#### Scenario: Timeout Handling
- **WHEN** a tool execution times out
- **THEN** mcp-manager SHALL return partial results if available
- **AND** mcp-manager SHALL indicate that the operation timed out
- **AND** mcp-manager SHALL suggest retry or alternative approaches

### Requirement: Delegation Integration

The main orchestrator (Sisyphus) SHALL be configured to delegate MCP operations to mcp-manager when appropriate.

#### Scenario: Automatic MCP Delegation
- **WHEN** Sisyphus needs to use MCP tools for a task
- **THEN** Sisyphus SHOULD delegate to mcp-manager using delegate_task
- **AND** Sisyphus SHALL provide a clear task description
- **AND** Sisyphus SHALL specify the mcp-management skill in load_skills

#### Scenario: Direct MCP Access Fallback
- **WHEN** mcp-manager is unavailable or the task requires direct tool access
- **THEN** Sisyphus MAY use MCP tools directly
- **AND** this SHALL be considered a fallback behavior
