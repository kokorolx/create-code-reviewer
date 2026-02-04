Added opencode-antigravity-auth plugin and Google (Antigravity) provider
- Pattern: Keep existing provider block and add a new provider entry joined with a comma
- Plugin array: append the plugin string without removing existing entries
- Models: copied Antigravity model names from README into provider.models with minimal metadata
- Preserved all original configuration

Verification steps performed:
- Read original opencode.json
- Inserted google provider with models
- Appended plugin entry
- Ran lsp_diagnostics (returned an LSP server installation error; see issues.md)
-
Post-change notes:
- Replaced the simplified 'google' provider.models block in opencode.json with full Antigravity model definitions for:
  antigravity-gemini-3-pro, antigravity-gemini-3-flash, antigravity-claude-sonnet-4-5,
  antigravity-claude-sonnet-4-5-thinking, antigravity-claude-opus-4-5-thinking,
  gemini-2.5-flash, gemini-2.5-pro, gemini-3-flash-preview, gemini-3-pro-preview.
- Each model includes context limits, modalities, and variants where applicable and preserves other unrelated configuration.

Next steps:
- Verify model definitions against the official README/provided spec and adjust any property names if the upstream README differs.

Conventions followed:
- Did not remove or change any existing keys/values
- Kept credentials blank for apiKey/clientId – left for user to populate
