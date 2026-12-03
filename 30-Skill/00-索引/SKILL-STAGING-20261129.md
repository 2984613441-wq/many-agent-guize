# Skill 暂存与发布状态（2026-11-29 收口）

> 维护路径：`C:\Users\29845\Desktop\AI协作资料库\30-Skill\10-原件`。
> 三个包已完成发布；以后统一在库内编辑，由共享发布负责人发布到 `.agents\skills`。

| 包 | 维护状态 | 发布状态 | 共享 .agents | DSH | Claude | Codex |
|---|---|---|---|---|---|---|
| using-skills | ACTIVE_LIBRARY_ORIGINAL | COMPLETE | 同哈希，无需复制 | junction → .agents | junction → .agents | junction → .agents |
| project-conversation | ACTIVE_LIBRARY_ORIGINAL | COMPLETE | 同哈希，无需复制 | 原 junction → .agents | 原 junction → .agents | 无直接入口，保持 |
| skill-selection | ACTIVE_LIBRARY_ORIGINAL | COMPLETE | 同哈希，无需复制 | 原 junction → .agents | 原 junction → .agents | 无直接入口，保持 |

- 逐入口/回滚：`PUBLISH-MANIFEST-20261129.yaml`。
- `using-skills` SKILL.md sha256 前16 `48ba10f2a164f38d`，含 `references/codex-tools.md`。
- Claude 旧包回滚备份：`90-归档/发布-20261129/claude-using-skills-original`（tree sha256 `aabf30146c993126...`，BOM+LF，无 references/codex-tools.md）。
- 本批未改其余 Skill 链接；`LINK-MAP` 329 条 unmapped 保持。
