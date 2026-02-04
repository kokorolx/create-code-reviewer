# Change: Add Puter.js as AI Model Provider

## Why

Puter.js offers 500+ FREE AI models (GPT-5, Claude, Gemini, Grok, DeepSeek, Llama) via a "User-Pays" model. However, Puter uses a custom driver protocol, NOT an OpenAI-compatible REST API. To make these models work as normal OpenCode models, we need to create a custom `@ai-sdk/puter` provider that wraps the Puter.js SDK.

## What Changes

1. **Create `@ai-sdk/puter` npm package** - Implements `LanguageModelV3` interface wrapping Puter.js SDK
2. **Add `puter` provider to `opencode.json`** - Configure the provider with available models
3. **Document authentication** - Users must authenticate with Puter for the User-Pays model

## Technical Approach

Puter.js uses a driver-based architecture (`puter-chat-completion` driver) that doesn't expose a standard REST API. The solution is to implement the Vercel AI SDK's `LanguageModelV3` interface:

```typescript
class PuterLanguageModel implements LanguageModelV3 {
  async doGenerate(options) {
    // Convert AI SDK format to Puter.js format
    const response = await puter.ai.chat(messages, { model: this.modelId });
    return { content: [{ type: 'text', text: response.toString() }], ... };
  }
  
  async doStream(options) {
    // Use Puter's streaming: puter.ai.chat(..., { stream: true })
  }
}
```

## Impact

- Affected specs: New capability `puter-provider`
- Affected code:
  - New npm package: `@ai-sdk/puter` (or local provider file)
  - `opencode.json` - Add provider configuration
- Dependencies: `@heyputer/puter.js`, `@ai-sdk/provider`, `@ai-sdk/provider-utils`
