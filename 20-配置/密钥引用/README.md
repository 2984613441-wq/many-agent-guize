# 密钥引用

本目录只登记引用，不存放密钥。

| 引用 | 来源 | 备注 |
|---|---|---|
| `ANTHROPIC_AUTH_TOKEN` | Windows 凭据管理器或用户环境变量 | Claude settings 模板使用 |
| Codex/Grok API key | 各自 config.toml/凭据层 | 不复制、不外发、不进 Git |

规则：配置模板写 `${ENV_VAR}` 或 `<credential-ref>`；真实值留在本机凭据层；发现明文密钥只登记路径和风险，不回显值。
