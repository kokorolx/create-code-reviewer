Issues / Blockers:

- LSP diagnostics tool reported missing 'biome' server; cannot run JSON linter via lsp_diagnostics (server missing). This is an environment issue, not a config syntax error.

- OpenCode lacks automatic model fallback arrays; fallbacks must be implemented by preserving providers and manual switching.

Workarounds:

- Added explicit _fallback_notes to both config files explaining manual switching on 429/5xx.
