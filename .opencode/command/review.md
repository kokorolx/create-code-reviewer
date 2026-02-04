---
description: Comprehensive code review with 4 parallel subagents
---

# /review

Review code changes with comprehensive analysis using 4 parallel subagents.

## Arguments

- `PR#123` - Review PR by number (uses current repo)
- `https://github.com/owner/repo/pull/123` - Review PR by URL
- `--staged` - Review staged git changes locally
- `--config path` - Use custom config file

## Execution Steps

### Step 1: Parse Input

Extract:
- PR number or URL
- Repository owner/name
- Or detect staged changes

### Step 2: Load Skill

```javascript
skill({ name: "pr-code-reviewer" })
```

### Step 3: Execute Review

Follow the workflow defined in pr-code-reviewer skill:
1. Gather context
2. Classify changes
3. Smart trace
4. Launch 4 subagents
5. Iterative refinement
6. Generate report

### Step 4: Output

- Save report to `~/pr-reviews/`
- If `github_comment: true` in config, post to PR
- Display summary to user

## Examples

```
/review PR#456
/review https://github.com/acme/api/pull/789
/review --staged
```
