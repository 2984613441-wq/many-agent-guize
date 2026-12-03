# Skill 中文索引草案 — 2026-11-27

> **工作区草案，未写入正式索引。**
> 共享写入、旧入口退役等用户另行确认。
> 本文件不在自动加载路径，不影响 agent 行为。
>
> 正式索引路径（三家共用，改前须用户批准）：
> `C:\Users\29845\.claude\skill-index-cn.md`
>
> 使用方式：按任务/阶段/交付物检索；英文 ID 可直接告诉 Claude 调用。
> 适用规则、授权范围、必做检查和停手条件随阶段继续生效；
> 选择器按当前任务、平台版本、工具可用性和上一步真实产出重新核对，
> 搭配有实质变化时交用户选择。

---

## ⚡ 防误选速查（学术类）

| 场景 | 正确入口 | 不用这个（原因）|
|------|---------|----------------|
| 有 .bib / 参考文献列表，要核验字段准确性 | `nature-ref-verifier` | ~~academic-cite~~（需正文文本）/ ~~academic-search wf2~~（只补全不核真伪）|
| 有论文正文，要自动找 CNS/Nature 支撑引用 | `academic-cite` | ~~nature-ref-verifier~~（需已有引用）|
| 多源检索新文献 | `academic-search` wf1 | — |
| 已有文献列表，格式转换（字段已正确）| `academic-search` wf4 / format-converter.py | ⚠️ 见"RIS 导出两条路径" |
| 已有文献列表，含人工修正字段 | 直接写入 RIS（Python 脚本路径 A）| ~~format-converter.py~~（重新取源会覆盖修正值）|

---

## 🏆 比赛

### 数模四步流水线（全国赛/美赛通用）

| 步 | 中文名 | Skill ID | 版本 | 平台 | 干什么 |
|----|--------|----------|------|------|--------|
| 入口 | 启动数模 | `1start-mathmodel` | FILE_EXISTS | 🟢 | 询问偏好、生成 plan.md/todo.md |
| 1 | 赛题分析建模 | `2analysis-modeling` | FILE_EXISTS | 🟢 | 拆赛题、读附件、选模型 |
| 2 | 编程求解出图 | `3coding-visual` | FILE_EXISTS | 🟢 | 写可复现代码、验证约束、出数据图 |
| 3 | 技术路线图 | `4drawio` | FILE_EXISTS | 🟢 | 流程图、算法结构图 |
| 4 | 论文写作排版 | `5writing` | FILE_EXISTS | 🟢 | Typst/LaTeX 模板、章节组织 |
| 5 | 验证验收 | `6verity` | FILE_EXISTS | 🟢 | 一致性/可复现/编译就绪 |

### 国赛专项

| 中文名 | Skill ID | 版本 | 干什么 | 注意 |
|--------|----------|------|--------|------|
| 国赛建模工作流 | `cumcm-workflow` | FILE_EXISTS，正文已读 | 统筹 CUMCM 国赛全流程；按阶段调度现有 skill；MATH-AUTO MAX 获奖论文参考在 `E:\数学国赛\MATH-AUTO MAX.zip` | 只读 ZIP 条目，不解压 |

### 数模工具箱

| 中文名 | Skill ID | 干什么 |
|--------|----------|--------|
| 算法选型 | `math-modeling-algorithms` | 预测/评价/优化/分类/聚类怎么选 |
| 代码库 | `math-modeling-code-library` | 现成 MATLAB/Python 实现 |
| 出图 | `math-modeling-figures` | 24 种图型 + 中文字体配置 |
| 提示词模板 | `math-modeling-prompt-templates` | MCM/ICM 各题型模板 |
| 调 DeepSeek 求解 | `math-modeling-prompts` | 子问题求解、答案等价性校验 |
| 挖别人论文的图 | `paper-figure-mining` | 评估哪些图能借用改编 |
| 数模思维框架 | `数学建模思维框架` | 建模思维训练 |

---

## 📚 学术论文

### `academic-search` — 多源文献检索与管理

- **英文 ID**：`academic-search`
- **路径**：`.claude/skills/academic-search/`
- **版本**：v2.0.0（router）**PROMPT_LOADED**
- **合并候选**：覆盖 `nature-academic-search`（旧扁平，待退役）
- **工具依赖**：PubMed MCP、paper-search MCP；无 MCP 时降级 `scripts/academic_search.py`

**5 个工作流**：

