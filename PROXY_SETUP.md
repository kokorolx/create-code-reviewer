# OpenCode CLI Proxy API Configuration

## Configuration Files Created

### Global Config: ~/.config/opencode/opencode.json
```json
{
  "$schema": "https://opencode.ai/config.json",
  "provider": {
    "cli-proxy-api": {
      "npm": "@ai-sdk/openai-compatible",
      "name": "CLI Proxy API",
      "options": {
        "baseURL": "https://ai-proxy.thnkandgrow.com/v1"
      }
    }
  },
  "model": "cli-proxy-api/gemini-claude-sonnet-4-5"
}
```

### Updated Agents Config: ~/.config/opencode/oh-my-opencode.json
Updated with correct model IDs from the proxy.

## Proxy API Test Results

The proxy API is working correctly:

```bash
# List models
curl -H "Authorization: Bearer opencode_wI0WNjV3RTnqYepyJTGxJ7r9jAM2TcV" \
  https://ai-proxy.thnkandgrow.com/v1/models

# Test chat completion
curl -X POST -H "Authorization: Bearer opencode_wI0WNjV3RTnqYepyJTGxJ7r9jAM2TcV" \
  -H "Content-Type: application/json" \
  -d '{"model": "gemini-claude-sonnet-4-5", "messages": [{"role": "user", "content": "Hello"}]}' \
  https://ai-proxy.thnkandgrow.com/v1/chat/completions
```

## Available Models on Proxy
- gemini-claude-opus-4-5-thinking
- gemini-claude-sonnet-4-5
- gemini-3-pro-image-preview
- gemini-3-flash-preview
- qwen/qwen3-coder-480b-a35b-instruct
- qwen3-coder-plus
- qwen3-coder-flash
- And more...

## Setup Steps Completed

1. ✅ Created ~/.config/opencode/opencode.json with proxy provider config
2. ✅ Installed @ai-sdk/openai-compatible in OpenCode's bin directory
3. ✅ Updated oh-my-opencode.json with correct model IDs
4. ✅ Verified proxy API is accessible and working

## Environment Variable
Set the API key for each session:
```bash
export CLI_PROXY_API_KEY="opencode_wI0WNjV3RTnqYepyJTGxJ7r9jAM2TcV"
```

## Usage
```bash
# Set the API key
export CLI_PROXY_API_KEY="opencode_wI0WNjV3RTnqYepyJTGxJ7r9jAM2TcV"

# List models
opencode models

# Run with default model
opencode run "Hello"

# Run with specific model
opencode --model cli-proxy-api/gemini-claude-sonnet-4-5 run "Hello"
```

## Note
The custom provider configuration may require OpenCode to be restarted or the cache to be cleared to take effect. Run:
```bash
rm -rf ~/.cache/opencode/*
```
