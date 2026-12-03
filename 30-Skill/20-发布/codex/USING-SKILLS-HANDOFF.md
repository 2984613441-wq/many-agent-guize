# Codex 侧：using-skills 切换

- owner: codex
- 当前：`C:\Users\29845\.codex\skills\using-skills` 是指向 `.cc-switch\skills\using-skills` 的 Junction。
- 维护版本：`C:\Users\29845\Desktop\AI协作资料库\30-Skill\10-原件\using-skills`（SKILL.md sha256 前16 `48ba10f2a164f38d`）。
- 建议：记录旧目标后，重建 junction 指向 `.agents\skills\using-skills`（共享发布入口）；不要直接指向库内原件，除非 Codex 接受库路径。
- 验收：读 `.codex/skills/using-skills/SKILL.md` 与 `references/codex-tools.md`，SKILL.md 哈希应为 `48ba10f2a164f38d`。
- 回滚：重建指向 `.cc-switch\skills\using-skills` 的旧 junction。
- Codex 当前已用 junction，支持该接法；若重指失败，恢复旧 junction。
- 状态：待 Codex 执行；DSH 不代改 `.codex`。
