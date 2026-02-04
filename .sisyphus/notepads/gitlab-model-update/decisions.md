Decisions and rationale

- Set global main model in opencode.json to gitlab/duo-chat-opus-4-5 for highest-quality reasoning and orchestration.
- Keep agent.plan as gitlab/duo-chat-sonnet-4-5 for balanced planning.
- Set agent.build to gitlab/duo-chat-gpt-5-2-codex for agentic coding and long autonomous tasks.
- In oh-my-opencode.json, assign sisyphus to opus-4-5, sisyphus-junior and refactor to gpt-5-2-codex, explore and librarian to haiku-4-5, general to sonnet-4-5, oracle to opus-4-5.

Rationale: follow SWE-bench based mapping provided in task; do not remove existing provider configs.
