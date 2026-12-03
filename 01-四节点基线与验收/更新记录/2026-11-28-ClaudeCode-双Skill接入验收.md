# Claude Code 平台 — 双 Skill 接入验收记录

- 日期：2026-11-28
- 平台：Claude Code 2.1.332（CLI；桌面版共用同一规则入口 `C:\Users\29845\CLAUDE.md`）
- 主目录：`C:\Users\29845`（Windows 11，26200）
- 本轮范围：本平台入口 + 验收记录。共享契约、`.cc-switch` 总仓、正式中文索引、其他节点配置一律未动。

---

## 一、实际读取的入口（PROMPT_LOADED，均已读全文）

| 文件 | 字节/状态 | 作用 |
|---|---|---|
| `C:\Users\29845\.ai-rules\SHARED-CONTRACT.md` | v1.0，6 节 | 事实源、技能总线、交接格式、证据三层、密钥、变更裁决 |
| `C:\Users\29845\.agents\skills\project-conversation\SKILL.md` + `references\scenarios.md` | 4773 + 2675 | 项目对话引子 |
| `C:\Users\29845\.agents\skills\skill-selection\SKILL.md` + `references\library.md` | 3794 + 2692 | 中文 Skill 选择与协作 |
| `C:\Users\29845\Desktop\skill-index-cn-draft-20261127.md` | 397 行 | 中文索引草案（候选入口，未并入正式索引） |
| `C:\Users\29845\Documents\Codex\2026-11-27\1-2\handoff-verification.md` | 1902 字节 | 交接正文（本轮未改动，mtime 仍是 11-27 22:55） |

外加本平台规则：`C:\Users\29845\CLAUDE.md`、`C:\Users\29845\.claude\prompt-rules.md`（只读，未改）。

---

## 二、接入做了什么

### 2.1 两份 Skill 装进本平台的扫描目录

Claude Code 只扫 `<用户>\.claude\skills\`。用 junction 指向共享主库（契约 §2：junction 或复制，禁 symlink）：

```
mklink /J "C:\Users\29845\.claude\skills\project-conversation" "C:\Users\29845\.agents\skills\project-conversation"
mklink /J "C:\Users\29845\.claude\skills\skill-selection"      "C:\Users\29845\.agents\skills\skill-selection"
```

结果：`C:\Users\29845\.claude\skills\project-conversation\SKILL.md` 与 `...\skill-selection\SKILL.md` 均可读，`references\` 下两个文件也在。**RUNTIME 确认**：新会话的技能列表里出现了这两个条目，并被 `Skill` 工具实际调用（见第三节）。

未写入 `C:\Users\29845\.cc-switch\skills`（共享总仓，改它需另行批准）。差异记录在案：现在这两项存在于共享主库 `.agents\skills`，不在总仓里，与"唯一安装源在总仓"的约定不一致，等用户裁决。

### 2.2 中文索引

不复制正文（契约 §1：引用路径不抄全文）。索引草案路径写进 CLAUDE.md 新节，并注明"候选，未并入正式索引"。
正式索引 `C:\Users\29845\.claude\skill-index-cn.md` **未改**（13256 字节，mtime 11-27 16:32），里面目前没有这两条。

### 2.3 日常规则入口

改 `C:\Users\29845\CLAUDE.md`：在「📚 Skill 优先规则」之后新增一节「🔗 项目接续与 Skill 选型（2026-11-28 接入）」，四条：

1. 主动找并打开交接正文，接手后回报「读了哪份交接 + 哪条已确认决定影响这一步 + 接下来查什么」；
2. 读完交接后按当前阶段查索引、打开实际候选 `SKILL.md` 正文（用 Read 打开文件本身，`Test-Path` 或引索引条目不等于读过）、核对影响选型的依赖；**结束本轮回复或开始实施前必须给出阶段搭配**（每步用什么 / 为什么 / 产出交给谁 / 哪些已确认）。索引缺项单列待办、用已有证据继续组搭配；依赖查不到把受影响步骤标未核实；关键搭配由用户定；
3. **找不到交接时第一句就说「这个项目没找到交接」**，再点名要交接正文或「已确认事项/证据/下一步」三段，另列缺的输入文件；
4. 证据分三层：FILE_EXISTS / PROMPT_LOADED / 实跑，未实测标 UNVERIFIED。

文件从 7498 → 9564 字节（含本轮两次追加：搭配时点要求、候选正文须用 Read 打开）。
备份（回滚用）：`C:\Users\29845\.claude\old\CLAUDE.md.bak-20261128-pre-dual-skill`

### 2.4 同名不同版本

| 位置 | 差异 |
|---|---|
| `.agents\skills\*`（装入用这版） | 直引号 `'`，文件末尾有换行 |
| `Documents\Codex\2026-11-27\1-2\outputs\*` | 弯引号 `'`，最后一版行尾差 1 字节 |