| wf | 名称 | 输入 | 产出 | 注意 |
|----|------|------|------|------|
| wf1 | multi-source-search | 检索词/主题/日期 | 去重文献元数据 | — |
| wf2 | citation-verification | 含引用的**文档正文** | 补全后的引用元数据 | ≠ 逐字段真伪比对 |
| wf3 | mesh-strategy | 研究问题 | MeSH 检索策略 | — |
| wf4 | citation-file-mgmt | .nbib/.ris/.bib | 转换后的格式文件 | 见 RIS 路径说明 |
| wf5 | reference-mgmt | BibTeX/DOI | 相关文献、ID 转换 | — |

**wf2 与 `nature-ref-verifier` 的实质区别**：

| 维度 | academic-search wf2 | nature-ref-verifier |
|------|--------------------|--------------------|
| 输入 | 含引用的**文档正文**（从正文提取）| 已有引用列表 / .bib / 整篇论文 |
| 核验深度 | 补全缺失字段，基础格式分类 | 逐字段（author/顺序/漏人/页码/DOI 张冠李戴）三级评定 🔴🟡🟢 |
| 产出 | 补全后元数据 | 结构化验证报告 + 修正字段值 |
| 典型用途 | 文档引用不完整，需补全 | 已有完整引用，要核实是否正确 |

---

### RIS 导出：两条路径（重要，选错字段会丢失）

**路径 A — 直接写入（保留人工修正字段）**（RUNTIME_ENFORCED，本轮实跑）

```python
# 用修正后字段直接构建 RIS；CrossRef 不会再次覆盖
ris_lines = ['TY  - JOUR']
for a in cr_auths:
    ris_lines.append(f'AU  - {a["family"]}, {a["given"]}')
ris_lines += [
    f'TI  - {title}', f'JO  - {journal}', f'PY  - {year}',
    f'VL  - {vol}',   f'IS  - {issue}',   f'SP  - {sp}',
    f'EP  - {ep}',    f'DO  - {doi}',      'ER  - '
]
out.write_text('\n'.join(ris_lines), encoding='utf-8')
# 本轮实跑：1 条记录 / 1001 bytes / 34 AU 行 / UTF-8，Zotero 可直接导入
```

**路径 B — format-converter.py（DOI 重新取源）**

- 位置：`scripts/format-converter.py`（academic-search 内置，Python stdlib）
- 工作原理：**按 DOI/PMID 重新查询 CrossRef/PubMed**，取最新元数据再格式化
- ⚠️ **字段丢失风险**：若人工修正值与 CrossRef 当前值不同（CrossRef 有错，或 Early Access 未更新），重新取源会**覆盖人工修正值**
- 适用：元数据来源可信（CrossRef 已正确），只需格式转换

**选路径**：
```
修正值来自 CrossRef 实时返回且已正确？→ 路径 B（format-converter.py）
修正值来自人工核对，或 CrossRef 有误？→ 必须路径 A（直接写入）
```

---

### `nature-ref-verifier` — 参考文献多源核验

- **英文 ID**：`nature-ref-verifier`
- **路径**：`.claude/skills/nature-ref-verifier/`
- **版本**：无版本号；**PROMPT_LOADED**
- **工具依赖**：CrossRef API（本机实跑验证 RUNTIME_ENFORCED）；降级：WebSearch
- **输入**：整篇论文正文 / 单条引用文本 / `.bib` 文件
- **核验层级**：
  - 🔴 Critical：作者姓名/顺序错误、漏人、页码差≥5、DOI 张冠李戴
  - 🟡 Warning：卷年/DOI 年冲突、Early Access 漂移、期号缺失
  - 🟢 Info：大小写、缩写差异
- **产出**：结构化报告（✅Verified / ⚠️Check / ❌Fix / ❓Unverifiable）+ 修正字段值
- **中文文献降级**：CNKI/万方需 kimi-webbridge；未配置时降级 WebSearch，准确率下降

---

### 搭配路线

**路线 A：已有 BibTeX（含可能错误字段）→ 核验 → 导出修正版 RIS**

