# Configure mem0-sync

接收用户提供的 `api_url` 和 `token` 参数，并执行以下操作：

1. 去掉 `api_url` 末尾的 `/`，创建目录 `~/.claude/channels/mem0/`。
2. 将配置写入 `~/.claude/channels/mem0/.env`，内容为 `MEM0_API_URL=<api_url>` 和 `MEM0_TOKEN=<token>`；应安全引用 shell 特殊字符，且不要在输出中泄露 token。
3. 对该文件执行 `chmod 600`。
4. 执行 `curl -sf -H "Authorization: Bearer $TOKEN" "$URL/v1/memory"` 测试连通性；失败时报告错误并保留配置以便用户修正。
5. 运行本插件目录下的 `~/.claude/plugins/mem0-sync/hooks/setup-hooks.sh` 注册 UserPromptSubmit hook。
6. 显示 API 地址、连通性和 hook 注册结果，token 仅显示已配置，不显示原值。