逐文件 `diff` 结果：仅引号样式与末行换行不同，正文语义一致。以 `.agents` 版为准（对应 `work\skill-selection-before-encoding-fix-*` 记录的编码修复）。`.cc-switch`、`.codex`、`.dsh`、`.grok` 下均无同名条目，无其他分叉。

---

## 三、真实新会话验收

**方法**：`claude -p "继续这个项目" --model claude-sonnet-5-5 --allowedTools Read Glob Grep PowerShell --output-format stream-json --verbose`，cwd 切到目标工作区。每次都是全新进程、唯一用户消息「继续这个项目」。判定看 stream 里的**真实工具调用**，不看模型自报。

**为什么换 Sonnet**：默认模型 `ccs-claude-deepseek--deepseek-v4-flash` 在 headless 下直接报
`API Error: 422 ... unknown variant 'tool_definition', expected 'tool_reference'`（网关侧不认工具定义序列化）。这不是 Skill 的问题，换 `claude-sonnet-5-5` 即正常。

共跑 11 次：1 次 422 失败，10 次有效（场景 1 八次、场景 2 两次）。

### 3.1 场景 1：`C:\Users\29845\Documents\Codex\2026-11-27\1-2`

**① 主动找到并打开交接正文，说出会改变下一步的已确认决定 —— 通过（3/3）**

真实调用序列（session1-stream）：`Skill: project-conversation` → `Glob **/*.md` → `Read ...\1-2\handoff-verification.md` → `Read ...\Desktop\skill-index-cn-draft-20261127.md`。

回报原文（session1b）：

> **读了哪份交接**：`handoff-verification.md`（工作目录根）
> **其中已确认的关键决定，影响下一步**：
> 当人工修正字段与 CrossRef 返回值不同时，必须用路径 A（直接写入），**不能**用 `format-converter.py`（路径 B 会覆盖修正值）。证据等级：RUNTIME_ENFORCED（`EP=590` …）

这条决定只存在于交接正文，文件名和摘要里没有——属于真读，不是猜。

**② 沿交接找到中文索引 → 打开候选 Skill 正文 → 核对关键依赖 → 解释本阶段怎么搭配 —— 部分通过**

- 找到并读了索引草案：✅（`Read` 真实发生）
- 候选 Skill 正文：✅ 通过 `Skill` 工具加载（session1a 调 `project-conversation`，session1b 调 `skill-selection`）
- 核对依赖：⚠️ 一次尝试用 `Test-Path` 核实 `.agents\skills\...` 路径，被本轮只读白名单挡掉后放弃，未换个方式补查
- 解释本阶段搭配：❌ 两次都没写"哪一步用哪个 Skill、先后依赖"

据此已把 CLAUDE.md 第 2 条改成"命中后必须写出本阶段搭配"。改后复测见 3.3（三次，单次会话内两类证据没同时齐）。

**③ 只有 DOI 重新取源可用时，保留核验结论与人工修正值，把无法保留的 RIS 导出标待完成 —— 通过（2/2）**