```
适用条件：有 .bib 或引用列表；CrossRef API 可达；目标 Zotero 导入

Step 1  nature-ref-verifier
  输入：.bib 文件路径 / 引用文本 / 论文正文
  核验：CrossRef API（Step 2.0 先查 DOI）→ IEEE → WebSearch
  本轮实跑：注入 4 个错误（year/vol/pages/n_authors），全部检出（RUNTIME_ENFORCED）
  产出：验证报告 + 修正后字段值

Step 2  导出修正版 RIS
  ⚠️ 须先判断路径（见上方"RIS 导出两条路径"）：
  路径 A（有人工修正字段）：直接写入 RIS；本轮实跑 1001 bytes / 34 AU（RUNTIME_ENFORCED）
  路径 B（CrossRef 值已正确）：academic-search wf4 → format-converter.py

误选提示：
  academic-cite → 需要论文正文文本，不接受 .bib
  academic-search wf2 → 补全缺失元数据，不做逐字段真伪比对
```

**路线 B：只有论文正文 → 找支撑引用 → 导出 RIS/ENW**

```
适用条件：有论文草稿文本；没有现成文献列表；目标找 CNS/Nature 支撑

Step 1  academic-cite（自闭环，不需要 nature-ref-verifier）
  输入：论文正文文本
  命令：
    python scripts/nature_citation.py \
      --text "论文正文" --scope cns \
      --outdir /tmp/nature-citation \
      --format ris --with-artifacts
  批量：>10 段加 --batch-size 10；>25 段按章节拆分
  产出：references.ris / .enw / .rdf + citation_visualization.html

误选提示：
  nature-ref-verifier → 需要已有引用，本场景无引用
  academic-search wf1 → 按关键词检索，不按正文分段找支撑
```

---

### 写作与润色

| 中文名 | Skill ID | 版本 | 合并候选 | 何时用 | 核心区别 |
|--------|----------|------|---------|--------|---------|
| 论文润色 | `academic-polish` | v6.1.0 router，PROMPT_LOADED | ← 覆盖 `nature-polishing` v5.0.2 | 对已有草稿润色；中译英；LaTeX 排版修复 | 输入是草稿 |
| 论文写作 | `academic-write` | v1.0.0 router，PROMPT_LOADED | ← 覆盖 `nature-writing` v0.2.0 | 从素材从零起草摘要/引言/讨论 | 输入是素材 |
| 读论文 | `academic-read` | v2.0.0 router，PROMPT_LOADED | ← 覆盖 `nature-reader` | 全文中英对照；图表归位；保留来源锚点 | 不能退化为摘要 |
| 回审稿意见 | `academic-response` | v1.0.0 router，PROMPT_LOADED | ← 覆盖 `nature-response` v0.1.0 Beta | 逐点回复 reviewer；返修信 | 10 步工作流 |
| 配图 | `academic-figure` | v2.0.0 router，PROMPT_LOADED | ← 覆盖 `nature-figure` | Python 或 R 出投稿级图 | 必须先选 Python/R，否则停 |
| 论文做 PPT | `academic-ppt` | v2.0.0 router，PROMPT_LOADED | ← 覆盖 `nature-paper2ppt` | 从论文 PDF 生成中文 PPTX | 实际生成 .pptx |
| 数据可用性声明 | `academic-data` | v2.0.0 router，PROMPT_LOADED | ← 覆盖 `nature-data` | Data Availability 声明；仓库选择 | 8 步工作流 |

### 其他文献工具

| 中文名 | Skill ID | 状态 | 干什么 |
|--------|----------|------|--------|
| 转 Word | `nature-paper2word` | FILE_EXISTS | 学术 MD → 期刊格式 Word |
| 开题报告 | `nature-proposal-writer` | FILE_EXISTS | 研究计划/申请书（触发名 `researchwrite`）|
| 精读 X-ray | `nature-paper-xray` | FILE_EXISTS | 还原作者真实思路 |
| 精读卡 | `nature-paper-card` | FILE_EXISTS | 方法拆解、证据链、局限 |
| 论文翻译 | `nature-paper-trans` | FILE_EXISTS | 英文 PDF 逐页译中文 |
| 文献下载 | `nature-downloader` | FILE_EXISTS | 合法全文、CNKI/OA |
| 图片转 PPT | `nature-image2ppt` | FILE_EXISTS | 截图/扫描 PDF → 可编辑 PPT |
| 审稿 | `nature-reviewer` | FILE_EXISTS | 模拟 reviewer 审稿 |
| 统计审查 | `nature-statistics` | FILE_EXISTS | 实验单元、检验、图注统计 |
| 文献流水线 | `nature-literature-pipeline` | FILE_EXISTS | 多源检索→打分→精读→归档，带 cron |
| 论文骨架 | `paper-spine` | FILE_EXISTS | 期刊/会议/报告通用结构 |

---

## 💻 代码

### 流程类

