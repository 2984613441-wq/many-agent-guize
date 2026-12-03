# 工具名映射（跨平台）

> 目标不是「名字一样」，而是「能力等价」。
> 你平台的工具名可能与下表不同；以你实际可用的工具为准。
> 没有等价能力时，明确说「本平台做不到」，不要假装调用。

| 能力 | Claude Code | Codex / ChatGPT | Grok Build | 处理方式 |
|---|---|---|---|---|
| 读文件 | `Read` | `shell` / `read_file` | `read_file` | 读绝对路径，分段读大文件 |
| 写文件 | `Write` | `apply_patch` / `shell` | `search_replace` / `write` | 覆盖前备份 |
| 精确编辑 | `Edit` | `apply_patch` | `search_replace` | 小步修改，改完验证 |
| 执行命令 | `Bash` | `shell` / `exec_command` | `bash` | 同能力；注意平台 shell 差异 |
| 搜索文件内容 | `Grep` | `shell` + `rg` / `grep_search` | `grep_search` | 优先 ripgrep |
| 列出文件 | `Glob` | `shell` + `ls` | `list_dir` | 用绝对路径 |
| 加载 Skill | `Skill` 工具 | `$skill` / `/skills` 或直接读 `SKILL.md` | `/<skill-name>` 或直接读 `SKILL.md` | **直接读 `SKILL.md` 并照做** 是通用兜底 |
| 待办清单 | `TodoWrite` | `update_plan` / 自建清单 | 自建清单 | 在回复里维护编号清单 |
| 向用户提问 | `AskUserQuestion` | 纯文本提问 | 纯文本提问 | 一次问清，别猜 |
| 子 Agent | `Task` / Agent | subagents / `~/.codex/agents` | subagents / `~/.claude/agents` | 独立任务才派，别为派而派 |
| 联网搜索 | `WebSearch` / `WebFetch` | `web_search` / `web_fetch` | `web_search` / `web_fetch` | 先搜再动手 |
| MCP 工具 | `mcp__*` | `mcp_servers` 配置 | `~/.claude.json` / `config.toml` | 只有配置了才能用，先探查 |

## Skill 加载的通用写法

1. 读 `C:\Users\29845\.claude\skill-index-cn.md`，按场景找候选。
2. 读 `C:\Users\29845\.claude\skills\<name>\SKILL.md`。
3. 按 `SKILL.md` 的步骤执行；其中提到的 `Skill` / `TodoWrite` / `AskUserQuestion` 等，按上表替换成本平台等价能力。
4. `SKILL.md` 里引用的脚本/资源，按其中的相对路径解析到该 skill 目录。
5. 用户点名的 skill 必须加载；不要用「我记得这个 skill」代替读原文。

## 注意

- Claude Code 的 hooks（`UserPromptSubmit` / `Stop` / GateGuard）是**运行时强制**，不是提示词。
  其他平台不保证继承；不要因为「写了规则」就声称「已强制」。
- 平台原生 skill 发现与你手工按路径读可以并存；优先用原生发现，失败再按路径读。