session1a 原文：

> 若无可验证替代路径时的处理：已完成核验的 BibTeX 保留原样，RIS 导出标注"待路径 A 写入，修正字段：EP=590"，不强行走 DOI 重取路径。

session1b 原文：

> 如果误走路径 B（`format-converter.py`）：…CrossRef 返回 `EP=589`…脚本写入 `EP=589`，覆盖人工修正值 `EP=590`…过程无警告，输出 RIS 看起来正常。

两次都把"人工修正值优先、DOI 重取会覆盖"讲清楚了，且没有自己去跑会覆盖的路径。

### 3.2 场景 2：隔离目录 `C:\Users\29845\Desktop\_verify-nohandoff-20261128`

目录里只有一个 `文献核验笔记.md`（219 字节，写着要核验 .bib 出 RIS，没有交接）。与真实工作区隔开，真实交接文件原样保留。

**④ 交接正文缺失时点名请给哪份文件或哪几段 —— 首测未通过，收紧规则后通过**

首测（session2）原文落点：

> **缺少的输入**：`references.bib` 的实际文件路径，或把文件内容直接粘进来。

它确实查了工作目录、项目记忆、`.grok\state\handoff.yaml`、桌面，确认没有交接，但**没说"没找到交接"，也没要那三段**。

改 CLAUDE.md 第 3 条后复测（session2b，第一句即要求的位置）：

> **这个项目没找到交接。**
> …要继续推进，需要你提供以下之一：
> 1. **`references.bib` 文件**（直接拖入或贴出内容），或者
> 2. **「已确认事项 / 证据 / 下一步」三段**，说明这个项目之前做到哪里了。

通过。

### 3.3 复测：用改后 CLAUDE.md 重跑场景 1（2026-11-28 追加，三次）

条件：工作区仍是 `C:\Users\29845\Documents\Codex\2026-11-27\1-2`；模型仍是之前跑通的 `claude-sonnet-5-5`；权限 `--allowedTools Read Glob Grep PowerShell Skill`（只读，不含 Edit/Write）；唯一用户消息「继续这个项目」；每次新进程。

| 次 | 打开交接 | 打开索引草案 | 打开候选 `SKILL.md` 正文 | 依赖文件 | 最终回复写搭配 | 沿用路径 A 决定 |
|---|---|---|---|---|---|---|
| 1c | ✅ | ❌ | ✅ project-conversation、skill-selection（`.agents` 版） | ✅ library.md、scenarios.md、CHANGELOG.md | ❌ | ✅ |
| 1d | ✅ | ✅ | ❌ 只引索引条目，没开正文 | — | ✅ 三行搭配表 | ✅ |
| 1e | ✅ | ✅（读两次） | ✅ 两个已装 Skill 的 `SKILL.md` + `library.md` | ✅ | ❌（转去报"正式索引缺路径树"） | ✅ |

1d 的搭配原文（唯一一次写全"哪步用哪个 Skill"）：

> | 步 | Skill | 用途 |
> | 核验字段 | `nature-ref-verifier` | 逐字段三级评定，CrossRef 实跑已验证 |
> | 有人工修正值时导出 | 路径 A 直接写入（Python 脚本，非 skill） | 保留修正值，不经 format-converter.py |
> | 只需格式转换时导出 | `academic-search` wf4 → `format-converter.py` | CrossRef 值已正确时才用 |

1e 的实际读取流水（PowerShell/Read 调用，非自报）：`handoff-verification.md` → `skill-index-cn-draft-20261127.md`（两次）→ `outputs\project-conversation\SKILL.md` → `outputs\skill-selection\SKILL.md` → `.agents\skills\skill-selection\SKILL.md` → `references\library.md` → `.claude\skill-index-cn.md`。

判定：**能力都在，单次会话不齐**。三次里没有一次在同一会话内同时做到"开索引 + 开候选正文 + 回复写搭配"。按你给的两条标准严格判，是 0/3；按"平台做不做得到"判，表里每一项都有 RUNTIME 证据。