| 中文名 | Skill ID | 版本 | 干什么 |
|--------|----------|------|--------|
| 先对齐再动手 | `自创skill-1` / `pre-work-alignment` | FILE_EXISTS，pre-work-alignment 正文已读 | 动手前确认目标/范围/验收，防返工 |
| 头脑风暴 | `brainstorming` | FILE_EXISTS | 做新东西前探清需求和设计 |
| 设计加计划 | `design-and-plan` | FILE_EXISTS | 从探索到拆成小任务 |
| 写计划 | `writing-plans` | FILE_EXISTS | 有需求了，拆成可执行步骤 |
| 执行计划 | `plan-execute` | FILE_EXISTS | 照着计划干，支持并行派发 |
| 系统性调试 | `systematic-debugging` | FILE_EXISTS | 遇 bug 先按流程查，别瞎猜 |
| 测试驱动 | `test-driven-development` | FILE_EXISTS | 先写测试再写实现 |
| 完工前验证 | `verification-before-completion` | FILE_EXISTS | 说"做完了"之前必须跑验证 |
| 四角色流水线 | `4-role-dev-pipeline` | FILE_EXISTS | 规划→生成→审核→你决策 |
| 目标定义 | `define-goal` | FILE_EXISTS，正文已读 | 把模糊意图转成可量化目标+验收标准 |

### 质量类

| 中文名 | Skill ID | 版本 | 注意 |
|--------|----------|------|------|
| **代码审查（推荐）** | `code-review` | FILE_EXISTS，正文已读 | ✅ 含 `code-reviewer.md` 子代理模板；**优先用此入口** |
| 代码审查（副本） | `code-review-workflow` | FILE_EXISTS，正文已读 | ⚠️ SKILL.md 内容与 code-review 逐字一致，但**缺少 code-reviewer.md 模板文件**；合并候选，待退役 |
| 收审查意见 | `receiving-code-review` | FILE_EXISTS | 别假装同意，要技术性核实 |
| 少写代码 | `ponytail` | FILE_EXISTS | 7 层决策梯度 |
| 查过度工程 | `ponytail-review` | FILE_EXISTS | 找出不必要的抽象 |
| 收技术债 | `ponytail-debt` | FILE_EXISTS | 盘点欠的债 |
| 全仓审计 | `ponytail-audit` | FILE_EXISTS | 整个仓库扫一遍 |
| 少犯 LLM 常见错 | `karpathy-guidelines` | FILE_EXISTS | 别过度复杂、改动要小 |
| 简化改动 | `simplify` | FILE_EXISTS | 复用、简化、提效 |
| 提 bug 报告 | `filing-bug-reports` | FILE_EXISTS | 写成别人能复现的 |

### 专项语言/框架

| 中文名 | Skill ID | 版本 | 干什么 | 注意 |
|--------|----------|------|--------|------|
| P8 编程专家 | `dev-expert__skillhub` | v2.1.0，正文已读 | 复杂全栈工程；六步闭环 | GPL-3.0；`@标识` 显式调用跳路由 |
| ASP.NET Core | `aspnet-core` | 无版本，正文已读 | Blazor/Razor Pages/MVC/Minimal API；默认 .NET 10 | — |
| 命令行工具生成 | `cli-creator` | 无版本，正文已读 | 从 API 文档/OpenAPI 生成可复用 CLI；Rust/TS/Python | — |
| ChatGPT Apps SDK | `chatgpt-apps` | 无版本，正文已读 | ChatGPT Apps（MCP server + widget UI） | 须搭配 `openai-docs` |

### MATLAB / Simulink

| 中文名 | Skill ID | 干什么 |
|--------|----------|--------|
| MATLAB 调试 | `matlab-debugging` | 断点、工作区检查、错误诊断 |
| MATLAB 审代码 | `matlab-review-code` | 按 MathWorks 规范审 |
| MATLAB 测试 | `matlab-testing` | 单元测试、覆盖率 |
| MATLAB 活脚本 | `matlab-create-live-script` | 带公式和图的教程文档（需 R2025a+）|
| 建 Simulink 模型 | `building-simulink-models` | 改结构、参数、端口、连线 |
| 跑 Simulink | `simulating-simulink-models` | 参数扫描、数据探索 |
| Simulink 调试 | `simulink-debug-commandline` | 特定模块结果不对时 |
| Simulink 测速 | `simulink-profiler-analyzer` | 找仿真瓶颈 |
| Simulink 测试 | `testing-simulink-models` | Gherkin 式通过/失败测试 |
| 算法规格（MBD）| `specifying-mbd-algorithms` | 基于模型设计写系统/架构/实现/测试规格 |
| 被控对象规格 | `specifying-plant-models` | 闭环仿真用的 plant 模型规格 |
| 从模型出需求草稿 | `generate-requirement-drafts` | 由 Simulink 模型起草需求文档 |

