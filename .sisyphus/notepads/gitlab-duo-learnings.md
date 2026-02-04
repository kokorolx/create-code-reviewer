Learnings:

- Added GitLab Duo provider and three models: sonnet (balanced), haiku (fast), opus (quality).
- OpenCode config does not support automatic provider arrays; fallback must be manual.

Conventions followed:

- Preserve existing providers (cli-proxy-api, google, nvidia) as explicit fallbacks.
- Use _fallback_notes keys in both files to document manual switching strategy.

Successful approaches:

- Mirror existing provider structure when adding new providers.
- Update agent defaults to point at new models while keeping prior models available.
