# Forget a memory

接收用户提供的 `id` 参数。执行 `source ~/.claude/channels/mem0/.env`，确认配置完整，并用 URL 安全的 id 发送删除请求：

```bash
source ~/.claude/channels/mem0/.env && curl -sf -X DELETE -H "Authorization: Bearer $MEM0_TOKEN" "$MEM0_API_URL/v1/memory/$ID"
```

仅在服务确认成功后告知用户该记忆已删除；若 id 不存在、配置缺失或请求失败，报告对应错误。
