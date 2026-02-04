#!/bin/bash
# validate-providers.sh
# Quick validation script - returns exit code 1 if providers cache has issues
# Can be used as a pre-flight check before delegation

PROVIDERS_CACHE="$HOME/.cache/oh-my-opencode/connected-providers.json"

if [[ ! -f "$PROVIDERS_CACHE" ]]; then
    echo "WARN: Providers cache missing"
    exit 1
fi

if grep -q '"anthropic"' "$PROVIDERS_CACHE" && [[ -z "$ANTHROPIC_API_KEY" ]]; then
    echo "WARN: anthropic in cache but ANTHROPIC_API_KEY not set"
    exit 1
fi

if grep -q '"openai"' "$PROVIDERS_CACHE" && [[ -z "$OPENAI_API_KEY" ]]; then
    echo "WARN: openai in cache but OPENAI_API_KEY not set"
    exit 1
fi

echo "OK: Providers cache looks valid"
exit 0
