# SISYPHUS DELEGATION SETUP - COMPLETE ✓

## What Was Fixed

### Problem
Sisyphus was implementing code directly instead of delegating to specialized coding agents.

### Solution
Added comprehensive delegation rules that force Sisyphus to delegate coding tasks.

---

## Files Created/Modified

### 1. `/Users/tamlh/.config/opencode/SISYPHUS_CODING_DELEGATION_RULES.md`
**Purpose**: Comprehensive delegation guidelines for Sisyphus
**Contains**:
- Decision tree for when to delegate
- Mandatory delegation triggers
- 6-section delegation prompt format
- Session continuity rules
- Verification procedures
- Cost optimization guide

### 2. `/Users/tamlh/.config/opencode/oh-my-opencode.json` (UPDATED)
**Changes**:
- Added `sisyphus-junior` agent (fast coding model: qwen3-coder-plus)
- Updated `sisyphus` agent with CRITICAL DELEGATION RULES in prompt_append
- Configured delegation workflow

### 3. `/Users/tamlh/.config/opencode/test_sisyphus_delegation.sh`
**Purpose**: Automated verification script
**Tests**: 16 checks covering configuration, models, and delegation setup

---

## How It Works Now

```
USER: "Add login endpoint to server.js"
    │
    ▼
SISYPHUS (Orchestrator)
    │
    ├─ Checks: Is this a coding task? YES
    ├─ Creates: Delegation with 6 sections
    ├─ Delegates to: sisyphus-junior agent
    │
    ▼
SISYPHUS-JUNIOR (Coder)
    │
    ├─ Reads existing patterns
    ├─ Implements code
    ├─ Runs lsp_diagnostics
    ├─ Verifies tests
    │
    ▼
SISYPHUS (Verification)
    │
    ├─ Checks diagnostics
    ├─ Runs tests
    ├─ Confirms completion
    ├─ Reports to user
```

---

## Delegation Triggers (MANDATORY)

When Sisyphus sees these, it MUST delegate:

| Trigger | Action |
|---------|--------|
| "implement", "add feature", "create" | DELEGATE |
| "write code", "build", "develop" | DELEGATE |
| "refactor", "update logic", "modify" | DELEGATE |
| "fix bug" (multi-line) | DELEGATE |
| "add function/method/class" | DELEGATE |

**Exceptions** (OK to do directly):
- Single-line typo fixes
- Variable renaming (with LSP)
- Adding comments
- Simple config changes (1-2 lines)

---

## 6-Section Delegation Format

Every delegation MUST include:

1. **TASK**: Atomic, specific goal
2. **EXPECTED OUTCOME**: Concrete deliverables
3. **REQUIRED TOOLS**: Explicit tool whitelist
4. **MUST DO**: Exhaustive requirements
5. **MUST NOT DO**: Forbidden actions
6. **CONTEXT**: File paths, patterns, constraints

---

## Quick Reference

### Agent Roles

| Agent | Role | Model | Speed |
|-------|------|-------|-------|
| sisyphus | Orchestrator | claude-sonnet-4.5 | - |
| sisyphus-junior | Coder | qwen3-coder-plus | 662 tok/s |
| explore | Code search | qwen3-coder-plus | 662 tok/s |
| librarian | Research | gpt-5.1-codex-mini | Fast |
| oracle | Architecture | deepseek-r1 | Slow |

### When to Use Each

```
Simple coding → sisyphus-junior (via category='quick')
UI/UX work → sisyphus-junior (via category='visual-engineering')
Research → explore/librarian (background)
Architecture → oracle (when needed)
Complex planning → sisyphus keeps control
```

---

## Verification

Run the test script anytime:

```bash
/Users/tamlh/.config/opencode/test_sisyphus_delegation.sh
```

**Expected**: 16/16 tests pass ✓

---

## Example Usage

### ❌ OLD (Sisyphus doing everything)
```
User: "Add auth middleware"
Sisyphus: *writes code directly*
```

### ✅ NEW (Sisyphus delegates)
```
User: "Add auth middleware"
Sisyphus: 
  1. Researches existing patterns (explore - background)
  2. Creates delegation with 6 sections
  3. Delegates to sisyphus-junior
  4. Verifies with lsp_diagnostics
  5. Reports completion to user
```

---

## Session Continuity (CRITICAL)

Every delegation returns `session_id`. **ALWAYS REUSE IT**:

```typescript
// First delegation
const result = delegate_task(category: "quick", ...)
const session_id = result.session_id  // SAVE THIS

// Follow-up (if fix needed)
delegate_task(
  session_id: session_id,  // REUSE
  prompt: "Fix: Type error on line 42"
)
```

**Why?**
- Coder retains full context
- No re-reading files
- Saves 70%+ tokens
- Faster iteration

---

## Cost Optimization

| Category | Model | Cost | When |
|----------|-------|------|------|
| quick | qwen3-coder-plus | FREE | 90% of tasks |
| visual-engineering | specialized | Medium | UI/UX |
| ultrabrain | deepseek-r1 | High | Complex only |

**Default**: Use `category='quick'` for most coding tasks.

---

## Next Steps

1. **Test the setup**:
   ```bash
   opencode chat sisyphus "Add a hello world function to test.js"
   ```

2. **Verify delegation**:
   - Check that Sisyphus creates delegation with 6 sections
   - Check that sisyphus-junior is invoked
   - Check that code is properly verified

3. **Monitor behavior**:
   - Sisyphus should announce "Delegating to coding agent"
   - Session continuity should be used for follow-ups
   - All coding tasks (>1 line) should be delegated

---

## Troubleshooting

### Issue: Sisyphus still coding directly
**Fix**: Check that oh-my-opencode.json has CRITICAL DELEGATION RULES in sisyphus prompt_append

### Issue: sisyphus-junior not found
**Fix**: Run test script to verify configuration

### Issue: No delegation happening
**Fix**: Ensure oh-my-opencode plugin is loaded in opencode.json

---

## Configuration Files Reference

```
/Users/tamlh/.config/opencode/
├── oh-my-opencode.json                      # Agent configs
├── SISYPHUS_CODING_DELEGATION_RULES.md      # Delegation guidelines
├── test_sisyphus_delegation.sh              # Verification script
└── opencode.json                            # Model configs
```

---

**Status**: ✓ ALL SYSTEMS CONFIGURED
**Test Results**: 16/16 PASSED
**Ready**: YES

**Created**: 2026-01-25
