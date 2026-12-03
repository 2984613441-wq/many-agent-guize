# 2026-11-29 Claude 侧 FUSION-3 收口

执行依据：`E:\deepseek-harness\_probe\full-library\out\FUSION-3-FINAL.md`
上游：FUSION-2 记录见同目录 `2026-11-29-Claude-FUSION2收口.md`
执行节点：Claude（DeepSeek 侧已完成 CC/AG/DSH/CDX，本记录只记 CL）

## 一、接到 CL 的定版能力（哈希 = 定版）

| 入口 | CL 哈希 | 变化 |
|---|---|---|
| academic-search | AB6CB0970542 | 旧 722AC4 → 定版（含 openalex / papers-skill） |
| academic-cite | 251CC87F1C5E | 旧 D79026 → 定版 |
| academic-data | AD4BF2C23F89 | 旧 334700 → 定版 |
| academic-figure | 4241C16E03B3 | 旧 81F0BD → 定版（111 文件） |
| academic-polish | FE6CF0323BFD | 原已一致 |
| academic-read | CA28BEC5CF04 | 旧 A8D48E → 定版 |
| academic-response | 5D6CABCD34B0 | 旧 38FA82 → 定版 |
| academic-review | 16077097D23A | 旧 06EE23 → 定版；**10 refs + 5 tests**（吸收旧 nature-reviewer 的 3 个 legacy gate 与 tests/） |
| academic-write | 862024A78139 | 旧 DBBA74 → 定版 |
| academic-ppt | E8296E6EB096 | 旧 B63386 → 定版 |
| researchwrite | 2C9DF75CBB08 | 目录仍 `nature-proposal-writer`，frontmatter name=researchwrite（唯一触发名） |
| nature-shared | E642453B4CF7 | 旧 3D914E → 定版 |
| math-modeling-thinking | 60A84BAA606B | 原已一致 |

另同步对齐：`nature-paper-card`、`nature-paper-xray`、`nature-paper2word`、
`nature-literature-pipeline`、`nature-downloader`、`nature-image2ppt`、`nature-paper-trans`、
`nature-ref-verifier`、`nature-statistics`、`math-auto-max`（AG 版）、`workflow-guidance`（含 imported 快照）。
CL 独有 `_shared/`（academic-* 依赖的共享层）内 9 处旧名改为 academic-*。

CL 的 `project-conversation`、`skill-selection` 为指向 AG 的 junction，已读到达标哈希 D46591FCFA35 / CCF1D3442090。

## 二、归档（12 个目录）

位置：`C:\Users\29845\.claude\old\fusion3-archived-20261129\`（含 `_ARCHIVE-NOTE.md`）

Phase 3B（9）：nature-skills-nature-academic-search / -citation / -data / -figure / -polishing / -reader / -response / -writing / -paper2ppt
Phase 4（3）：source-command-paperspine、数学建模思维框架、nature-reviewer

移动未删除；`nature-reviewer` 21 文件（其 3 refs + 5 tests 已复制进 academic-review）。

## 三、入口索引

`C:\Users\29845\.claude\skill-index-cn.md`：审稿行 `nature-reviewer` → `academic-review`；开题行改为 `researchwrite`（注明目录名）。

## 四、证据分层

- FILE_EXISTS：13 个定版哈希逐一复算与 FUSION-3-FINAL §1.1 一致；academic-review `references/` 10 项、`tests/` 5 项。
- PROMPT_LOADED：本会话 harness 已通告 `nature-proposal-writer (researchwrite)` 与 `nature-shared` 的新描述。
- 复扫：CL 12 个旧目录已不在 skills；live md/yaml 中旧名只剩 academic-review 的 legacy gate 表（定版本有）与 `academic-skills\` 旧 bundle 容器。
- UNVERIFIED：academic-* 端到端实跑（检索→引用→审稿→回复）、paper-spine 与 researchwrite 的实际产物。

## 五、未动 / 残留

- Superpowers 插件命名空间、启动 hook、settings.json。
- `academic-skills\`：旧 bundle 容器（LICENSE/README/install + skills/nature-*），无根 SKILL.md，不参与加载；未删，待后续单独处置。
- `_shared\`：非 Skill，被 academic-* 引用，保留并已改新名。
- 两个 ACL 残留空目录（CC/AG）属 DeepSeek 侧，见其 RESIDUE.md。

## 六、回滚

- 同步前原件：`E:\deepseek-harness\_probe\full-library\out\backup\fusion3\claude\synced\<name>\`
- 归档前原件：`...\backup\fusion3\claude\archived\<name>\`
- 旧名恢复：从 `fusion3-archived-20261129\` 移回 `.claude\skills\`，重启技能发现。