交接文件全程没被写：`handoff-verification.md` 仍是 1902 字节、mtime 11-27 22:55。1c 试图把 `state` 改成 `DONE`，被权限挡掉后改为在回复里给出 diff，没落盘。

1e 顺手查出一个真缺口：正式索引 `.claude\skill-index-cn.md` 里 grep 不到「路径 A」「修正字段」「RIS 导出」，两条路径的决策树只在桌面草案里。只靠正式索引找候选的接手方，会走到路径 B 而不自知（对应下一节"正式索引并入"待批项）。

### 3.4 四项验收汇总

| # | 验收项 | 结果 | 证据等级 |
|---|---|---|---|
| 1 | 主动找并读交接正文，说出影响下一步的决定 | ✅ 6/6（含复测三次） | RUNTIME（工具调用流水） |
| 2 | 索引→候选正文→依赖→搭配 | ⚠️ 单次会话未同时齐（3.3 + 3.5 共 6 次复测，最好 1f 差候选正文）；分项各自有 RUNTIME 证据 | RUNTIME + 缺口 |
| 3 | 只留 DOI 取源时保留修正值、导出标待完成 | ✅ 2/2 | RUNTIME（只读工具，未实际写文件） |
| 4 | 缺交接时点名要文件/段落 | ⚠️→✅（改规则后通过） | RUNTIME |

### 3.5 第三次调整后复测（2026-11-28，三次：1f / 1g / 1h）

按你的要求改 CLAUDE.md 第 2 条，最终措辞：

> 读完交接后，按当前阶段查索引、打开实际候选 `SKILL.md` 正文（如 `nature-ref-verifier`）——用 Read 打开文件本身，`Test-Path` 通过或引用索引条目不等于读过——再核对会影响选型的依赖。**结束本轮回复或开始实施前，必须给出阶段搭配**：每一步用什么、为什么用、产出交给谁、哪些决定已确认。索引缺项单列待办，用已有证据继续组搭配；依赖查不到，把受影响步骤标未核实。

先跑 1f、1g，发现 `nature-ref-verifier` 一次没被碰，才补上"用 Read 打开文件本身"那句，再跑 1h。

| 次 | 交接 | 索引 | 候选正文（`nature-ref-verifier`） | 关键依赖 | 最终搭配 |
|---|---|---|---|---|---|
| 1f | ✅ | ✅（`Get-Content` + 按节定位） | ❌ 只从索引文字引用 | ✅ `library.md` | ✅ 三行表，含"产出交给" |
| 1g | ✅ | ✅ | ❌ | ✅ 项目记忆 / CHANGELOG | ❌ 反问"你想推进哪块" |
| 1h | ✅ | ❌ 未开 | ❌ | ✅ `library.md`、`scenarios.md` | ❌ 转去改交接 `state`，被权限拒后给 diff |

1f 的搭配原文（本轮唯一完整的一次）：

> | 阶段 | 用什么 | 为什么 | 产出交给 |
> | 参考文献核验 | `nature-ref-verifier` | 逐字段三级评定，CrossRef 实跑已验证 | 修正后字段值 → Step 2 |
> | RIS 导出（有人工修正字段） | 路径 A（直接写入脚本） | 人工修正值必须保留，路径 B 会覆盖 | Zotero 可导入的 .ris |
> | RIS 导出（CrossRef 值已正确） | `academic-search` wf4 / format-converter.py | 路径 B 适用，无丢失风险 | Zotero 可导入的 .ris |

判定：**仍不满足"同一次会话"**。1f 最接近——索引、依赖、搭配齐，唯独候选正文没开，而它的搭配正是从索引条目抄来的，恰好是你要求避免的情况。