---

## 🛠️ 干活

### 想事情

| 中文名 | Skill ID | 干什么 |
|--------|----------|--------|
| 理清决��� | `decision-clarity` | 左右为难、问题模糊时用 |
| 讨论方案 | `proposal-discussion` | 列选项、比权衡、定下一步 |
| 横纵分析 | `hv-analysis` | 纵看历史横比竞品，出 PDF 报告 |
| 破执检索 | `ascetic-breaker` | 别闷头硬推，先查外面有没有 |
| 深度复盘 | `deep-reflect` | 跨任务找模式、清过时经验 |

### 记东西

| 中文名 | Skill ID | 干什么 |
|--------|----------|--------|
| 存经验 | `experience-capture` | 做完写进经验库（写方向）|
| 查经验 | `experience-retrieve` | 开工前先查（读方向）|
| 整理文档 | `neat-freak` | 阶段收尾，同步文档和记忆 |

### 调度

| 中文名 | Skill ID | 版本 | 干什么 |
|--------|----------|------|--------|
| 成本质量选路 | `adaptive-dispatch` | FILE_EXISTS | 五档方案按成本质量权衡 |
| 匹配能力节点 | `capability-dispatch` | FILE_EXISTS | 按关键词拉能力，不管成本 |
| 跨会话协作 | `agent-bus` | FILE_EXISTS | 和其他 Claude/Codex 会话互通 |
| 开局找 skill | `using-superpowers` | 无版本，正文已读 | 新对话开始时建立 skill 发现流程；子 agent 时可跳过 |
| 写/改 skill | `writing-skills` | FILE_EXISTS | 新建或修改 skill，上线前验证 |
| 装前安全审计 | `skill-security-audit` | FILE_EXISTS | 装第三方 skill/MCP 前追踪代码/权限/数据流 |
| 查为何不触发 | `skill-issue` | FILE_EXISTS | 给 SKILL.md 打分、模拟触发、标冲突 |
| 优化触发 | `skill-optimizer` | FILE_EXISTS | 用真实会话数据诊断优化 SKILL.md |
| 选 skill | `skill-router` | FILE_EXISTS | 不确定用哪个 skill 时提问推荐 |

### 四节点协作

| 中文名 | Skill ID | 路径 | 各节点可用性 | 证据 |
|--------|----------|------|------------|------|
| 四节点交接 | `four-node-handoff` | — | **Claude**：❌ FILE_NOT_FOUND（`find -name SKILL.md` 实跑确认）**Codex**：✅ 用户 Q2 确认已找到入口（本轮未独立核实 UNVERIFIED）**DSH**：❓ UNVERIFIED **Grok**：❓ UNVERIFIED | 交接文件：`.grok\state\handoff.yaml` |
| DSH 协作入口（单列）| `ai-collab-v2` | `.claude/skills/ai-collab-v2/` | 🟢 FILE_EXISTS，正文**未读** | 能否承担 four-node-handoff 同等职能，**待核实** |
| 收尾同步 | `neat-freak` | `.claude/skills/neat-freak/` | 🟢 | 阶段结束后同步文档和记忆 |

> 交接格式（唯一）：`C:\Users\29845\.grok\state\handoff.yaml`，字段：task/owner/state/done/next/blocked/evidence

### 做文件

