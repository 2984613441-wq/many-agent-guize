# ADR-003：重叠 Skill 用双边分工而非单方让位

- 状态：Accepted（2026-11-30）

## 背景

两个 skill 同时在场时，模型通常只跟一个、丢掉另一个的规则（SkillClash：多数输出出现“接管”）。早期做法只给一方加“不用于”，效果有限，且自动消歧曾选错保留方（16 处回滚）。

## 决策

- 对重叠对**两边都写**：description 末尾负向句 + 正文 `## 与 X 的分工` 示例；
- 只对同功能簇做“一个 canonical，其余 merge/archive”，并记理由；
- 退役保留 `supersededBy` 与转发说明，不直接删名；
- 改前备份 `.bak-pair`，改后跑 `skill-conflict-detector check`。

## 后果

- 18 条冲突降至 15 条；15 对进入台账 `registry/disambiguation-applied.json`；
- 双边示例依赖人工判断，不能靠自动启发式选边。

## 证据

- `registry/disambiguation-applied.json`（15 对）；
- SkillClash（arXiv 2610.25064）：双边合并示例把接管率压到 1–15%。
