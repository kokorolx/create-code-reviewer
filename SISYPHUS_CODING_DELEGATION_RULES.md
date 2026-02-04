# SISYPHUS CODING DELEGATION RULES

## CRITICAL: When to Delegate Coding Tasks

**SISYPHUS MUST DELEGATE** coding implementation to specialized agents. Sisyphus is an ORCHESTRATOR, not a primary coder.

---

## Delegation Decision Tree

```
USER REQUEST
    │
    ├─> Research/Exploration? → Use explore/librarian agents
    ├─> Architecture decision? → Use oracle agent
    ├─> Write/modify code? → DELEGATE TO CODER AGENT ⚠️
    │                         (THIS IS MANDATORY)
    └─> Simple typo/one-line? → OK to do directly
```

---

## MANDATORY Delegation Triggers

When you see these keywords, you MUST delegate to a coder agent:

| Trigger Phrase | Action |
|----------------|--------|
| "implement", "add feature", "create" | DELEGATE |
| "write code", "build", "develop" | DELEGATE |
| "refactor", "update logic", "modify" | DELEGATE |
| "fix bug" (multi-line) | DELEGATE |
| "add function/method/class" | DELEGATE |
| "integrate", "connect", "setup" | DELEGATE |

### Exceptions (OK to do directly):
- Single-line typo fixes
- Renaming variables (with LSP rename tool)
- Adding comments/documentation
- Simple config changes (1-2 lines)

---

## How to Delegate to Coder Agent

### Option 1: Use sisyphus-junior with 'quick' category (recommended for most tasks)

```typescript
delegate_task(
  category: "quick",  // Uses sisyphus-junior with optimized coding model
  load_skills: ["git-master", "frontend-ui-ux"],  // Add relevant skills
  prompt: `
TASK: Implement user authentication middleware in Express.js

EXPECTED OUTCOME:
- File: src/middleware/auth.ts created
- Exports: authenticateUser, requireRole functions
- Uses JWT for token validation
- Returns 401 for invalid tokens
- Returns 403 for insufficient permissions

REQUIRED TOOLS:
- write (for new file creation)
- edit (if modifying existing)
- lsp_diagnostics (verify no type errors)
- bash (for running tests)

MUST DO:
- Follow existing middleware patterns in src/middleware/
- Add proper TypeScript types
- Include JSDoc comments
- Handle edge cases (expired tokens, malformed tokens)
- Write unit tests in __tests__/auth.test.ts

MUST NOT DO:
- Use 'as any' or '@ts-ignore'
- Skip error handling
- Commit changes (I will do that)
- Install new packages without asking

CONTEXT:
- Project uses Express.js v4.18
- JWT library: jsonwebtoken v9.0
- Existing auth pattern in src/middleware/logger.ts
- TypeScript strict mode enabled
`,
  run_in_background: false  // Wait for result
)
```

### Option 2: Use visual-engineering category (for UI/UX work)

```typescript
delegate_task(
  category: "visual-engineering",
  load_skills: ["frontend-ui-ux", "ui-ux-pro-max"],
  prompt: `[detailed prompt as above]`,
  run_in_background: false
)
```

### Option 3: Use ultrabrain category (for complex architecture)

```typescript
delegate_task(
  category: "ultrabrain",
  load_skills: [],
  prompt: `[detailed prompt as above]`,
  run_in_background: false
)
```

---

## Verification After Delegation

After the coder agent completes, Sisyphus MUST verify:

```typescript
// 1. Check LSP diagnostics
lsp_diagnostics(filePath: "<modified_file>", severity: "error")

// 2. Run tests if available
bash("npm test", "Run tests to verify changes")

// 3. Check git diff
bash("git diff --stat", "Show changed files")

// 4. If verification fails, continue the session
delegate_task(
  session_id: "{previous_session_id}",  // CRITICAL: Reuse session
  prompt: "Fix: Type error on line 42: Property 'id' does not exist on type 'User'"
)
```

---

## Anti-Patterns (FORBIDDEN)

### ❌ BAD: Sisyphus writes code directly
```typescript
// User: "Add a login endpoint to our Express app"
// Sisyphus: *uses write() to create code*
// WRONG! Should have delegated.
```

### ✅ GOOD: Sisyphus delegates to coder
```typescript
// User: "Add a login endpoint to our Express app"
// Sisyphus: *creates delegation with all 6 sections*
delegate_task(category: "quick", load_skills: ["git-master"], prompt: "...")
```

---

## Session Continuity (CRITICAL)

Every delegation returns a session_id. ALWAYS store and reuse it:

```typescript
// First delegation
const result1 = delegate_task(...);
const session_id = result1.session_id;  // SAVE THIS

// Follow-up (if needed)
const result2 = delegate_task(
  session_id: session_id,  // REUSE
  prompt: "Fix: Missing error handling in line 15"
);
```

**Why?**
- Coder agent retains full context
- No need to re-read files
- Saves 70%+ tokens
- Faster iteration

---

## Cost Optimization

| Category | Model | Cost | Use For |
|----------|-------|------|---------|
| quick | sisyphus-junior (fast model) | Low | Most coding tasks |
| visual-engineering | specialized frontend | Medium | UI/UX work |
| ultrabrain | deepseek-r1/sonnet | High | Complex architecture |

**Default**: Use `quick` category for 90% of coding tasks.

---

## Summary Checklist

Before implementing code yourself, ask:

- [ ] Is this more than a 1-line change?
- [ ] Does it involve writing/modifying logic?
- [ ] Does it require understanding existing patterns?
- [ ] Will it take more than 30 seconds?

**If YES to any → DELEGATE TO CODER AGENT**

---

## Example: Full Workflow

```typescript
// User request: "Add password reset functionality to our auth system"

// Step 1: Research (parallel background agents)
delegate_task(subagent_type: "explore", run_in_background: true, 
  prompt: "Find existing auth patterns in codebase...")
delegate_task(subagent_type: "librarian", run_in_background: true,
  prompt: "Find password reset best practices for Express.js...")

// Step 2: Get results
const patterns = background_output(task_id: "task_1");
const best_practices = background_output(task_id: "task_2");

// Step 3: Delegate implementation (NOT background)
const result = delegate_task(
  category: "quick",
  load_skills: ["git-master"],
  prompt: `
TASK: Implement password reset functionality

EXPECTED OUTCOME:
- POST /auth/reset-password-request endpoint
- POST /auth/reset-password endpoint  
- Generates secure reset token
- Sends email with reset link
- Token expires in 1 hour

[... rest of 6 sections ...]

CONTEXT:
${patterns}
${best_practices}
`
);

// Step 4: Verify
lsp_diagnostics(...);
bash("npm test");

// Step 5: If issues, continue session
if (issues) {
  delegate_task(
    session_id: result.session_id,
    prompt: "Fix: [specific issue]"
  );
}
```

---

**END OF SISYPHUS CODING DELEGATION RULES**
