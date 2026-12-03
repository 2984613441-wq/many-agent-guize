# 双 Skill 更新记录

> **历史记录**：本文写于 2026-11-27/28，部分链接指向旧结构（`02-Skill索引与清单/`、`01-四节点基线与验收/更新记录/`）或库外路径，已失效属正常。正文按原样保留，不随结构变更回改。
>

汇总「项目对话引子」和「中文 Skill 选择与协作」的改动、接入状态与验收证据。以后两份 Skill 的定义、用法或接入状态有变化，在这里记摘要，平台详细记录继续各自维护。

## 2026-11-27 · 首版和流程调整

- **项目对话引子**（project-conversation）：从自然对话问清需求，按项目、阶段和方向组织讨论，帮助用户理解每一步的理由、资源和判断依据。
- **中文 Skill 选择与协作**（skill-selection）：按阶段交付物查索引，读候选正文、核对依赖，说明 Skill 的区别和交接方式，由用户选定搭配。后续补上动态选型：按实际任务、平台、工具、版本和上一步真实产出调整，沿用适用规则、授权和验收要求。
- **两份共同更新**：主动找并实际打开交接正文；接手回报读了哪份、哪条决定影响当前步骤；无法访问时，点名用户应提供哪份文件或哪几段。相应做法进入 [Codex 全局规则 v1.5 的更新记录](../01-四节点基线与验收/更新记录/2026-11-27-Codex-交接文件读取.md)。

## 2026-11-28 · 接入与验收

| 入口 | 当前结果 | 证据 |
| --- | --- | --- |
| Codex | 已从共享主库发现两份 Skill，选择器安装版乱码已修复。真实新会话完成交接、选型和工具变化验收；交接缺失的隔离测试也通过。 | [修复与会话记录](../../../Documents/Codex/2026-11-27/codex-skill-codex-c-users-29845/outputs/session-evidence.txt)、[主要场景回复](../../../Documents/Codex/2026-11-27/codex-skill-codex-c-users-29845/outputs/04-reply.md)、[缺失交接场景回复](../../../Documents/Codex/2026-11-27/codex-skill-codex-c-users-29845/outputs/06-reply.md) |
| Claude Code | 两个 Skill 已用 junction 接入。交互式新对话点名选择器的独立验收通过，记录含打开索引、候选正文和依赖的工具证据。只说「继续这个项目」的综合验收仍未完整通过。 | [Claude Code 详细记录，第八节](../01-四节点基线与验收/更新记录/2026-11-28-ClaudeCode-双Skill接入验收.md) |
| DSH 本机 | 两个 Skill 已用 junction 接入，分别在独立子会话通过功能验收。GUI 新标签页未验证，headless 因缺凭据未通过。 | [DSH 详细记录](../01-四节点基线与验收/更新记录/2026-11-28-DSH本机-双Skill接入验收.md) |
| Grok | 本机对应入口未见接入，实际运行待验证。 | [四节点基线与验收](../01-四节点基线与验收/) |

## 实际文件入口

- [项目对话引子正文](../../../.agents/skills/project-conversation/SKILL.md)及[交接场景](../../../.agents/skills/project-conversation/references/scenarios.md)。
- [中文 Skill 选择与协作正文](../../../.agents/skills/skill-selection/SKILL.md)及[图书馆整理口径](../../../.agents/skills/skill-selection/references/library.md)。
- [中文索引草案](skill-index-cn-draft-20261127.md)仍用于试点。正式中文索引和 .cc-switch 总仓待单独裁决。
