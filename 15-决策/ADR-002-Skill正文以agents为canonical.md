# ADR-002：Skill 正文以 `.agents` 为 canonical

- 状态：Accepted（2026-11-30）

## 背景

同一 skill 同时存在于 `.agents`、`.claude`、`.codex`、`.dsh`、`.cc-switch` 多个根，出现漂移与重复计数（曾扫到 368 个 SKILL.md）。

## 决策

- 正文 canonical：`C:\Users\29845\.agents\skills`；
- 其他节点根用 Junction（`mklink /J`）指向 canonical，禁止 symlink，同名不覆盖；
- 安装源为 `.cc-switch\skills`，发布走 `skill-library` + GitHub `skill-centre`；
- 重复副本删除前必须做 Step-3 缺失校验（0 缺失才删）。

## 后果

- 漂移收敛为单点；改一处即全节点生效；
- 归档的块级 skill 仍可 `load_skill` 恢复。

## 证据

- `registry/sources.json`（48 源）、`registry/drift-*.json`；
- `broker/capability_broker.py` 的 `load_skill()` 实测恢复成功。
