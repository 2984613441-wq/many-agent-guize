# 可移植性清单（2026-11-22 实测）

> 数字是本次在本机观察到的，不是永久事实。接入前请自己复核。

## 1. 源资产

| 资产 | 路径 | 规模 | 可移植性 |
|---|---|---|---|
| 核心规则 | `C:\Users\29845\CLAUDE.md` | 5,596 B | 纯文本，100% 可读 |
| 提示词规则 | `.claude\prompt-rules.md` | 7,515 B | 纯文本 |
| 梯度协议 | `.claude\orchestration-protocol.md` | 14,942 B | 纯文本 |
| Skill 中文索引 | `.claude\skill-index-cn.md` | 12,613 B | 纯文本 |
| Skill 正文 | `.claude\skills\<name>\SKILL.md` | 135 个目录 / 约 296 MB | 按需读；正文可移植 |
| Agents | `.claude\agents\` | 86 个 | Grok 原生读；Codex 已有 86 个 TOML 对应 |
| 经验库 | `.claude\experiences\` | 含 `_INDEX.md` | 纯 markdown |
| 记忆 | `.claude\projects\C--Users-29845\memory\` | 20 个 md | 纯 markdown |
| 跨平台包 | `.ai-rules\` | 本目录 | 纯 markdown |

## 2. Skill 依赖扫描（124 个含 SKILL.md 的目录）

| 引用 | 数量 | 含义 |
|---|---|---|
| `Skill` 工具 | 1 | 需要替换为「读 SKILL.md 并照做」 |
| `TodoWrite` | 4 | 用平台清单替代 |
| `AskUserQuestion` | 4 | 用纯文本提问替代 |
| MCP | 13 | 只有目标平台配置了对应 MCP 才能用 |

结论：绝大多数 skill 是**纯文字流程**，可直接读；少数依赖 Claude 专属工具，按 `TOOL-MAP.md` 替换即可。

## 3. 平台原生发现现状（本机实测）

| 平台 | 指令文件 | 原生 skill 发现 | agents | 备注 |
|---|---|---|---|---|
| Codex | `~/.codex/AGENTS.md`（当前 0 B） | `~/.agents/skills`（169 个） | `~/.codex/agents`（86 个 TOML） | 与 `.claude/skills` 有漂移 |
| Grok Build | `~/.grok/` 全局 + `CLAUDE.md` 项目级 | 实测 224 个（含 `.claude/skills`） | `.claude/agents` 原生读 | 零配置兼容 Claude Code |
| DeepSeek | 无原生 CLI；走 Codex profile | 同 Codex | 同 Codex | 官方推荐 Codex 接入 |

### 两套 skill 的漂移（重要）

- `.claude\skills`：135 个；`.agents\skills`：169 个。
- 同名 105 个：其中 24 个 `.claude` 的 `SKILL.md` 更新，63 个 `.agents` 更新，12 个时间相同。
- **不要按名称或时间单向覆盖合并**，两边都可能丢了对方的更新。
- 本方案只给路径、按需读，不合并。

## 4. 已知旧绑定（需目标 Agent 自己处理）

| 文件 | 大小 | 问题 |
|---|---|---|
| `C:\Users\29845\AGENTS.md` | 1,509 B | 指向旧 `AI-KINGDOM-PORTABLE-CORE` 执行门，与 v2.0 有重叠/冲突 |
| `~/.grok\rules\00-ai-kingdom-grok.md` | 11,054 B | 超过 Grok 单文件 10,000 字符上限；引用不存在的 `.claude\constitution.md`、`.claude\experts\index.yaml` |
| `AI-KINGDOM-PORTABLE-CORE\00-ENTRY\GLOBAL-AGENT-BOOTSTRAP.md` | — | 旧体系入口，仍在磁盘上 |
| `AI-KINGDOM-PORTABLE-CORE\prompts\GLOBAL-AGENT-PROMPT.md` | — | 旧全局提示词 |
| `AI-KINGDOM-PORTABLE-CORE\adapters\grok\tool-mapping.yaml` | — | 旧工具映射 |

处理原则：**读 → 列冲突 → 以 v2.0 为准 → 移到 archive/备份 → 不删除**。

## 5. 明确不可移植 / 需重建的部分

- Claude Code 的 `settings.json` hooks（`UserPromptSubmit` / `Stop` / GateGuard）：运行时脚本，依赖 Claude Code 事件模型；Grok 兼容表未明确列出，Codex 更是另一套。
- `permissions.deny` 的 24 条硬拦截：只有目标平台自己有权限系统才生效。
- 依赖 `mcp__*` 的 skill：目标平台必须单独配置同名 MCP。
- Claude Code 的 `Skill` 自动触发：其他平台没有同款机制，只能靠描述匹配或用户点名。

这些要在报告里写成「未移植/需重建」，不要写成「已生效」。
