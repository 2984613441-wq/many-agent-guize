# 经验索引（2026-11-29）

> 本文件只索引，不复制正文。现有同主题经验优先更新原件。

## 三类

| 类别 | 实际写入路径 | 维护人 | 读取入口 |
|---|---|---|---|
| 项目经验 | `60-经验/30-项目/<project>/` | 项目 owner | 本索引 → 项目 |
| 跨项目共享 | `60-经验/10-共享/` | DSH 起草，用户批准 | 本索引 |
| 节点专有 | 节点私有目录（`.dsh/experiences`、`.claude/experiences`、`.codex/collaboration/EVOLUTION.md`）；`60-经验/20-节点/<node>/` 只放索引/快照 | 各节点 | 节点 `_INDEX`/EVOLUTION → 本索引 |

## 现有经验样例（指向原件）

- 名称：`CAND-2026-11-27-004-windows-junction-vs-symlink.md`
- 原件：`C:\Users\29845\.dsh\experiences\candidates\CAND-2026-11-27-004-windows-junction-vs-symlink.md`
- 结论：Windows 非管理员用目录 junction，不用 symlink；symlink 报 `os error 1314`，junction 可穿透。
- 证据状态：`VERIFIED`（进程日志 + 磁盘实测）；治理状态：`DRAFT`。
- 依据：cc-switch 日志 46 条 symlink 1314；Codex 210 个 junction 可读；DSH 170 个 junction 断链 0。
- 适用：同机同卷目录映射；禁用：跨机器/网络路径/文件级软链。
- 读取：`.dsh/experiences/_INDEX.md` → 上述路径。

## 现有库入口

- DSH：`C:\Users\29845\.dsh\experiences\_INDEX.md`（22 个候选，8 个 auto 日档）
- Claude：`C:\Users\29845\.claude\experiences\_INDEX.md`（6 个主题目录）
- Codex：`C:\Users\29845\.codex\collaboration\EVOLUTION.md`
- 项目：项目 `CHANGELOG.md` / `03-交接单` / `04-评审`