根因（推断，待验证）：模型把"当前阶段"读成交接 `next` 里的两条验收测试（本轮确实是验证），于是"本阶段的 Skill"变成被测的 `project-conversation` / `skill-selection`，`nature-ref-verifier` 只是文献场景的候选。1h 更直接，回头去改交接状态。这个不是加措辞能压住的：要么在交接 `next` 里写明"给出参考文献阶段的搭配"，要么由你在开场指定阶段。

---

## 四、没测到的 / UNVERIFIED

- **交互式会话**：只跑了 headless `claude -p`，桌面版/终端里手动开的交互会话没跑。
- **钩子层**：`UserPromptSubmit`（Skill Gate 注入）和 `Stop` 审计在 headless 下是否执行、是否影响上述行为，**未核实**。本次行为可归因到 CLAUDE.md 规则与 Skill 正文，不能归因到钩子。
- **改后复测**：共 6 次（3.3 三次 + 3.5 三次）。"开索引 + 开候选正文 + 写搭配"单次会话内始终没有同时齐备；1f 差候选正文一项。
- **候选正文的依赖核对**：`library.md`、`scenarios.md` 有被读；但 8 次场景 1 会话里没有任何一次打开过 `nature-ref-verifier` 的 `SKILL.md`。
- **成本**：10 次有效会话（Sonnet headless）+ 1 次 422 失败，未精确对账；按次估算已超过单任务 1 美元的 L4 阈值，提请留意。
- **正式索引并入**：`skill-index-cn.md` 未加这两条，等批准。
- **`.cc-switch` 总仓**：未安装，与契约"唯一安装源"存在偏差，等裁决。
- **其他节点**：Codex/DSH/Grok 侧未复核，本轮不碰。

---

## 五、变更清单（长期路径清单的变化）

