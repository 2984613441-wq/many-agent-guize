# 外部规范与借鉴

- CC Switch 官方：https://ccswitch.io/llms.txt ；仓库 https://github.com/farion1231/cc-switch
  - 借鉴：Provider/MCP/Skills/提示词一处管理、按工具同步、读 live 变化；仅作消费端。
- chezmoi：https://www.chezmoi.io/user-guide/setup/
  - 借鉴：source dir、diff 后 apply、模板/密钥分离；不整套引入。
- Agent Skills：https://agentskills.io/specification
  - 借鉴：完整包 SKILL.md/scripts/references/assets、相对路径、name=目录名。
- MAST：https://arxiv.org/abs/2503.13657
  - 借鉴：多 Agent 失败常来自规格/协调/验证；用于 owner/回执/验证设计。
- AutoGen：https://microsoft.github.io/autogen/
  - 借鉴：显式消息/角色；不引入运行时。
- Anthropic 长任务 harness：https://www.anthropic.com/engineering/harness-design-long-running-apps
  - 借鉴：外部工件/检查点/审查门，不依赖对话记忆。
