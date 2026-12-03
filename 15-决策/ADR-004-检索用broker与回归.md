# ADR-004：检索用 broker：正文索引 + 触发短语 + 回归

- 状态：Accepted（2026-11-30）

## 背景

只看 name+description 的检索在高重叠库上掉点严重；中文 prompt 在英文启发式工具里全 0。需要可解释、可回归的本地检索。

## 决策

- `capability-broker` 检索画像 = 名称 + 中文名 + 描述 + **正文片段**（`registry/bodies.json`）+ **中英触发短语**（`registry/triggers.json`）；
- 触发短语命中按长度加权：英文 ≥8、中文 ≥4 才计；长短语（≥18）额外加分；
- 建立 `scripts/routing_regression.py`，当前 30 条真实说法，必须全过才提交；
- 真实“叫错了”的 prompt 先加进回归，再补 triggers。

## 后果

- 回归从 8 → 20 → 30 条，当前 30/30；
- 已知局限：broker 是检索器不是模型路由模拟器，第三方 skill-issue 仅英文有效。

## 证据

- `registry/triggers.json`（282 条）、`registry/bodies.json`（279 份）；
- 推送 `cdb9720`（30/30）、`b989b70`（16/16）。
