# ai统一 变更记录

## 2026-11-29 FUSION-3 Claude 侧收口（Claude 记录）

- CL 同步 13 个定版入口（academic-* 十件、researchwrite、nature-shared、math-modeling-thinking）；academic-review 补齐旧 nature-reviewer 的 3 refs + 5 tests（10 refs / 5 tests，16077097D23A）。
- 12 个旧目录移入 `.claude\old\fusion3-archived-20261129\`（Phase 3B 9 个 nature-skills-nature-* + Phase 4 的 source-command-paperspine、数学建模思维框架、nature-reviewer），未删除。Superpowers 命名空间与 hook 未动。
- 实际入口、哈希、证据与回滚见[详细记录](更新记录/2026-11-29-Claude-FUSION3收口.md)。

## 2026-11-29 FUSION-2 Claude 侧收口（Claude 记录）

- 六包定版发布到 CL（design-and-plan 8D15 / plan-execute AAA6 / code-review 65B2 / interrogative-learning 9CA8 / 1start-mathmodel 5B84 / markitdown-skill 9201），CL 旧指向改到新入口，九个旧名移入 `.claude\old\fusion2-archived-20261129\`（未删除）。Superpowers 命名空间与 hook 未动。
- 实际入口、归档位置、证据分层与回滚见[详细记录](更新记录/2026-11-29-Claude-FUSION2收口.md)。

## 2026-11-28 01:17 DSH 本机双 Skill 接入验收（Codex 汇总）

- 两份 Skill 在 DSH 本机已接入并通过独立功能验收；接受独立子会话作为本轮证据。GUI 新标签页未验证，headless 因缺凭据未通过。
- 改动位置：在 DSH 技能目录新增两个 junction。实际入口、验收口径与回滚见[详细记录](更新记录/2026-11-28-DSH本机-双Skill接入验收.md)。正式中文索引与共享总仓留待另行裁决。

## 2026-11-27 22:24 Codex 交接读取（Codex 记录）

- Codex 全局规则实测为 v1.5，第 41 行新增实际读取交接和缺件指引。详见 [统一后记录](更新记录/2026-11-27-Codex-交接文件读取.md)。

## 2026-11-27 16:09:59 建立统一位置（DSH 记录）

- 事实：桌面根目录的四份基线文件已于 16:06:34 全部迁入本目录，桌面根目录不再有 .txt
- 本目录新增：README.md（四条更新约定）、CHANGELOG.md（本文件）
- DSH-路径清单.txt：修正"配套"指向（原写"桌面 AI四节点总表-v3.txt"，现为本目录内）
- 未改其他三家文件
- 回滚：删除本目录的 README.md 与 CHANGELOG.md 即可；四份基线文件未动内容

## 迁入前的历史（供追溯）

- 15:24 DSH 写 v2 正文；15:47 写 v3；15:49 Codex 在 v2 顶部加核对入口
- 15:56 Codex 把桌面 v2、协作总览.md、Codex 总览移入其 outputs
- 15:57 Codex 全量重写 v3（46 行，删去原 12 条核对清单）
- 15:57-15:58 Grok、Claude 各自重写总览
- 15:59 DSH 重写 DSH-路径清单
- 16:00 DSH 交叉核对四份文件，发现 5 处不一致（Claude 4 处、Grok 2 处引用失效，其中 1 处重叠）
- 16:07 DSH 沉淀 4 条候选经验到 ~/.dsh/experiences/candidates
