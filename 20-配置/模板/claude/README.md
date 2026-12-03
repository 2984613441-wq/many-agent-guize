# Claude settings 脱敏模板

- 来源（实际生效）：`C:\Users\29845\.claude\settings.json`
- 来源 SHA256：`81721b8c8aa1ce829de317e08c6cf0a094ff8c162863426d70e125f92dec2ce6`；大小：2485 B
- 模板：`settings.template.json`（`ANTHROPIC_AUTH_TOKEN` 替换为 `${ANTHROPIC_AUTH_TOKEN}`，其他配置保留）
- 原生加载路径：`C:\Users\29845\.claude\settings.json`
- 实际配置未改；模板不生效，只作维护参考。
- 凭据引用：`ANTHROPIC_AUTH_TOKEN` → Windows 凭据管理器/用户环境变量；不要把真实值写进本库。
- 权限：`permissions.deny` 24 条保留；hooks 保留（UserPromptSubmit/Stop/PreToolUse）。
