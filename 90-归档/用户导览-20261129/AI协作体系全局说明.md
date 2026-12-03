# AI 协作体系全局说明

你用自然语言说想做什么。AI 先问清需求、安排阶段、解释依据；每个阶段再查 Skill、核实工具、提出搭配，由你决定。
换对话或换 AI 时，用交接保留已确认的决定、证据和下一步。

> **先分清三层**：共用最小集在 `SHARED-CONTRACT.md`；各节点行为在各节点入口；项目事实在项目根 `AGENTS.md`。
> 本页只是资料库导览，不是规则权威，也不会被平台自动加载。

## 规则在哪（按“存在 / 进入会话 / 运行时强制”看）

| 规则层 | 正文路径 | 谁维护 | 存在 | 进入会话 | 运行时强制 |
|---|---|---|---|---|---|
| 四家共用最小集 | `C:\Users\29845\.ai-rules\SHARED-CONTRACT.md` | 四家共用，用户批准 | 是 | 否；各入口按路径引用，需实际读 | 否 |
| DSH 全局 | `C:\Users\29845\.dsh\AGENTS.md` | DSH | 是 | 是（`$DSH_HOME/AGENTS.md` 固定读取） | 否（提示层；沙箱/审批另计） |
| DSH 项目 | `E:\deepseek-harness\AGENTS.md` | DSH / 本项目 | 是 | 是（项目链；无 `.git` 时项目根=cwd） | 否 |
| DSH 规则层正文 | `E:\deepseek-harness\rules\DSH-NODE-RULE-LAYER-v1.0.md` | DSH | 是 | 否；入口声明后需实际读 | 否 |
| Claude 节点 | `C:\Users\29845\CLAUDE.md` | Claude | 是 | **否**（本机无 `~/.claude/CLAUDE.md`；仅在 `C:\Users\29845` 树下作为项目文件加载） | 否（硬拦截在 `permissions.deny`/hook） |
| Claude 细则 | `C:\Users\29845\.claude\prompt-rules.md` | Claude | 是 | 否；需 `@import` 或按路径读 | 否 |
| Codex 全局 | `C:\Users\29845\.codex\AGENTS.md` | Codex | 是 | 是（`$CODEX_HOME/AGENTS.md`） | 否（硬拦截在 sandbox/approval/hook） |
| Codex 项目 | `E:\deepseek-harness\AGENTS.md` | 本项目 | 是 | 是（仓库根→cwd，32 KiB 上限） | 否 |
| Grok 全局 | `C:\Users\29845\.grok\rules\00-*.md` | Grok | 是 | 是（`~/.grok/rules` 始终扫描） | 否（硬拦截在 `[permission]`/hook） |
| Grok 项目 | 项目根 `AGENTS.md` + `.grok/rules/` | 本项目 / Grok | 是/按项目 | 是 | 否 |
| 项目要求 | 项目根 `AGENTS.md`（模板见 `04-项目模板`） | 项目 owner | 是（模板） | 是（各节点项目链） | 否 |
| 桌面导览/教材 | `05-协作体系\` | 资料库维护者 | 是 | 否 | 否 |

> “进入会话”只说明平台会不会自动读；不说明模型一定遵守。“运行时强制”只说明有没有工具/权限/hook 真正拦截。

## 从哪里进

| 想做什么 | 入口 |
|---|---|
| 看四家共同规则 | `C:\Users\29845\.ai-rules\SHARED-CONTRACT.md`（**共用正文**） |
| 看各节点现行规则 | DSH `C:\Users\29845\.dsh\AGENTS.md`；Claude `C:\Users\29845\CLAUDE.md`；Codex `C:\Users\29845\.codex\AGENTS.md`；Grok `C:\Users\29845\.grok\rules\00-shared-contract.md` + `00-collab-rule-layer.md` |
| 给新项目定范围和验收 | `04-项目模板\AGENTS.md`，复制到项目根并按实际填写 |
| 接续一个项目 | 从项目工作区找并打开交接正文；新建交接用 `04-项目模板\HANDOFF.md` |
| 查 Skill 和搭配 | `02-Skill索引与清单\skill-index-cn-draft-20261127.md`（草案）；正式索引 `C:\Users\29845\.claude\skill-index-cn.md` |
| 看原始验收和变更 | `01-四节点基线与验收\AI四节点总表-v3.txt` 及 `01-四节点基线与验收\更新记录\` |
| 看协作方法的解释与模板 | `05-协作体系\`（教材/模板，不是权威正文） |

## 两个 Skill 怎么接力

1. **项目对话引子**先问清目标、范围、资源和验收。可按项目、阶段或需要深入讨论的方向开对话。接续时主动读交接正文，说明哪条决定影响下一步；读不到时点名要哪份文件或哪几段。
2. **中文 Skill 选择与协作**按本阶段目标查索引、实际读候选正文、核对依赖，再解释每一步为什么用、产出交给谁。索引里的常见路线按任务、工具和真实产出调整，适用规则和已确认决定随交接延续。

> 这一段是方法示例，不是硬规则；硬规则在共享契约 §8/§10 和各节点入口。

## 实际安装与验收状态

具体改动和各平台证据见 `02-Skill索引与清单\双Skill更新记录.md` 与 `01-四节点基线与验收\更新记录\`。

两个 Skill 的正文位于 `C:\Users\29845\.agents\skills\`。Codex 从这里发现；Claude Code 和 DSH 的对应技能目录通过 junction 指向同一份正文。

- **Codex**：已通过真实新会话的接续和选型验收。
- **Claude Code**：已接入，交互式新对话点名选择器的独立验收通过；「继续这个项目」综合验收仍未完整通过。
- **DSH**：两个 Skill 分别通过独立子会话功能验收；GUI 新标签页未验证。
- **Grok**：已引用共享契约，两个 Skill 的本机入口未见接入。
- **共享层**：正式中文索引和 `.cc-switch` 总仓仍待另行决定。

桌面资料库汇集查看和复制用的资料。实际运行以各节点的规则、可访问的项目交接和技能正文为准；后续验收更新留在 `01-四节点基线与验收`。