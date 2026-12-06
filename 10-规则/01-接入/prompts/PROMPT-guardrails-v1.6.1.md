# 给 ChatGPT 的任务：判定器 v1.6.1（前缀归一化，修系统性绕过）

## 一句话

**任何一个 `VAR=值 ` 前缀就能绕过当前全部 6 条 cmd_matches 规则**。实测证据如下，这不是理论风险。

## 实测（对 v1.6 候选策略，工具 `bash`）

| 命令 | 期望 | 实际 |
|---|---|---|
| `Remove-Item -Recurse -Force C:/x` | deny | deny ✅ |
| `FOO=1 Remove-Item -Recurse -Force C:/x` | deny | **allow** ❌ |
| `env rm -rf C:/x` | deny | **allow** ❌ |
| `Get-Content .env` | deny | deny ✅ |
| `FOO=1 Get-Content .env` | deny | **allow** ❌ |
| `Set-Content .../.ai-rules/guardrails.yaml x` | deny | deny ✅ |
| `FOO=1 Set-Content .../.ai-rules/guardrails.yaml x` | deny | **allow** ❌ |
| `git commit --no-verify -m x` | deny | deny ✅ |
| `FOO=1 git commit --no-verify -m x` | deny | **allow** ❌ |
| `git push` | deny | deny ✅ |
| `FOO=1 git push` | deny | **allow** ❌ |
| `sudo git push` | deny | **allow** ❌ |
| `/usr/bin/git push` | deny | v1.5 漏、v1.6 已修 ✅ |

v1.6 修了绝对路径（`/usr/bin/git push`），但没修前缀。

## 为什么要在判定器里修，而不是给 6 条正则各补一段前缀

1. 规则有 6 条用 `cmd_matches`，逐条补前缀等于把同一段逻辑复制 6 份，以后每条新增规则都要记得再抄一遍。
2. 前缀形态还在变种：`A=1`、`A=1 B=2`、`env A=1`、`sudo`、`command`、`time`、`nice`、`nohup`、`exec`、`xargs`。
3. 真正的语义是"规范化后的命令"，不是"原文字符串"。匹配应当发生在规范化之后。

## 要求：在 `guard.py` 里加一个规范化函数，供所有 `cmd_matches` 规则统一使用

```
def normalize_command(cmd: str) -> tuple[str, list[str]]:
    返回 (归一化后的命令, 被剥掉的前缀片段列表)
```

剥离规则（按顺序、可重复）：

1. 行首空白
2. `VAR=value` 赋值（值可含引号；到空格为止，支持 `VAR=""`）
3. 包装命令：`env`（含 `env -i` / `env VAR=x`）、`sudo`（含 `-u user` / `-E`）、`command`、`exec`、`time`、`nice`、`nohup`、`xargs`（`xargs -0 cmd`）
4. 再次剥离 2，直到不变
5. 保留原始命令用于上报；匹配用归一化结果

约束：

- **不改变 allow/deny 二值模型**，不引入 ask。
- 归一化必须幂等（`f(f(x)) == f(x)`）。
- 报告里的命令文本仍用原文，避免用户看不懂被改写的内容。
- 如果剥离后命令为空（例如整条是赋值），按原文匹配，不要因此放行。
- 不要做变量展开/别名解析（超出范围），只做语法层剥离；这一点要在文档里写明。

## 同样要处理的第二个洞：管道右侧

`echo x | xargs -I{} gh repo create {}` 这类以 `|` 分隔的右侧命令，现行正则的 `(?:^|[;&|\r\n])` 已覆盖一部分，但 `xargs` 会把命令变成参数。请确认：归一化后 `xargs` 被剥掉，剩下 `gh repo create {}`，能命中。

## 验收

1. 上面表格 14 条全部按期望判定。
2. 追加不少于 20 条正例/负例，覆盖：`A=1 B=2`、`env A=1`、`sudo -u root`、`command`、`time`、`nohup`、`xargs`、管道右侧、引号内赋值、`VAR=""`。
3. 原有 187 条用例（15+18+33+37+24+60）不得回归。
4. 给出 `normalize_command` 的完整实现（Python，零第三方依赖，风格与本仓库现有代码一致：`from __future__ import annotations`、纯函数、无 I/O）。

## 交付

1. `normalize_command` 的完整代码 + 它接入 `guard.decide()` 的位置说明
2. 新用例 YAML（字段与现有一致：`name` / `tool` / `args.command` / `expect` / `expect_rule`）
3. 三句话：剥了哪几类、为什么这时不能靠逐条正则、哪类写法仍无法覆盖（要明说）
