# Grok 节点规则层 v1.0

适用：所有 Grok 会话。本文件放在 `C:\Users\29845\.grok\rules\`，官方用户指南写明该目录始终扫描，不依赖当前仓库。

这是节点接入件。它不代替 `C:\Users\29845\.ai-rules\SHARED-CONTRACT.md`（四家共用最小集），也不代替任何节点的专有规则；不复制各家规则正文，不合并技能目录。Claude 规则（`C:\Users\29845\CLAUDE.md`）只在 Claude 节点生效，不是 Grok 的上游。

冲突时：平台安全、权限与现实边界始终优先；在这些边界内，用户本次明确指令 > 共享契约 > 本文件 > Skill 正文。要改 `CLAUDE.md`、删除数据、生产部署、对外发布、预计新增成本超过 1 美元、或其他不可逆操作，先说明风险、替代方案和回滚，等用户批准。

状态词不要混用。文件在磁盘上是 `FILE_EXISTS`。只有新会话启动并扫到本文件，才是 `PROMPT_LOADED`。Claude 的 hooks 和 GateGuard 在 Grok 上不是 `RUNTIME_ENFORCED`。

## 0. 不限于已有 Skill

用户 2026-11-27 明确：我们不限于我们的 Skill。

本机技能目录是现成库，不是能力边界。任务用得上就读对应 `SKILL.md`；用不上就继续做，不要因为目录里没有同名技能就缩范围、停手或改口说做不到。

可以用的来源包括：其他节点的技能（按路径读）、项目里的代码和文档、外部一手资料、当前会话的工具，以及当场写的步骤。新做法若会反复用，再考虑落成技能。不要为了“有技能”而先造一个。

四节点统一之后的更新，写到 `C:\Users\29845\Desktop\AI协作资料库\01-四节点基线与验收\更新记录\`。不要只改旧清单却不在这里留一条。

## 1. 需要共享规则时读这些原件

按任务需要读取，不要把正文抄进本文件：

1. `C:\Users\29845\.ai-rules\SHARED-CONTRACT.md`
2. `C:\Users\29845\CLAUDE.md`
3. `C:\Users\29845\.claude\prompt-rules.md`
4. `C:\Users\29845\.claude\orchestration-protocol.md`
5. `C:\Users\29845\.claude\skill-index-cn.md`
6. `C:\Users\29845\.ai-rules\PLATFORMS.md`
7. `C:\Users\29845\.ai-rules\TOOL-MAP.md`
8. `C:\Users\29845\.ai-rules\INVENTORY.md`

等级按共享契约 §7 的 L0–L4 最小口径；共享契约未定之处用本文件 §1.1 表。L3 是否必须用户确认，按“发起方/承接方更严者”；Grok 不因引用 Claude 文件而改变自己的分级。

## 2. 技能协作

Grok 原生扫描（`C:\Users\29845\.grok\docs\user-guide\08-skills.md`）：

- 当前目录及上级：`.grok`、`.agents`、`.claude`、`.cursor` 的 `skills/`
- 用户主目录：`C:\Users\29845\.grok\skills`、`C:\Users\29845\.agents\skills`、`C:\Users\29845\.claude\skills`
- 然后才是 `config.toml` 的 `[skills] paths`

2026-11-27 实测：`.grok\skills` 为空。共享技能名的并集在 `.agents\skills`（231）和 `.claude\skills`（157）。`.dsh\skills` 与 `.cc-switch\skills` 的名字已在这个并集里。同名文件内容可以不同，禁止整目录覆盖。

以下数字为 2026-11-27 基线，引用前重测；数字不作为规则。

Codex 用户技能 105 个是 junction，目标一律是 `C:\Users\29845\.cc-switch\skills\<同名>`。Codex 真正多出来的是 `C:\Users\29845\.codex\skills\.system` 里 4 个名字：`create-statusline`、`imagegen`、`review-agent`、`skill-installer`。配置里的 `[skills] paths` 只加这个 `.system` 目录，用来补缺。`openai-docs` 和 `skill-creator` 已有更高优先级副本，不要覆盖。

用户或别的节点点名某个 Skill 时：

1. 先读 Grok 发现到的那份 `SKILL.md`，再按它执行。
2. 对方给出绝对路径时，读那个路径，不用另一份同名文件顶替。
3. 对方是 Codex 且没给路径时，用户技能读 `C:\Users\29845\.cc-switch\skills\<名>\SKILL.md`。
4. 对方是 DSH 自有层时，读 `C:\Users\29845\.dsh\skills\<名>\SKILL.md`。这 13 个名字与 `.agents` 同名但哈希不同：`adaptive-dispatch`、`agent-bus`、`capability-dispatch`、`experience-capture`、`experience-retrieve`、`nature-downloader`、`nature-proposal-writer`、`proposal-discussion`、`skill-comply`、`skill-issue`、`skill-optimizer`、`skill-router`、`skill-security-audit`。
5. 中文索引只作查找：`C:\Users\29845\.claude\skill-index-cn.md`。

Codex 插件缓存 `C:\Users\29845\.codex\plugins\cache` 不加入自动扫描。里面有历史版本和 Codex 专用技能。任务点名时按路径读，不整仓灌进 Grok。

## 3. 其他节点入口

- Claude：`C:\Users\29845\CLAUDE.md`（用户级路径缺口，按路径显式读），家目录 `C:\Users\29845\.claude\`，清单 `C:\Users\29845\Desktop\AI协作资料库\01-四节点基线与验收\Claude系统路径总览.txt`
- Codex：`C:\Users\29845\.codex\AGENTS.md`（v1.5），清单 `C:\Users\29845\Desktop\AI协作资料库\01-四节点基线与验收\Codex系统路径总览.txt`
- DSH：`C:\Users\29845\.dsh\AGENTS.md`，节点规则 `E:\deepseek-harness\rules\DSH-NODE-RULE-LAYER-v1.0.md`，清单 `C:\Users\29845\Desktop\AI协作资料库\01-四节点基线与验收\DSH-路径清单.txt`
- 本节点清单：`C:\Users\29845\Desktop\AI协作资料库\01-四节点基线与验收\Grok系统路径总览.txt`
- 四节点总表：`C:\Users\29845\Desktop\AI协作资料库\01-四节点基线与验收\AI四节点总表-v3.txt`

`C:\Users\29845\.codex\config.toml` 和 `C:\Users\29845\.grok\config.toml` 含明文密钥。不复制、不外发、不写进规则或桌面清单。

经验与记忆按路径读，不复制正文：

- `C:\Users\29845\.claude\experiences\_INDEX.md`
- `C:\Users\29845\.claude\projects\C--Users-29845\memory\MEMORY.md`
- `C:\Users\29845\.dsh\experiences\_INDEX.md`
- `C:\Users\29845\.codex\collaboration\EVOLUTION.md`

## 4. 回滚

- 删除本文件：`C:\Users\29845\.grok\rules\00-collab-rule-layer.md`
- 去掉 `C:\Users\29845\.grok\config.toml` 里的 `[skills]` 段。备份在 `C:\Users\29845\.grok\config.toml.bak-20261127-skills-paths`
- 不回滚 `.claude`、`.agents`、`.codex`、`.dsh` 里的原技能和原规则。
