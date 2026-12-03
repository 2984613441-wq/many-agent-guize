# 2026-11-29 Claude 侧 FUSION-2 收口

执行依据：`E:\deepseek-harness\_probe\full-library\out\CLAUDE-SIDE-FUSION2.md`
（上游汇总：`FUSION-2-FINAL.md`、`APPROVAL-FUSION2.md`）
执行节点：Claude（DeepSeek 侧已完成 CC/AG/DSH/CDX，本记录只记 CL）

## 一、发布（CL = C:\Users\29845\.claude\skills）

| 入口 | 生效哈希（SKILL.md） | 包内落地文件 |
|---|---|---|
| design-and-plan | 8D1542902EAC | SKILL.md、MERGED.md、visual-companion.md、spec-document-reviewer-prompt.md、scripts/ 5 个 |
| plan-execute | AAA6FF326229 | SKILL.md、MERGED.md、3 个 prompt、references/legacy-plan-execution.md |
| code-review | 65B2881F528C | SKILL.md、MERGED.md、code-reviewer.md、references/legacy-code-review-workflow.md |
| interrogative-learning | 9CA83039C548 | SKILL.md、MERGED.md、references/quick-drills.md |
| 1start-mathmodel | 5B844C92074E | SKILL.md、MERGED.md、references/ 3 个、scripts/check_drawio.py |
| markitdown-skill | 92014EA83613 | SKILL.md、MERGED.md、references/ 2 个、scripts/batch_convert.py；保留原 _skillhub_meta.json |

方式：合并复制（不删目标独有文件）；六包内部引用逐条核对，目标文件均存在。

## 二、CL 旧指向（已改）

- `CL\skill-router\SKILL.md`：`@brainstorming`/`@plan-writing` → `@design-and-plan`；`@executing-plans`/`@subagent-driven-development` → `@plan-execute`；正文 “Brainstorming asks…” → “design-and-plan Part A asks…”。与 CC 版逐字节一致。
- `CL\using-superpowers\skill.md`（小写顶层）：图节点 → “Invoke design-and-plan (Part A)”；Skill Priority 两处同步。与 CC 版逐字节一致。
- `CL\nature-proposal-writer\SKILL.md`：`related_skills` 首项 → `design-and-plan`（第 13 行“受 … brainstorming 启发”属来源说明，保留）。
- `C:\Users\29845\.claude\skill-index-cn.md`：删 brainstorming / writing-plans / receiving-code-review 三行，design-and-plan 与 code-review 行改写，doc-to-md 行 → markitdown-skill。
- 附带修复（非本批引入）：CL 四个阶段 Skill（2analysis-modeling / 3coding-visual / 4drawio / 5writing）的 `../mathmodel-references/` → `../_references/`，该目录此前不存在。

## 三、归档（9 个旧名）

位置：`C:\Users\29845\.claude\old\fusion2-archived-20261129\<name>\`

brainstorming、writing-plans、executing-plans、subagent-driven-development、
requesting-code-review、receiving-code-review、learning-interrogation-system、
cumcm-workflow、doc-to-md

- 移动，未删除；目录结构原样保留。
- 归档后 CL 顶层条目 216（含 6 个文件），可解析到 SKILL.md 的一级目录 200（198 实目录 + 2 junction）。

## 四、证据分层

- FILE_EXISTS：六包哈希、包内 20 个引用文件、`_references/math_modeling_norms.md`（30415B）均已核对。
- PROMPT_LOADED：本会话 harness 已重新通告 design-and-plan（新描述），说明加载面已识别新原件；其余五包未做单条通告核对。
- 复扫：CL `SKILL.md` 中九个旧名只剩“旧名去向/吸收自”说明性文字；`skill-index-cn.md` 无旧名；`using-superpowers\skill.md` 无 “Invoke brainstorming skill”。
- 未在加载面的同名字样：`skills\superpowers\`（插件命名空间，按指示不动）、`superpowers-v5.1.0-backup-*`（无顶层 SKILL.md，不构成 Skill）、`_experimental`、`_shadow`。
- UNVERIFIED：六包端到端实跑（设计→计划→执行、复核循环、国赛流程）；当前会话未逐包调用。

## 五、未动

- Superpowers 插件命名空间、启动 hook、`plugins\installed_plugins.json`、`settings.json`。
- `using-superpowers`（规则层）、`skill-router`（C1）、`writing-skills`（C2）均保留。
- `.claude\skill-gate\skill-index.json`：无九个旧名，无需重建。

## 六、回滚

- 六包原件：`E:\deepseek-harness\_probe\full-library\out\backup\fusion2\claude\<name>\`
- 旧名：从 `fusion2-archived-20261129\` 移回 `.claude\skills\`
- P2 文件备份：`...\backup\fusion2\claude\_p2\`（skill-router / nature-proposal-writer / using-superpowers / skill-index-cn / 四个阶段 Skill）
