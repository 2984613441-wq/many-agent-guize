# MCP 是什么，我们装了哪些

> 最后更新：2026-12-06

## 一、一句话

**MCP（Model Context Protocol）是给 AI 接外部工具的通用插座。**

AI 本身只会说话。要让它查你的笔记、跑 MATLAB、检索技能库，就得给它工具。每家 AI 原来各写一套，MCP 把这件事标准化了：**服务端提供一批工具，客户端（AI）连上去就能用**，换 AI 不用重写。

用一个类比：

```
MCP 服务端 = 工具箱，摆在那里，谁都能接
AI 客户端  = 拿着工具箱的人
工具（tool）= 箱子里的每一件，有名字、有参数、有说明
```

## 二、和钩子（guardrails）不是一回事

这两套东西经常被混为一谈，但它们管的事完全不同：

| | MCP | 钩子（PreToolUse / pre-execute） |
|---|---|---|
| 是什么 | 给 AI 增加能力 | 拦 AI 的动作 |
| 谁决定用不用 | **AI 自己**，可以不用 | **强制**，绕不过 |
| 能不能绕过 | 能（不调用就完了） | 不能（宿主在执行前必然问一遍） |
| 适合什么 | 查询、建议、计算、检索 | 禁止、审批、审计 |
| 我们用它做什么 | 查技能库、读笔记、跑 MATLAB | 禁止推送、禁止删数据、禁止改规则 |

**结论**：需要 AI"主动想起来用"的放 MCP；需要"必须发生"的放钩子。所以：

```
选 skill、查技能库  →  MCP（工具层）
监督 AI 守规则      →  钩子（执行层）
```

## 三、本机装了哪些 MCP

### 1. `capability-broker`（自建，最重要）

- 服务端：`E:\deepseek-harness\skill-library\broker\server.py`（stdio，纯 Python，零第三方依赖，只读）
- 干什么：查本地 284 个 skill、18 个能力圈
- 注册位置：

| 节点 | 注册文件 | 名字 |
|---|---|---|
| DSH | `C:\Users\29845\.dsh\cordis.patch.yml` | `capability-broker` |
| Claude | `C:\Users\29845\.claude.json` | `skill-broker` |
| Codex | `C:\Users\29845\.codex\config.toml` | `skill_broker` |
| Grok | `C:\Users\29845\.grok\config.toml` | `skill_broker` |

**同一个服务，四个节点起了两个名字**（`capability-broker` / `skill-broker`），功能完全一样，只是历史原因。

七个工具：

| 工具 | 什么时候用 | 返回什么 |
|---|---|---|
| `advise` | 「一般这种任务怎么处理」 | 该能力圈的 runbook：步骤 + 每步用哪个 skill + 完成判据 + 常见坑 |
| `pick_skill` | 「这一步具体选哪个」 | ≤3 个候选 + 命中证据 + 为什么不是隔壁 |
| `search_capability` | 知道关键词，找 skill | 排序结果 + 圈归属 + 命中原因 |
| `check_overlap` | 装新 skill 前查重 | DUPLICATE / OVERLAP / NEW / BROKEN / UNKNOWN |
| `plan_task` | 把目标拆成步骤 | 圈 → skill → 步骤，附交接字段 |
| `load_skill` | 启用归档的 skill | 移回 `.agents/skills` 并建 junction（**唯一会写盘的工具**） |
| `registry_status` | 体检 | 已装数、坏件、漂移、候选数、圈覆盖 |

### 2. `connectors`（自建）

- 服务端：`E:\deepseek-harness\connectors\oss\dsh-connectors\mcp\server.mjs`
- 干什么：Obsidian 笔记读写、MATLAB 跑脚本、Office 文档读写、PDF 转换
- 只在 DSH 注册

### 3. `rea`（第三方）

- 逆向工程工具集（几百个工具：反编译、抓包、浏览器观察、固件分析）
- DSH / Codex / Grok 都注册了
- 与本资料库无关，只是同机共存

## 四、怎么确认它在跑

### 在 DSH 里

重启 DSH（或新开会话）后，工具列表里应出现 `mcp__capability-broker__*`。

当前会话看不到新工具是正常现象：**MCP 子进程是常驻的**，改完 `server.py` 要重启才加载。

### 直接问它

```
有没有 skill 能帮我做 PPT？
```

期望它调用 `pick_skill` 或 `search_capability`，而不是凭印象回答。

### 查进程

```powershell
Get-CimInstance Win32_Process -Filter "Name='python.exe'" |
  Where-Object { $_.CommandLine -match 'server\.py' } |
  Select-Object ProcessId, CommandLine
```

### 排错顺序

1. 工具列表里有没有这 7 个？没有 → 注册没生效或子进程没起
2. 有工具但调用报错 → 看 stderr（服务端所有诊断写 stderr，不写 stdout，免得污染协议）
3. 返回空结果 → 先跑 `registry_status`，确认 registry 本身有数据

## 五、为什么它必须是只读的

除了 `load_skill`，全部只读。理由是：

- MCP 工具**会被 AI 主动调用**，如果它能写文件，就等于给 AI 开了一个绕过钩子的后门
- 真正的写操作（改策略、装钩子、提交）走人工受信入口（`apply-*.ps1`），不走 MCP

这条边界是刻意的：**能力层放开，执行层收紧。**

## 六、已知限制

1. **没有语义检索**：本机没装 Ollama / sentence-transformers，只有 numpy。当前是「触发短语 + 词面重合」的词法方案，不是 embedding。
2. **只覆盖本机**：不联网，不查远程仓库。
3. **`advise` 依赖 `playbooks.json`**：18 个环各一份 runbook，72 步，是我按实际踩坑手写的；新增能力圈不会自动有 runbook。
4. **四个节点不是同一个进程**：各自 spawn 一个 `server.py`，改代码要各自重启。
