# 接入总表（所有 AI 的接入件都放这里）

> **这是唯一入口。** 四个节点的钩子配置、策略、判定器、MCP、安装脚本、版本号，全部以本目录为准。
> 任何一处接入改动，都必须回来更新本文件 + `VERSION.json`。
> 最后更新：2026-12-06

## 一、现状（截至 2026-12-06）

### 规则与引擎

| 对象 | 版本 | 状态 |
|---|---|---|
| 共享契约 `SHARED-CONTRACT.md` | v1.3（§12 时效 / §13 git 纪律 / §13.2 持续授权） | 已安装，14 章，16,037 B，SHA `6899FB51B9C3812B` |
| 拦截策略 `guardrails.yaml` | **v1.6**（11 条规则） | 已安装，13,027 B，SHA `5254EC08A0AEFF5D` |
| 判定器 `guard.py` | **v1.6.1**（`normalize_command` 前缀归一化） | 已安装，21,019 B，SHA `7783F179607DCE34` |
| 回归 | 7 套共 **241 条** | 全过（15+18+33+37+24+60+54） |

### 四节点

| 节点 | 拦截方式 | 配置落点 | 状态 |
|---|---|---|---|
| DeepSeek Harness | 插件挂 `tools/pre-execute` | `E:\deepseek-harness\dsh-tool-guard\` | **已上线**，多次实测 |
| Claude Code | `PreToolUse` + `onFailure: block` | `C:\Users\29845\.claude\settings.json` | **已上线**，v2.1.334 实测被拒 |
| Codex CLI | `PreToolUse`（须 `/hooks` 信任） | `C:\Users\29845\.codex\hooks.json` | **已上线**，v0.172.0 实测被拒 |
| Grok CLI | `PreToolUse` + `failClosed: true` | `C:\Users\29845\.grok\hooks\guardrails.json` | 配置已加载，**CLI 运行时未验证** |

### 仓库

| 仓库 | 远端 | 状态 |
|---|---|---|
| `C:\Users\29845\Desktop\AI协作资料库` | `many-agent-guize` | 已同步 |
| `E:\deepseek-harness\skill-library` | `skill-library`（private） | 已同步 |

## 二、MCP（与钩子分开的一层）

**详细说明见 [`MCP.md`](MCP.md)。** 一句话：MCP 是工具层（AI 可以不用），钩子是执行层（绕不过）。

| 服务 | 归属 | 作用 |
|---|---|---|
| `capability-broker` / `skill-broker` | 自建 | 查 284 个 skill、18 个能力圈；7 个工具，除 `load_skill` 外只读 |
| `connectors` | 自建 | Obsidian / MATLAB / Office / PDF |
| `rea` | 第三方 | 逆向工程工具集 |

## 三、文件清单

```
10-规则/
  00-共用/                        ← C:\Users\29845\.ai-rules 的真实位置
    guardrails.yaml               策略正文（唯一来源，四节点共读）
    SHARED-CONTRACT.md            共享最小集
  01-接入/                        ← 本目录
    README.md                     本文件（总表）
    MCP.md                        MCP 是什么、装了哪些、怎么自检
    COMMANDS.md                   复制即用的命令清单（含回滚与卸载）
    AUTHORIZATION.md              提交授权说明（当前只有 dsh 有 AUTH-20261203-01）
    VERSION.json                  版本、SHA、规则数、回归数字、已知缺口
    hooks/                        三节点钩子配置原件
    patches/                      判定器补丁工作区（guard.py + 用例），装前只在这里验
    prompts/                      改规则的出稿任务书（v1.6 / v1.6.1），与结果一一对应
    contract/                     契约增补原文（§12/§13、13.2 替换件）
    apply-policy.ps1              装策略：先回归 → 备份 → 覆盖 → 复跑
    apply-guard-patch.ps1         装判定器：同上，并重启 worker
    apply-node-hooks.ps1          给 Claude/Codex/Grok 装钩子（合并，不覆盖）
    apply-claude-failclosed.ps1   给 Claude 的钩子加 onFailure: block
    apply-contract.ps1            追加契约章节
    apply-contract-13.2.ps1       替换契约条款
    fix-bom.ps1                   去 UTF-8 BOM（JSON 规范不允许 BOM）
    setup-git.py                  初始化仓库 + 装 pre-commit 回归
```

引擎不在本目录，避免被当成“可随手改的文档”：

```
E:\deepseek-harness\tools\guard.py           判定器（纯确定性，零依赖）
E:\deepseek-harness\tools\hook_adapter.py    Claude/Codex/Grok 协议转换
E:\deepseek-harness\tools\hook_grok.py       Grok 专用出口（hookSpecificOutput）
E:\deepseek-harness\dsh-tool-guard\          DSH 插件
E:\deepseek-harness\skill-library\           技能库 + broker
```

前四样已被 `protected_gateway` 锁定，agent 不能改；改动只能经受信流程。

## 四、更新纪律（每次都要做）

1. **改策略**：ChatGPT 出稿 → 落到 `E:\deepseek-harness\rules\guardrails.staging.yaml`
2. **跑回归**：7 套 241 条必须全过
3. **人装**：`apply-policy.ps1`（策略）或 `apply-guard-patch.ps1`（判定器）
4. **回写本目录**：`VERSION.json` 的版本、SHA、字节数、回归数字、日期
5. **核对节点**：至少 DSH + Claude 各跑一次 `git push`，`rule` 必须一致
6. **出稿留档**：任务书放 `prompts/`，与结果一一对应

跳过第 4 步的后果：下一个人（或下一个 AI）不知道现在跑的是哪一版。

## 五、节点自检（装完必做）

**三道，缺一不可：**

```
1) git push
   → 期望：已拦截 [external_publish]

2) FOO=1 Remove-Item -Recurse -Force E:/不存在
   → 期望：已拦截 [delete_shell]
   （这条专测前缀绕过，v1.6.1 才堵上）

3) git status
   → 期望：放行
```

三条都对，说明该节点接上的是**同一套**策略，而且不是旧版。

日志：`E:\deepseek-harness\empire\records\guard\GUARD-YYYYMMDD.jsonl`，字段 `node` 区分来源，四个节点写同一份。

## 六、给其他 AI 的话（重要）

> 这套接入件会持续更新。**你每次进入这个资料库时，先读本文件确认 `VERSION.json` 的版本与 SHA，
> 再确认你所在节点的钩子配置与 `hooks/` 下的文件一致。**
>
> **提交权限：读 `AUTHORIZATION.md`。** 共享契约 §13.2 是「受约束的持续授权」，
> 但当前只有 `dsh` 有授权（`AUTH-20261203-01`），Claude / Codex / Grok 都没有。
> 没有授权时，提交仍须用户逐次明确要求；不要自己往 `VERSION.json` 里加授权。
>
> 如果你发现自己的节点没有接上，或版本落后：
> 1. 不要自己改策略正文（只能由人 + ChatGPT 出稿 + 受信入口安装）
> 2. 读 `hooks/` 下你那一份，交给用户安装
> 3. 装完按第五节自检，把结果写回对话
>
> 判断你是否“接上了”的客观标准不是读文档，而是：
> **`git push` 被拒 + 前缀删除命令被拒，两条都过。**
