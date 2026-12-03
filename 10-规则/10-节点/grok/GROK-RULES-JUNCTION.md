# 待接手：Grok 规则目录 junction

- owner: grok
- 目标：`C:\Users\29845\.grok\rules` → `C:\Users\29845\Desktop\AI协作资料库\10-规则\10-节点\grok\rules`
- 现状：原路径未动；库内副本已建立并校验。
- 步骤：备份原目录 → 把原目录改名 → `New-Item -ItemType Junction -Path C:\Users\29845\.grok\rules -Target <库目录>` → `grok inspect` 确认两条规则仍可见。
- 回滚：删除 junction，恢复原目录。
- 验收：`grok inspect` 的 `projectInstructions` 仍含两条 `.grok/rules` 规则。
