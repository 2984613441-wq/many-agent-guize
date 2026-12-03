# Grok 规则（库内副本）

- 状态：`PENDING_GROK_JUNCTION`。原路径 `C:\Users\29845\.grok\rules` **未动**，Grok 仍读原内容。
- 库内目标：`C:\Users\29845\Desktop\AI协作资料库\10-规则\10-节点\grok\rules`
- 源树哈希：`e55336dc66af0051ebe5501c4cce8a39b846a02945c4b536e235c86b1b7f1d26`；库树哈希：`e55336dc66af0051ebe5501c4cce8a39b846a02945c4b536e235c86b1b7f1d26`；文件数：2
- 文件：
  - 00-collab-rule-layer.md (6153 B, sha256 721e4ef01b979b11…)
  - 00-shared-contract.md (136 B, sha256 5d57e93ec2f2d7fa…)
- 建议发布：把 `.grok\rules` 改为指向本目录的 **junction**；由 Grok 自己执行，DSH 不代改。
- 回滚：删除 junction，恢复原目录；原目录/备份保留。
- 当前发现：`grok inspect` 仍见两条 global 规则（见下）。
