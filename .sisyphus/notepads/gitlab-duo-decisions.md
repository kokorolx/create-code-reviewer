Decisions:

- Primary provider: GitLab Duo added as 'gitlab' provider. Rationale: user requested GitLab Duo as primary.
- Main model: gitlab/duo-chat-sonnet-4-5 chosen for overall orchestration and planning.
- plan agent uses sonnet, build agent uses haiku (faster) to balance planning vs coding speed.
- oh-my-opencode agents updated to use GitLab Duo models per request.
- Kept existing providers untouched to allow manual fallback switching.
