## 1. Create Puter Provider Package

- [x] 1.1 Create provider directory structure
- [x] 1.2 Implement `PuterLanguageModel` class with `LanguageModelV3` interface
- [x] 1.3 Implement `doGenerate()` method using direct HTTP calls to Puter API
- [x] 1.4 Implement `doStream()` method with NDJSON parsing for streaming
- [x] 1.5 Create `createPuter()` provider factory function
- [x] 1.6 Handle Puter authentication (authToken + Origin header)

## 2. Add Models Configuration

- [x] 2.1 Add popular models to provider:
  - `puter/gpt-5-nano` → `openai/gpt-5-nano` (default, fast, free)
  - `puter/gpt-5.2-chat` → `openai/gpt-5.2-chat` (advanced)
  - `puter/claude-sonnet-4` → `anthropic/claude-sonnet-4` (Claude via Puter)
  - `puter/claude-opus-4-5` → `anthropic/claude-opus-4-5` (Claude Opus via Puter)
  - `puter/gemini-2.5-flash` → `google/gemini-2.5-flash` (Gemini via Puter)
  - `puter/gemini-2.5-flash-lite` → `google/gemini-2.5-flash-lite` (Gemini lite)

## 3. Configure OpenCode

- [x] 3.1 Add `puter` provider to `opencode.json`
- [x] 3.2 Document User-Pays authentication flow

## 4. Validation

- [x] 4.1 Run `openspec validate add-puter-provider --strict --no-interactive`
- [x] 4.2 Test provider loads correctly
- [x] 4.3 Test chat completion with `puter/gpt-5-nano` - **VERIFIED WORKING**
- [x] 4.4 Test streaming works correctly - **VERIFIED WORKING**

## Implementation Summary

### Key Fix: Origin Header Required

The Puter API requires an `Origin: https://puter.com` header for authentication to work. Without this header, requests return 403 Forbidden even with a valid auth token.

### Architecture Change: Direct HTTP Instead of SDK

The original implementation used `@heyputer/puter.js` SDK, but this caused authentication issues in Node.js environments due to the SDK's VM context handling. The fix was to use direct HTTP calls to the Puter API:

**API Endpoint**: `POST https://api.puter.com/drivers/call`

**Required Headers**:
```
Content-Type: application/json
Origin: https://puter.com
```

**Request Body**:
```json
{
  "interface": "puter-chat-completion",
  "driver": "ai-chat",
  "method": "complete",
  "args": {
    "messages": [...],
    "model": "openai/gpt-5-nano",
    "stream": true/false
  },
  "auth_token": "<JWT_TOKEN>"
}
```

### Files Created/Modified

1. `providers/puter/index.ts` - Main provider implementation
   - `PuterLanguageModel` class implementing `LanguageModelV3`
   - `createPuter()` factory function
   - Direct HTTP calls with proper Origin header
   - Model name mapping (e.g., `gpt-5-nano` → `openai/gpt-5-nano`)
   - NDJSON streaming parser for streaming responses

2. `providers/puter/package.json` - Package configuration
   - Dependencies: `@ai-sdk/provider` only (removed `@heyputer/puter.js`)

3. `providers/puter/README.md` - Documentation
   - Authentication instructions
   - Available models list
   - Usage examples

4. `providers/puter/test.ts` - Test script

### Configuration Added

`opencode.json` updated with:
- `puter` provider using `file:///home/agent/.config/opencode/providers/puter`
- 6 popular models configured
- Auth token via `${PUTER_AUTH_TOKEN}` environment variable

### Test Results (2026-01-26)

```
Testing Puter Provider (Direct HTTP)...

1. Creating language model...
   ✅ Model created: openai/gpt-5-nano
   Provider: puter
   Spec version: v3

2. Testing doGenerate (non-streaming)...
   ✅ Generate result: { type: 'text', text: 'Hello' }

3. Testing doStream (streaming)...
   Response: 1, 2, 3
   ✅ Stream completed with 11 chunks

✅ Provider test complete!
```

### Authentication Requirements

1. **Auth Token**: JWT Bearer token from Puter (set via `PUTER_AUTH_TOKEN` env var)
2. **Origin Header**: Must be `https://puter.com` for API to accept requests
3. **App ID**: Embedded in the JWT token (not passed separately)

### Known Limitations

- The `Origin` header spoofing works in Node.js but may not work in browser environments due to CORS restrictions
- For browser usage, use the official Puter.js SDK instead
