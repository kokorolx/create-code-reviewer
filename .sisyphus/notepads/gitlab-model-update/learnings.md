Learnings from GitLab Duo model assignment update

- Opus 4.5 is best for orchestration and deep reasoning; use as main model for orchestrator agents.
- GPT-5.2-Codex (gitlab/duo-chat-gpt-5-2-codex) excels at agentic coding and long autonomous runs; assign to primary coder and build/refactor agents.
- Haiku 4.5 provides very low latency and is useful for fast analysis and documentation lookups.
- Sonnet 4.5 is balanced; ideal for planning and general-purpose agents.
- Embedding SWE-bench scores directly into provider model metadata is more portable than JSON comments (since JSON doesn't support comments).

Conventions used:
- Added "swe_bench" numeric field and "notes" for each model in opencode.json to capture benchmark and rationale.
- Added a separate "model_notes" section in oh-my-opencode.json for human-readable summaries.

Successful approaches:
- Preserve existing provider blocks; only appended new models and fields to avoid breaking config.
