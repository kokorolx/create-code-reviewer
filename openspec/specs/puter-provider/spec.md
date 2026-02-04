# puter-provider Specification

## Purpose
TBD - created by archiving change add-puter-provider. Update Purpose after archive.
## Requirements
### Requirement: Puter Provider Implementation

The system SHALL provide a custom AI provider that wraps the Puter.js SDK to expose Puter's models as standard OpenCode models.

#### Scenario: Provider implements LanguageModelV3

- **WHEN** the Puter provider is loaded
- **THEN** it MUST implement the Vercel AI SDK `LanguageModelV3` interface
- **AND** it MUST wrap `puter.ai.chat()` for completions

#### Scenario: Chat completion works

- **WHEN** an agent calls a Puter model (e.g., `puter/gpt-5-nano`)
- **THEN** the provider MUST convert the request to Puter.js format
- **AND** return the response in AI SDK format

#### Scenario: Streaming works

- **WHEN** an agent requests streaming from a Puter model
- **THEN** the provider MUST use `puter.ai.chat({ stream: true })`
- **AND** transform the async iterable to AI SDK stream format

### Requirement: Puter Models Configuration

The provider SHALL expose popular Puter models with the `puter/` prefix.

#### Scenario: Models are available

- **WHEN** the provider is configured in `opencode.json`
- **THEN** these models MUST be available:
  - `puter/gpt-5-nano`
  - `puter/gpt-5.2-chat`
  - `puter/claude-sonnet-4`
  - `puter/claude-opus-4-5`
  - `puter/gemini-2.5-flash`
  - `puter/gemini-2.5-flash-lite`

### Requirement: Authentication Support

The provider SHALL support Puter's User-Pays authentication model.

#### Scenario: Auth token is configured

- **WHEN** a Puter auth token is provided via config or environment
- **THEN** the provider MUST use it for API calls
- **AND** users can access Puter's free models

