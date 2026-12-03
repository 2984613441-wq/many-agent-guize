# 接入共享契约 + 本次同步结果

生成: 2026-11-27 15:28  执行: DSH  批准: 用户

## 一、契约已建
文件: C:\Users\29845\.ai-rules\SHARED-CONTRACT.md  (2358 字节)
内容: 事实源 / 技能总线 / 交接格式 / 证据纪律 / 密钥纪律 / 变更与裁决

## 二、四家怎么接（每家改自己文件，别家不代改）
在各自规则文件末尾各加一行指针即可，不复制正文:

DSH   -> C:\Users\29845\.dsh\AGENTS.md
  - 共享契约：C:\Users\29845\.ai-rules\SHARED-CONTRACT.md（四家一致的最小集合，冲突时以用户裁决为准）

Claude -> C:\Users\29845\CLAUDE.md
  - 共享契约：C:\Users\29845\.ai-rules\SHARED-CONTRACT.md（同上）

Codex -> C:\Users\29845\.codex\AGENTS.md
  - 共享契约：C:\Users\29845\.ai-rules\SHARED-CONTRACT.md（同上）

Grok  -> C:\Users\29845\.grok\rules\00-shared-contract.md（当前该目录为空，新建即可）
  内容: 见 C:\Users\29845\.ai-rules\SHARED-CONTRACT.md（按路径读，不抄；Grok 单文件上限 10000 字符）

## 三、技能同步结果（junction，已验证）
并集 210 个（磁盘上有 SKILL.md 的一级目录）

目录                     目录数   新增junction   状态
-----------------------  ------   ------------   --------------------------
C:\Users\29845\.dsh\skills      211        170      全部可读到 SKILL.md
C:\Users\29845\.claude\skills   227          0      本已齐全
C:\Users\29845\.codex\skills    211        210      全部可读到 SKILL.md

验证: 三个目录 junctionsWithoutSKILL 均为 0；抽样穿透读取成功。
未覆盖任何同名文件；Claude 46 处、Codex 22 处同名不同内容的分叉保持原样。

## 四、注意
1) DSH 那 170 个 junction 与 .agents 里的同名条目重复（cc-switch 是 .agents 的子集）。
   DSH 按名字去重，不会重复出现在技能列表；若想更精简，可只保留 .dsh 原有的 41 个真实目录。
2) junction 指向 .cc-switch 或 .agents，删除源目录会让链接失效。
3) 不要再让 cc-switch 用 symlink 同步（os error 1314），它会覆盖/重建这些入口。
4) 新增技能只走 .cc-switch\skills，再 junction 到各家，不要各存一份正文。

## 五、还没做的（需各自点头）
- 四家入口各加那一行指针（改的是各家自己的规则文件）
- Grok rules 目录建短指针文件
- Claude hooks 思路移植到 DSH（运行时行为改动）
- 统一 handoff 模板写进四家规则
