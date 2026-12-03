# AI 协作体系全局说明

现在可以直接用现有节点。说清任务、预期产物和范围即可。继续旧项目时，告诉 AI 项目和阶段，让它沿交接记录接手。需要增加一个客户端时，从新节点加入说明开始。

| 你要做什么 | 去哪里 |
| --- | --- |
| 平时怎么用各节点 | [四节点 AI 使用手册](03-使用手册/四节点AI使用手册.docx) |
| 看现行规则、配置和入口 | [资料库总览](00-总览/00-总入口.md) |
| 修改已接管的 Skill | [Skill 手动发布说明](30-Skill/20-发布/README.md) |
| 开新项目或继续旧项目 | [项目模板](04-项目模板/) · [项目登记](40-项目/00-登记/projects.yaml) · [交接登记](50-交接/00-登记/handoffs.yaml) |
| 加入新 AI | [新节点加入说明](00-总览/04-新节点加入说明.md) |
| 查找或记录经验 | [经验索引](60-经验/00-索引/EXPERIENCE-INDEX.md) |

## 现在已经接好的内容

- 共用规则正文在 [共享契约](10-规则/00-共用/SHARED-CONTRACT.md)。各节点继续从自己的入口读规则，项目要求写在项目里。
- 三个 Skill 已由资料库接管。以后在 `30-Skill/10-原件` 编辑完整的 `using-skills`、`project-conversation` 或 `skill-selection`，由 DeepSeek 按 [发布清单](30-Skill/00-索引/PUBLISH-MANIFEST-20261129.yaml) 发布到 `.agents/skills`。其他包沿用各自的维护位置和入口。
- 换 AI 或换对话时，在交接登记里选项目及阶段或任务，再打开正文和证据。接到回执后更新交接状态。
- 各节点的文件入口、会话加载情况和实际权限，分别以对应记录为准。待核实项见 [节点登记](00-总览/01-节点登记.yaml)。

## 两个 Skill 怎么接力

1. **项目对话引子**先问清目标、范围、资源和验收。可按项目、阶段或需要深入讨论的方向开对话。接续时主动读交接正文，说明哪条决定影响下一步；读不到时点名要哪份文件或哪几段。
2. **中文 Skill 选择与协作**按本阶段目标查索引、实际读候选正文、核对依赖，再解释每一步为什么用、产出交给谁。索引里的常见路线按任务、工具和真实产出调整，适用规则和已确认决定随交接延续。

> 这一段是方法示例，不是硬规则；硬规则在共享契约 §8/§10 和各节点入口。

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
| Grok 项目 | 项目根 `AGENTS.md` + `.grok/rules/` | 本项目 / Grok | 是/按项目 | 本机项目加载待核实 | 否 |
| 项目要求 | 项目根 `AGENTS.md`（模板见 `04-项目模板`） | 项目 owner | 是（模板） | 是（各节点项目链） | 否 |
| 桌面导览/教材 | `05-协作体系\` | 资料库维护者 | 是 | 否 | 否 |

> “进入会话”只说明平台会不会自动读；不说明模型一定遵守。“运行时强制”只说明有没有工具/权限/hook 真正拦截。
