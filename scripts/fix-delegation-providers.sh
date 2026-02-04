#!/bin/bash
# fix-delegation-providers.sh
# Fixes delegation issues by updating connected providers cache
# and ensuring categories are configured in oh-my-opencode.json
#
# Usage: ./fix-delegation-providers.sh [--dry-run]
#
# Date: 2026-02-02

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Paths
CACHE_DIR="$HOME/.cache/oh-my-opencode"
PROVIDERS_CACHE="$CACHE_DIR/connected-providers.json"
CONFIG_DIR="$HOME/.config/opencode"
OMO_CONFIG="$CONFIG_DIR/oh-my-opencode.json"

# Default functional providers (customize as needed)
FUNCTIONAL_PROVIDERS='["gitlab", "github-copilot", "cli-proxy-api"]'

DRY_RUN=false
if [[ "$1" == "--dry-run" ]]; then
    DRY_RUN=true
    echo -e "${YELLOW}DRY RUN MODE - No changes will be made${NC}"
fi

echo -e "${BLUE}=== Delegation Provider Fix Script ===${NC}"
echo ""

# Step 1: Check and fix connected providers cache
echo -e "${BLUE}Step 1: Checking connected providers cache...${NC}"

if [[ -f "$PROVIDERS_CACHE" ]]; then
    echo "Current cache content:"
    cat "$PROVIDERS_CACHE"
    echo ""
    
    # Check for problematic providers
    if grep -q '"anthropic"' "$PROVIDERS_CACHE" || grep -q '"openai"' "$PROVIDERS_CACHE"; then
        echo -e "${YELLOW}WARNING: Found anthropic/openai in cache - these may cause issues if not configured${NC}"
    fi
else
    echo -e "${YELLOW}Cache file not found - will create${NC}"
fi

if [[ "$DRY_RUN" == false ]]; then
    mkdir -p "$CACHE_DIR"
    cat > "$PROVIDERS_CACHE" << EOF
{
  "connected": $FUNCTIONAL_PROVIDERS,
  "updatedAt": "$(date -u +"%Y-%m-%dT%H:%M:%S.000Z")"
}
EOF
    echo -e "${GREEN}Updated providers cache with: $FUNCTIONAL_PROVIDERS${NC}"
else
    echo -e "${YELLOW}Would update providers cache with: $FUNCTIONAL_PROVIDERS${NC}"
fi

echo ""

# Step 2: Check oh-my-opencode.json for categories
echo -e "${BLUE}Step 2: Checking oh-my-opencode.json for categories section...${NC}"

if [[ -f "$OMO_CONFIG" ]]; then
    if grep -q '"categories"' "$OMO_CONFIG"; then
        echo -e "${GREEN}Categories section found in config${NC}"
        echo "Current categories:"
        # Extract and display categories (basic parsing)
        grep -A 50 '"categories"' "$OMO_CONFIG" | head -40
    else
        echo -e "${YELLOW}WARNING: No categories section found in oh-my-opencode.json${NC}"
        echo -e "${YELLOW}You should add a categories section to override the fallback chain${NC}"
        echo ""
        echo "Example categories section to add:"
        cat << 'EOF'
  "categories": {
    "quick": {
      "model": "gitlab/duo-chat-gpt-5-2-codex",
      "description": "Trivial tasks"
    },
    "visual-engineering": {
      "model": "gitlab/duo-chat-gpt-5-2-codex",
      "description": "Frontend, UI/UX"
    },
    "ultrabrain": {
      "model": "gitlab/duo-chat-opus-4-5",
      "description": "Deep reasoning"
    },
    "deep": {
      "model": "gitlab/duo-chat-opus-4-5",
      "description": "Autonomous problem-solving"
    },
    "artistry": {
      "model": "gitlab/duo-chat-sonnet-4-5",
      "description": "Creative approaches"
    },
    "unspecified-low": {
      "model": "github-copilot/claude-haiku-4.5",
      "description": "Low effort tasks"
    },
    "unspecified-high": {
      "model": "gitlab/duo-chat-sonnet-4-5",
      "description": "High effort tasks"
    },
    "writing": {
      "model": "gitlab/duo-chat-sonnet-4-5",
      "description": "Documentation"
    }
  }
EOF
    fi
else
    echo -e "${RED}ERROR: oh-my-opencode.json not found at $OMO_CONFIG${NC}"
fi

echo ""

# Step 3: Summary
echo -e "${BLUE}=== Summary ===${NC}"
echo ""
echo "Providers cache: $PROVIDERS_CACHE"
echo "Config file: $OMO_CONFIG"
echo ""

if [[ "$DRY_RUN" == false ]]; then
    echo -e "${GREEN}Changes applied!${NC}"
    echo ""
    echo -e "${YELLOW}IMPORTANT: You may need to restart OpenCode for config changes to take effect.${NC}"
else
    echo -e "${YELLOW}Dry run complete. Run without --dry-run to apply changes.${NC}"
fi

echo ""
echo "To verify fix, test delegation with:"
echo '  delegate_task(category="quick", load_skills=[], description="Test", prompt="Create /tmp/test.txt")'
echo ""
echo "Documentation: $CONFIG_DIR/docs/DELEGATION-TROUBLESHOOTING.md"
