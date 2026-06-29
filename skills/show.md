# Show long-term memories

执行 `source ~/.claude/channels/mem0/.env`，确认 `MEM0_API_URL` 和 `MEM0_TOKEN` 均已配置，然后运行：

```bash
source ~/.claude/channels/mem0/.env && curl -sf -H "Authorization: Bearer $MEM0_TOKEN" "$MEM0_API_URL/v1/memory"
```

按服务返回的每行 `[id] content` 格式清晰展示全部记忆。空响应时说明当前没有记忆；请求失败时显示可操作的错误信息，不要伪造结果。
