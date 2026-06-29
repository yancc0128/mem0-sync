# Save long-term memories

回顾本次对话，提取真正值得跨会话保留的关键信息，例如用户偏好、重要决策、稳定约束和项目背景；忽略临时细节、敏感凭据及重复内容。对每条独立记忆，先执行 `source ~/.claude/channels/mem0/.env`，再用以下请求保存：

```bash
source ~/.claude/channels/mem0/.env && curl -sf -X POST -H "Authorization: Bearer $MEM0_TOKEN" -H "Content-Type: application/json" --data '{"content":"..."}' "$MEM0_API_URL/v1/memory"
```

构造 JSON 时必须正确转义内容，建议用 Python 生成请求体。全部完成后列出已保存内容的简短摘要；若配置缺失或请求失败，明确报告且不要声称已保存。