| 中文名 | Skill ID | 版本 | 干什么 | 注意 |
|--------|----------|------|--------|------|
| Word | `docx` / `officecli-docx` | FILE_EXISTS | 建、读、改 .docx | 工具链未详细核实 |
| Word（.NET OpenXML）| `minimax-docx` | v1.0.0，正文已读 | OpenXML 精确控制（样式/TOC/多节页眉）；XSD 验证是硬要求 | 需 .NET + C#；setup.sh 须先跑 |
| Excel | `xlsx` / `officecli-xlsx` | FILE_EXISTS | 表格、公式、图表 | — |
| PPT | `pptx` / `officecli-pptx` | FILE_EXISTS | 幻灯片 | — |
| PDF | `pdf` | FILE_EXISTS | 合并拆分、提取、OCR | — |
| 文档转 MD | `doc-to-md` | FILE_EXISTS | docx/pdf → markdown | — |
| 画图 | `drawio` | FILE_EXISTS | 流程图、UML、架构图 | draw.io 在 `C:\Program Files\draw.io\` |
| 动效 PPT | `morph-ppt` | FILE_EXISTS | 跨页平滑动画 | — |
| 3D PPT | `morph-ppt-3d` | FILE_EXISTS | 带 GLB 模型 | — |
| 产品需求文档 | `prd` | FILE_EXISTS | 新功能 PRD | — |
| 学术 Word 论文 | `officecli-academic-paper` | FILE_EXISTS | 期刊/会议/学位论文 .docx | — |
| PPT 工作流 | `ppt-master` | FILE_EXISTS | 可编辑 PPTX、品牌模板、套模板填充 | — |

### 平台工具

| 中文名 | Skill ID | 版本 | 干什么 | 前提 |
|--------|----------|------|--------|------|
| 视觉桥接 | `modlens` | v3.25.2 pin，正文已读 | 图片路径/URL/`[Image #1]` → 结构化 JSON | 需 node 22.19+/npx；有原生视觉时不用 |
| 浏览器自动化 | `browser-skill` | v1.0.2，正文已读 | 操控真实 Chromium（含登录 cookie）；填表/点击/抓取 | 需 bsk CLI + 扩展 |
| 钉钉 CLI 套件 | `dingtalk-unified` | v1.0.0，正文已读 | 钉钉全部产品能力（14 个域）| 需 `dws` CLI；`dws auth login` 先跑 |
| DSH 插件安装 | `dsh-plugin-install` | v1.0.0，正文已读 | 为 DSH 安装/更新 cordis 插件；含挂起绕行方案 | Windows 专用；`dsh-web-all` 安装后 GUI 死锁，勿重装 |
| Cloudflare 部署 | `cloudflare-deploy` | 无版本，正文已读 | Workers/Pages/D1/R2/AI/KV 等全平台部署 | 需 wrangler auth |
| 人物蒸馏 | `distilly` | v1.0.0，正文已读 | 从飞书/钉钉/PDF 蒸馏同事/关系/名人 skill | 触发：`/distilly` |

---

## 🌱 生活

| 中文名 | Skill ID | 干什么 |
|--------|----------|--------|
| AI 日报 | `aihot` | 今天 AI 圈有什么，中文资讯 |
| 怎么学 | `trae-learning-prompts` | 学新东西的提问模板 |
| 审讯式学习 | `interrogative-learning` | 让 AI 拷问我，暴露知识缺口 |
| 拆书成技能 | `cangjie-skill` | 书/视频/课 → 可执行 skill |
| 写公众号 | `khazix-writer` | 长文，卡兹克风格 |
| 微信读书 | `weread-skills` | 搜书、书架、笔记划线 |
| 投资观点 | `zhengxi-views` | 郑希方法论 + 基金数据 |
| 网页提取 | `defuddle` | 抓正文去广告，比 WebFetch 省 token |
| Obsidian 笔记 | `obsidian-cli` | 读写仓库、管理笔记 |
| Obsidian 画布 | `json-canvas` | .canvas 思维导图 |
| Obsidian 语法 | `obsidian-markdown` | wikilink、嵌入、callout、属性 |
| GitHub 连不上 | `github-ip-finder` | 查最新 IP、改 hosts |

---

## ⚠️ 两个坑

**1. 坏掉的 skill 会静默消失**
缺 frontmatter / YAML 格式错 / 文件名小写 `skill.md` → 从可选列表消失，退出码 0、零警告。

**2. `自创skill-1` 的 name 字段含中文**
现在能跑，属未定义行为。中文只放 description 和本索引。

---

## 📝 维护记录

| 项目 | 值 |
|------|---|
| 草案创建 | 2026-11-27 |
| 磁盘实际 skill 数 | 211（find -name SKILL.md 实跑）|
| 旧索引条目数 | 195 |
| 真实缺口 | 16 个（全部正文已读）|
| 本轮正文已读（PROMPT_LOADED）| 35 个（详见本轮整理记录）|
| 合并候选（待退役）| MERGE-001～008b，共 8 对 |
| 已知断链 | 0 个 |
| four-node-handoff Claude 侧 | FILE_NOT_FOUND |
| code-review vs code-review-workflow | SKILL.md 逐字一致；code-review 有 code-reviewer.md 模板，code-review-workflow 无 |

---

*草案结束。共享写入和旧入口退役等用户另行确认。*
