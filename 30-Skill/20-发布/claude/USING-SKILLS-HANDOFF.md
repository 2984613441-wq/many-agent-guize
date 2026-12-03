# Claude 侧：using-skills 切换

- owner: claude
- 当前：`C:\Users\29845\.claude\skills\using-skills` 是真实目录；SKILL.md 带 UTF-8 BOM + CRLF，内容归一化后与库内一致。
- 维护版本：`C:\Users\29845\Desktop\AI协作资料库\30-Skill\10-原件\using-skills`（SKILL.md sha256 前16 `48ba10f2a164f38d`，含 `references/codex-tools.md`）。
- 建议：先备份原目录到 `90-归档/发布-20261129/claude-using-skills-original`，再把 `.claude/skills/using-skills` 改为指向 `.agents/skills/using-skills`（或库内原件）的 **junction**；本机 `.claude` 已有两个 junction 可作先例。若该客户端不接受此包 junction，退回整包复制并保留备份。
- 验收：读 `.claude/skills/using-skills/SKILL.md` 与 `references/codex-tools.md`，SKILL.md 哈希应为 `48ba10f2a164f38d`。
- 回滚：恢复备份目录。
- 状态：待 Claude 执行；DSH 不代改 `.claude`。
