#!/bin/bash
# UserPromptSubmit hook，每次对话自动拉取记忆注入上下文
ENV_FILE="$HOME/.claude/channels/mem0/.env"
[ -f "$ENV_FILE" ] || exit 0
source "$ENV_FILE"
[ -z "$MEM0_API_URL" ] || [ -z "$MEM0_TOKEN" ] && exit 0
MEMORIES=$(curl -sf --max-time 3 -H "Authorization: Bearer $MEM0_TOKEN" "$MEM0_API_URL/v1/memory" 2>/dev/null)
[ -z "$MEMORIES" ] && exit 0
echo "=== Long-term Memory ==="
echo "$MEMORIES"
echo "========================"
