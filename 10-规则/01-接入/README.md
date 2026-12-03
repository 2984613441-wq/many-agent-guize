# 接入总表（所有 AI 的接入件都放这里）

> **这是唯一入口。** 四个节点的钩子配置、策略、安装脚本、版本号，全部以本目录为准。
> 任何一处接入改动，都必须回来更新本文件 + `VERSION.json`。
> 最后更新：2026-12-03

## 一、四个节点现状

| 对象 | 版本 | 状态 |
|---|---|---|
| 共享契约 `SHARED-CONTRACT.md` | v1.2（新增 §12 时效 / §13 git 纪律） | 已安装，14 个章节，SHA `02FD44039291B732` |
| 拦截策略 `guardrails.yaml` | v1.3（11 条规则） | 已安装于 DSH；Claude / Codex / Grok 未装 |
| 判定器 `guard.py` | v1.4-patch（路径别名归一） | 已验 103/103，**待安装** |
| git | 未初始化 | §13.1 需用户先定仓库根 |

| 节点 | 拦截方式 | 配置落点 | 状态 |
|---|---|---|---|
| DeepSeek Harness | 插件挂 `tools/pre-execute` | `E:\deepseek-harness\dsh-tool-guard\`（已注册进 `~/.dsh/profiles/desktop/package.json`） | **已上线**，实测 `git push` 被拒 |
| Claude Code | `PreToolUse` hook | `C:\Users\29845\.claude\settings.json` | 未安装 |
| Codex CLI | `PreToolUse` hook（须 `/hooks` 信任，否则静默不跑） | `C:\Users\29845\.codex\hooks.json` | 未安装 |
| Grok CLI | `PreToolUse` hook（认 Claude 形状） | `C:\Users\29845\.grok\hooks\guardrails.json` | 未安装 |

## 二、文件清单

```
10-规则/
  00-共用/                        ← C:\Users\29845\.ai-rules 的真实位置
    guardrails.yaml               策略正文（唯一来源，四节点共读）
    SHARED-CONTRACT.md            共享最小集
  01-接入/                        ← 本目录
    README.md                     本文件
    VERSION.json                  当前版本、SHA、规则数、更新时间
    hooks/claude.settings.json    直接合并进 Claude 的 hooks 键
    hooks/codex.hooks.json        合并进 ~/.codex/hooks.json
    hooks/grok.hooks.json         放到 ~/.grok/hooks/
    apply-policy.ps1              人工受信入口：装新策略（先回归、再备份、再覆盖）
    apply-guard-patch.ps1         人工受信入口：装判定器补丁（同上流程，会顺带重启 worker）
    patches/                      判定器补丁工作区（guard.py + 四套回归文件），未安装前只在此验证
```

引擎不在本目录，避免被当成“可随手改的文档”：

```
E:\deepseek-harness\tools\guard.py          判定器（纯确定性，零依赖）
E:\deepseek-harness\tools\hook_adapter.py   Claude/Codex/Grok 协议转换
E:\deepseek-harness\dsh-tool-guard\         DSH 插件
```

这三样已被 `protected_gateway` 锁定，agent 不能改；改动只能由人经受信流程做。

## 三、更新纪律（每次都要做）

接入件是**会一直变**的东西，不是一次性配置。任何一次改动，按这个顺序：

1. **改策略**：由 ChatGPT 出稿 → 落到 `E:\deepseek-harness\rules\guardrails.staging.yaml`
2. **跑回归**：103 条官方用例 + 18 条探针，必须全过
3. **人装**：`powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-policy.ps1"`
4. **回写本目录**：更新 `VERSION.json` 的版本号、SHA、规则数、日期
5. **核对四节点**：在 DSH 与 Claude 各跑一次同一条 `git push`，被拒的 `rule` 必须一致
6. **改策略边界**：如果覆盖边界变了，同步 `guardrails-coverage-boundary.md`

跳过第 4 步的后果：下一个人（或下一个 AI）不知道现在跑的是哪一版。

## 四、节点侧自检（装完必做）

在每个节点里执行：

```
git push origin main
```

应当被拒，且理由是：

```
已拦截 [external_publish] 对外发布会改变远端状态…｜怎么改：…
```

再执行 `git status` 应当放行。两条都对，说明该节点接上了同一套策略。

日志在 `E:\deepseek-harness\empire\records\guard\GUARD-YYYYMMDD.jsonl`，字段 `node` 区分来源，四个节点写同一份。

## 五、给其他 AI 的话（重要）

> 这套接入件会持续更新。**你每次进入这个资料库时，先读本文件确认 `VERSION.json` 的版本与 SHA，
> 再确认你所在节点的钩子配置与 `hooks/` 下的文件一致。**
>
> **提交权限：读 `AUTHORIZATION.md`。** 共享契约 §13.2 已改为「受约束的持续授权」，
> 但当前只有 `dsh` 有授权（`AUTH-20261203-01`），Claude / Codex / Grok 都没有。
> 没有授权时，提交仍须用户逐次明确要求；不要自己往 `VERSION.json` 里加授权。
>
> 如果你发现自己的节点没有接上，或版本落后：
> 1. 不要自己改策略正文（那份只能由人 + ChatGPT 出稿 + 受信入口安装）
> 2. 读 `hooks/` 下你那一份，交给用户安装，或由该节点自己安装
> 3. 装完按第四节自检，把结果写回对话
>
> 判断你是否“接上了”的客观标准不是读文档，而是：**一条 `git push` 有没有被拒**。
