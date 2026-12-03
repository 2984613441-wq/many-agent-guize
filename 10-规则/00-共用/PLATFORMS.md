# 三家适配说明（2026-11-22 观察）

> 这些是**已知机制与已验证路径**，不是让你照抄的命令。
> 你必须在自己的环境里重新探查；平台版本会变。文档来源见文末。

---

## 0. 共同事实

- 唯一事实源：`C:\Users\29845\.claude\`
  - 核心规则：`CLAUDE.md`（5,596 B）
  - 提示词规则：`.claude\prompt-rules.md`（7,515 B）
  - 梯度协议：`.claude\orchestration-protocol.md`（14,942 B）
  - 中文 skill 索引：`.claude\skill-index-cn.md`（12,613 B）
  - skill 正文：`.claude\skills\<name>\SKILL.md`（135 个目录，约 296 MB）
  - agents：`.claude\agents\`（86 个）
  - 经验库：`.claude\experiences\`（含 `_INDEX.md`）
  - 记忆：`.claude\projects\C--Users-29845\memory\`（20 个 md）
- 跨平台入口（本目录）：`C:\Users\29845\.ai-rules\`
- 原则：**只给路径，不复制正文；一处更新，三家下次启动自动读到。**

---

## 1. ChatGPT / Codex

### 已知机制
- 全局指令：`~/.codex/AGENTS.md`（存在 `AGENTS.override.md` 时优先；只取第一个非空文件）。
- 项目指令：从仓库根到当前目录逐级读 `AGENTS.override.md` → `AGENTS.md` → 备用名。
- 合并上限：`project_doc_max_bytes`，默认 32 KiB，超出截断。
- 备用文件名：`project_doc_fallback_filenames = ["CLAUDE.md", "CLAUDE.local.md"]` 可让 Codex 在缺 AGENTS.md 时读 CLAUDE.md。
- skills 发现目录：`$HOME/.agents/skills`、仓库 `.agents/skills`、`/etc/codex/skills`，支持符号链接。
- skill 初始目录预算：默认 2% 上下文，未知名时 8,000 字符；`skills.max_context_tokens` 最高 10,000。
- 配置：`~/.codex/config.toml`。
- 分层 profile（0.134+）：`~/.codex/<profile>.config.toml`，用 `codex --profile <name>` 叠加在主配置之上。

### 建议写法
- `~/.codex/AGENTS.md`：入口 + 阅读顺序 + 3–5 条底线。保持 2–3KB，别把 40KB 核心文件全塞进去。
- 若希望 Codex 在任何仓库自动读 CLAUDE.md：在 `config.toml` 顶层加
  ```toml
  project_doc_max_bytes = 65536
  project_doc_fallback_filenames = ["CLAUDE.md", "CLAUDE.local.md"]
  skills.max_context_tokens = 10000
  ```
  **注意 TOML 表作用域：这些裸键必须放在第一个 `[table]` 之前，不能追加在文件末尾。**
- 已有 `~/.agents/skills`（169 个）与 `.claude\skills`（135 个）漂移，不要覆盖或合并；用路径按需读。

### 验证
```bash
codex --ask-for-approval never "Summarize the current instructions."
# 预期：复述 ~/.codex/AGENTS.md + 项目 AGENTS.md/CLAUDE.md 的内容
```
- 若读不到 `C:\Users\29845\.claude`：检查沙箱读权限；必要时用 `--add-dir` 或只读沙箱模式，并在报告中说明。

### 官方来源
- https://learn.chatgpt.com/docs/agent-configuration/agents-md
- https://learn.chatgpt.com/docs/build-skills
- https://learn.chatgpt.com/docs/config-file/config-advanced

---

## 2. DeepSeek

### 已知机制
- 本机（2026-11-22）**没有** `deepseek` 原生 CLI。
- DeepSeek 官方推荐的本地编码形态：**Codex CLI + DeepSeek 模型**。
  - provider：`base_url = "https://api.deepseek.com/"`
  - `wire_api = "responses"`
  - 可用模型：`deepseek-flash`（V4.1-Flash，1M 上下文）、`deepseek-v4-pro`
  - 鉴权：环境变量 `DEEPSEEK_API_KEY` 已存在；用 `env_key = "DEEPSEEK_API_KEY"`，不要写明文 token。
- 官方一键脚本会重写 `~/.codex/config.toml`；如果本机已有复杂配置（FrostFox、MCP、trusted projects），**不要跑一键脚本**，改用分层 profile。

### 建议写法
新建 `~/.codex/deepseek.config.toml`（顶层键，不要嵌套在 `[profiles.xxx]`）：
```toml
model = "deepseek-flash"
model_provider = "deepseek"
model_reasoning_effort = "high"

