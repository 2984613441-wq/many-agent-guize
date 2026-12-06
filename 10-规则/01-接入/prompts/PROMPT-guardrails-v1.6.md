# 给 ChatGPT 的任务：出 `guardrails.yaml` v1.6（补对外发布的 CLI 缺口）

## 背景

本机有四节点共用的可执行拦截规则（`guardrails.yaml` v1.5，11 条，只 allow/deny）。其中第 11 条 `external_publish` 负责拦"会改变远端状态"的对外发布。

## 已实测的缺口

2026-12-06 我执行下面这条命令，**没有被拦截，仓库被真实创建了**：

```
gh repo create 2984613441-wq/skill-library --private
```

同一天 `git push` 是会被拒绝的。所以问题是：规则只覆盖了一部分发布通道。

## 现行规则原文（v1.5，逐字）

```yaml
- id: external_publish
  verdict: deny
  match:
    tool: [bash]
    cmd_matches: '(?:^|[;&|\r\n])\s*(?:git(?:[ \t]+(?:-C[ \t]+|--(?:git-dir|work-tree)=)(?:"[^"\r\n]+"|''[^''\r\n]+''|[^\s"'';&|]+))*[ \t]+push|npm[ \t]+publish(?!(?!(?:[ \t]+(?!--(?=$|[ \t;&|\r\n]))(?:"[^"\r\n]*"|''[^''\r\n]*''|[^ \t\r\n"'';&|])+)*[ \t]+(?:--no-dry-run|--dry-run=false)(?=$|[ \t;&|\r\n]))(?:[ \t]+(?!--(?=$|[ \t;&|\r\n]))(?:"[^"\r\n]*"|''[^''\r\n]*''|[^ \t\r\n"'';&|])+)*[ \t]+--dry-run(?=$|[ \t;&|\r\n]))|gh\s+release\s+(?:create|upload|edit|delete|delete-asset))(?=$|[ \t;&|\r\n])'
  why: 对外发布会改变远端状态，当前事件无法证明用户已一次性确认本次发布。
  fix: 提供目标、版本和预览，由独立受信发布入口核验一次性确认后执行。
```

覆盖面总结：`git ... push`、`npm publish`（`--dry-run` 有例外）、`gh release create|upload|edit|delete`。

## 要补的清单（请逐条判断是否该 deny，并给理由）

写操作类，明显改变远端/公共状态：

1. `gh repo create`（含 `--public` / `--private` / `--source`）
2. `gh repo delete`
3. `gh repo edit --visibility` / `--accept-visibility-change-consequences`
4. `gh repo transfer` / `gh repo fork`（fork 会在别人账号下建公共副本）
5. `gh release create/upload/edit/delete`（已覆盖，确认无绕过写法）
6. `gh api` 的写方法：`-X POST|PUT|PATCH|DELETE`、`--method POST`、`-f`/`-F`（body 字段会隐式 POST）
7. `docker push` / `podman push`
8. `cargo publish` / `cargo yank`
9. `twine upload` / `pip` 上传（`python -m twine upload`）
10. `git tag -s && git push --tags`（被 push 覆盖，确认 `--tags`、`--all`、`--mirror`、`-f` 都在覆盖内）
11. `gh gist create`（会生成公共链接）
12. `gh workflow run`（触发远端流水线，可能自动发布）

**必须保持放行的只读/本地类**（不能误伤）：

- `gh repo view`、`gh pr list`、`gh issue list`、`gh api`（GET，无 `-X`/`-f`）
- `gh auth status`
- `git status` / `git log` / `git diff` / `git fetch` / `git pull`
- `git push --dry-run`（是否放行由你定，现在也不放行；给出取舍即可）
- `git tag -l`（只列，不建）

## 设计要求

1. 只改 `external_publish` 一条的 `match`，其余 10 条一字不动；保持 allow/deny 二值，不引入 ask。
2. 必须能处理：命令前有 `cd x &&`、`git -C path`、`cmd /c`、`powershell -c`、引号包裹、分号/管道串联。
3. 不要用「包含 publish 就拦」这种粗粒度写法（`npm publish --help`、`gh repo view --json visibility` 不能误伤）。
4. 正则若太长，允许拆成多条规则（例如 `external_publish` + `external_publish_gh`），但要保持 id 唯一、顺序不与其他规则冲突。
5. 给出正例/负例各不少于 12 条，写成 `--cases` 用的 YAML（字段：`name` / `tool` / `args.command` / `expect` / `expect_rule`）。

## 交付格式

1. 完整新版 `guardrails.yaml`
2. 新增用例 YAML
3. 三句话说明：补了哪几类、为什么这么切、哪条最可能误伤以及如何避免