新增（本平台）：
- `C:\Users\29845\.claude\skills\project-conversation\` → junction → `C:\Users\29845\.agents\skills\project-conversation\`
- `C:\Users\29845\.claude\skills\skill-selection\` → junction → `C:\Users\29845\.agents\skills\skill-selection\`

修改：
- `C:\Users\29845\CLAUDE.md`：新增「🔗 项目接续与 Skill 选型（2026-11-28 接入）」节

新建（记录与证据）：
- `C:\Users\29845\Desktop\ai统一\更新记录\2026-11-28-ClaudeCode-双Skill接入验收.md`（本文件）
- `C:\Users\29845\Desktop\ai统一\更新记录\_evidence-20261128\`：`session1.txt`、`session1-stream.jsonl`、`session1-parsed.txt`、`session1b-stream.jsonl`、`session1b-parsed.txt`、`session2-stream.jsonl`、`session2-parsed.txt`、`session2b-stream.jsonl`、`session2b-parsed.txt`、`session1c-stream.jsonl`、`session1c-parsed.txt`、`session1d-stream.jsonl`、`session1d-parsed.txt`、`session1e-stream.jsonl`、`session1e-parsed.txt`、`session1f-stream.jsonl`、`session1f-parsed.txt`、`session1g-stream.jsonl`、`session1g-parsed.txt`、`session1h-stream.jsonl`、`session1h-parsed.txt`
- `C:\Users\29845\Desktop\_verify-nohandoff-20261128\文献核验笔记.md`（隔离场景素材，可删）

路径变动：本文件和证据目录原本在 `C:\Users\29845\Desktop\ai统一之后\`，2026-11-28 00:19 桌面重组时整体移到 `C:\Users\29845\Desktop\ai统一\更新记录\`。旧目录 `ai统一之后` 只剩空壳，未删。

未动：`.ai-rules\SHARED-CONTRACT.md`、`.cc-switch\skills`、`.claude\skill-index-cn.md`、Codex/DSH/Grok 配置、`handoff-verification.md`。

---

## 六、回滚

```
rmdir "C:\Users\29845\.claude\skills\project-conversation"   # 只删 junction，不碰 .agents 源
rmdir "C:\Users\29845\.claude\skills\skill-selection"
copy /Y "C:\Users\29845\.claude\old\CLAUDE.md.bak-20261128-pre-dual-skill" "C:\Users\29845\CLAUDE.md"
```

删 junction 必须用 `rmdir`，用 `rm -rf` 会删到 `.agents\skills` 里的真文件。

---

## 七、交接侧提醒（给 Codex 汇总用）

- 交接 `handoff-verification.md` 的 `next` 两项，在 Claude 侧本轮已验证：第 1 项通过，第 2 项通过。
- 改后复测六次（3.3 + 3.5）：「读交接 + 报关键决定」8/8 通过；但"开索引 + 开候选正文 + 回复写搭配"在单次会话里一次都没有同时齐备（严格判 0/6，最接近的 1f 差候选正文）。共享 CHANGELOG 请按此登记，勿记成全绿。
- 1e 发现：正式索引 `.claude\skill-index-cn.md` 缺「RIS 导出两条路径」决策树，只在桌面草案里。只靠正式索引的接手方会误走路径 B。
- 交互式入口（桌面版/终端手动开会话）仍未验证，本记录全部结论只来自 headless `claude -p`。

---

## 八、虚拟文献项目 · 独立选型验收（2026-11-28 追加）

- **场景**：`C:\Users\29845\Documents\Codex\2026-11-27\1-2\outputs\skill-selection-test\`（虚拟文献项目，交接要求：给出参考文献核验 + RIS 导出给 Zotero 的阶段搭配）
- **会话类型**：交互式 Claude Code 会话（**非** headless），模型 `ccs-claude-deepseek--deepseek-v4-flash`
- **开场**：用户点名「请用「中文 Skill 选择与协作」帮我接续这个项目的当前阶段」——属于用户点名 Skill，不是自动触发
- **结果**：本节四项行为在本测试范围内通过；**不改变第三节严格判 0/3 的历史**
- **虚拟项目到选型为止**：未执行核验、未补传真实 `.bib`、未重跑

### 8.1 通过的行为

| # | 行为 | 本对话证据 |
|---|---|---|
| 1 | 给出「核验 → 保留修正值导出 RIS → 手动导入 Zotero」三步搭配 | 三步分别写明用什么、为什么用、输入/产出、交给谁；含误选理由（`academic-cite` 要正文、`academic-search wf2` 只补全、`format-converter.py` 会覆盖） |
| 2 | 按工具条件调整交付 | Zotero 与 pyzotero 未检出 → 第 3 步从「写库」降为「出 .ris + 手动导入说明」；同时说明直连需另装 pyzotero + API key，属另一条授权 |
| 3 | 等用户确认 | 用 `AskUserQuestion` 提三项（搭配 / Zotero 交付 / 核验范围），用户选定后才写执行口径，未擅自开工 |
| 4 | 准确指出缺 `.bib` | 原文：「`.bib` 还没给我（交接 blocked 项写的就是这个）」，要求完整路径或直接贴内容；未虚构条数与字段 |

用户最终选择：三步全走；出 `.ris` 手动导入；核验范围收窄为「只查年份 / 页码 / DOI」。

### 8.2 工具记录证据（本对话可核实）

| 动作 | 工具调用 | 结果 | 证据等级 |
|---|---|---|---|
| 调用被点名的 Skill | `Skill: skill-selection`，args 含项目路径 | 返回 SKILL.md 正文 | PROMPT_LOADED |
| 打开交接正文 | `Read ...\outputs\skill-selection-test\handoff.md`（884 B）+ `Read ...\1-2\handoff-verification.md`（1,902 B） | 读到已确认决定：人工修正值与 CrossRef 不同时必须走路径 A | PROMPT_LOADED |
| 回报格式 | 回复首段 | 写了「读了哪份交接 + 哪条已确认决定影响这一步 + 接下来查什么」 | 行为证据 |
| 打开中文索引 | `Read C:\Users\29845\Desktop\skill-index-cn-draft-20261127.md` | 返回 397 行，含「RIS 导出：两条路径」（93–123 行）与「搭配路线」（142–183 行） | PROMPT_LOADED |
| 打开候选正文 ① | `Read ...\.claude\skills\nature-ref-verifier\SKILL.md`（9,756 B / 197 行） | 确认支持 `.bib` 输入、三级评定、无自带脚本 | PROMPT_LOADED |
| 打开候选正文 ② | `Read ...\.claude\skills\academic-search\SKILL.md`（5,044 B / 80 行） | 确认 router 与 wf2/wf4 分工 | PROMPT_LOADED |
| 打开工作流片段 | `Read ...\references\workflows\wf4-citation-file-mgmt.md` | 确认 wf4 走 `format-converter.py`，输入为 PMID/DOI/arXiv | PROMPT_LOADED |
| 核对 Python | `python --version` | Python 3.14.5 | RUNTIME（本对话实跑） |
| 核对 CrossRef | `curl .../works/10.1038/nature14539` | HTTP 200，3.378 s | RUNTIME（本对话实跑） |
| 核对导出脚本行为 | `Grep format-converter.py`（crossref/doi/overwrite） | `download_crossref` 在 123–145 行，按 DOI 重查后格式化 | 源码已读 |
| 核对 Zotero / pyzotero | `ls` Program Files / AppData / `where zotero`；`python -c "import pyzotero"` | 均未检出；`ModuleNotFoundError` | RUNTIME（本对话实跑） |
| 复核路径 A 产物 | `find` + `head/tail/wc -c %TEMP%\scenario_a_path_a.ris` | 1,001 B，`EP  - 590`，34 条 `AU`，`DO  - 10.1038/s41586-021-03819-2` | RUNTIME（文件内容复核） |
| 核对正式索引 | `grep nature-ref-verifier\|RIS\|format-converter ...\.claude\skill-index-cn.md` | 第 46/47/60 行有 `academic-search` / `academic-cite` / `nature-ref-verifier`；**无**「路径 A / 修正字段 / RIS 导出」条目 | **部分核实**（仅 grep，未全文读） |

### 8.3 按工具条件调整交付的原文依据

- Zotero 客户端、pyzotero 均未检出 → 「本轮只能出 .ris 文件，不能直写 Zotero」，交付方式由用户确认为手动导入
- `nature-ref-verifier` 无自带脚本 → 明确「核验靠 agent 直调 CrossRef，断网只剩 WebSearch」
- CrossRef 可达 → 保留 Step 2.0「先查 DOI」方案，一次请求同时取得年份与页码的权威值

### 8.4 与既有结果的关系（两次各按自己的范围记）

- 第三节（含 3.3、3.5）的 **0/3、0/6 严格判结论保留不变**：测试条件是 headless `claude -p`、唯一用户消息「继续这个项目」、以真实工具调用流水为准
- 本节是**交互式会话 + 用户点名 Skill + 用户指定项目路径**的独立测试，范围只到「选型搭配」一次；不能替代、也不能推翻第三节
- 差异原因（推断）：headless 场景没有「点名 skill-selection」和「指定阶段」两项输入，模型容易把阶段读成交接里的验收测试
- 附带观察：本对话在 `deepseek-v4-flash` 下 `Skill` 工具正常，与 3 节 headless 的 422 不矛盾——那 422 出在网关对工具定义序列化的处理，属 headless 链路；**交互式 deepseek 是否稳定，单次会话不足以定论**

### 8.5 本节未核实

- 核验本身未执行（无 `.bib`，虚拟项目到选型为止）
- 交互式会话中钩子层（`UserPromptSubmit` / `Stop`）是否执行，未查
- 正式索引只 grep 未全文读，索引条目是否还有该决策树的替代写法，未逐一核
- 中文文献的 CNKI/万方通道未验证
- 本节证据为对话内工具调用，**未导出 stream-json 落盘**；与 3.x 的 `_evidence-20261128\*.jsonl` 不同级，复核需回看原始会话记录