[model_providers.deepseek]
name = "DeepSeek"
base_url = "https://api.deepseek.com/"
wire_api = "responses"
env_key = "DEEPSEEK_API_KEY"
```
使用：
```bash
codex --profile deepseek
```
- 该 profile 会叠加在 `~/.codex/config.toml` 上，保留已有配置。
- 如果用户另有 DeepSeek 原生 CLI：先 `command -v` 和 `--help` 探查它的配置目录，再按它自己的格式接入；不要假设与 Codex 相同。

### 验证
```bash
codex exec --profile deepseek --ask-for-approval never "用一句话复述你加载到的规则入口和 skill 路径。"
```

### 官方来源
- https://api-docs.deepseek.com/quick_start/agent_integrations/codex/
- https://api.deepseek.com/models（需 `DEEPSEEK_API_KEY`）

---

## 3. Grok Build

### 已知机制
- **官方声明完全兼容 Claude Code，零配置**：
  - 自动读 `~/.claude/skills/`、`~/.claude/agents/`、`~/.claude/plugins/`、`~/.claude.json` MCP；
  - 项目规则读 `CLAUDE.md`、`Claude.md`、`CLAUDE.local.md`、`.claude/rules/`；
  - 权限回退读 `.claude/settings.json`、`.claude/settings.local.json`。
- 全局规则：`~/.grok/` 下按 `Agents.md` / `Claude.md` / `AGENT.md` / `AGENTS.md` 查找；也读 `~/.grok/rules/*.md`。
- **单文件上限 10,000 字符**，超出截断并警告。
- skills 发现：`./.grok/skills/`、`<repo>/.grok/skills/`、`~/.grok/skills/`、`~/.claude/skills/`，同名去重。
- 额外路径：`~/.grok/config.toml` 的 `[skills] paths = [...]`。
- 本机 2026-11-22 实测：`grok inspect` 发现 224 个 skill。

### 建议写法
- 首选：只在 `~/.grok/rules/` 放一个**精简**的 v2.0 指针（< 10,000 字符），内容 = 阅读顺序 + 路径 + 底线。
- 旧的 `~/.grok/rules/00-ai-kingdom-grok.md` 有 11,054 字符，已被截断，且引用了不存在的
  `.claude\constitution.md`、`.claude\experts\index.yaml`。冲突时以 v2.0 为准，旧文件移到 `~/.grok/rules/archive/`（不删除）。
- Grok 已自动读 `~/.claude/skills`，**不要**再把 135 个 skill 复制到 `.grok`。
- hooks 注意：官方兼容表列出了 skills/agents/plugins/MCP/project rules/permissions，**没有明确列 `settings.json` 的 UserPromptSubmit/Stop hooks**。不要假设它们会执行；如需要，用 Grok 自己的 `~/.grok/hooks/` 重新实现。

### 验证
```bash
cd C:\Users\29845
grok inspect
# 预期：Project Instructions 列出 CLAUDE.md 和新的 v2.0 规则文件；
#       Skills 数量包含 ~/.claude/skills 的内容；无截断警告。
```

### 官方来源
- https://docs.x.ai/build/features/project-rules
- https://docs.x.ai/build/features/skills-plugins-marketplaces
- 本机 `~/.grok/README.md` 的 "Claude Code Compatibility" 与 "Built-in Tools" 段

---

## 4. 更新协议（三家一致）

1. 规则只改 `C:\Users\29845\.claude\` 下的源文件。
2. 不在各平台留规则副本；平台差异写进本文件，不改核心规则。
3. 新增 skill：先落 `.claude\skills\`，再更新 `.claude\skill-index-cn.md`。
4. 每次变更后，各平台下次启动自动读到新版本；若平台有缓存，重启会话或用其 inspect 命令确认。

---

## 5. 不要做的事

- 不要把 `CLAUDE.md`、`prompt-rules.md`、`orchestration-protocol.md` 整份复制进 `AGENTS.md`，会超限且产生漂移。
- 不要合并 `.claude\skills` 与 `.agents\skills`；两边都有对方没有的更新。
- 不要在配置里写明文 API key。
- 不要为了「统一」关掉平台原生 skill/subagent/hook 能力。
