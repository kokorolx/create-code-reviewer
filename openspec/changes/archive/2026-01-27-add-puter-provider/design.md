## Context

Puter.js provides free AI models but uses a custom driver protocol, not OpenAI-compatible REST. OpenCode uses Vercel AI SDK which requires providers to implement `LanguageModelV3` interface.

**Key finding from research:**
- Puter.js SDK calls: `puter.ai.chat(messages, { model, stream })`
- Authentication: Bearer token from Puter session (`this.authToken`)
- No direct REST API - must wrap the SDK

## Goals / Non-Goals

**Goals:**
- Make Puter's free models work as normal OpenCode models
- Support both sync and streaming responses
- Handle Puter's User-Pays authentication model

**Non-Goals:**
- Publishing to npm (can be local provider initially)
- Supporting all 500+ Puter models (start with popular ones)

## Decisions

### Decision 1: Implement LanguageModelV3 Directly

**What**: Create a class implementing `LanguageModelV3` that wraps Puter.js SDK.

**Why**: 
- Puter doesn't have OpenAI-compatible REST API
- `@ai-sdk/openai-compatible` won't work
- Direct implementation gives full control

**Code structure**:
```typescript
// puter-language-model.ts
import { LanguageModelV3 } from '@ai-sdk/provider';

export class PuterLanguageModel implements LanguageModelV3 {
  readonly specificationVersion = 'V3';
  readonly provider = 'puter';
  readonly modelId: string;
  
  constructor(modelId: string, private puter: any) {
    this.modelId = modelId;
  }

  async doGenerate(options: LanguageModelV3CallOptions) {
    const messages = this.convertPrompt(options.prompt);
    const response = await this.puter.ai.chat(messages, {
      model: this.modelId,
      temperature: options.temperature,
      max_tokens: options.maxOutputTokens,
    });
    
    return {
      content: [{ type: 'text', text: response.message?.content || response.toString() }],
      finishReason: 'stop',
      usage: { inputTokens: 0, outputTokens: 0 }, // Puter doesn't expose usage
    };
  }

  async doStream(options: LanguageModelV3CallOptions) {
    const messages = this.convertPrompt(options.prompt);
    const stream = await this.puter.ai.chat(messages, {
      model: this.modelId,
      stream: true,
      temperature: options.temperature,
    });
    
    // Transform Puter's async iterable to AI SDK stream format
    return { stream: this.transformStream(stream) };
  }
}
```

### Decision 2: Authentication via Environment or Config

**What**: Support Puter auth token via environment variable or opencode.json config.

**Why**: 
- Puter's User-Pays model requires user authentication
- Users get auth token from Puter session
- Flexible configuration options

**Options**:
```json
{
  "provider": {
    "puter": {
      "options": {
        "authToken": "${PUTER_AUTH_TOKEN}"
      }
    }
  }
}
```

### Decision 3: Model Naming Convention

**What**: Use `puter/` prefix for all models.

**Why**: 
- Clear that these are Puter-proxied models
- Distinguishes from direct provider access
- Consistent with other providers

## Risks / Trade-offs

| Risk | Mitigation |
|------|------------|
| Puter SDK requires browser environment | Test in Node.js; may need polyfills |
| No usage metrics from Puter | Return 0 for token counts |
| User-Pays requires Puter account | Document auth flow clearly |

## Open Questions

1. Does Puter.js SDK work in Node.js or browser-only?
2. How to handle Puter session expiration?
3. Should we cache the Puter SDK instance?
