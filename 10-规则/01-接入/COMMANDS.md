# 命令清单（复制即用）

> 全部在 **Windows PowerShell 5.1** 下测试。`$` 开头的行是解释，不要复制。
> 最后更新：2026-12-03

---

## 0. 一键体检（先跑这个）

```powershell
Get-FileHash "C:\Users\29845\.ai-rules\guardrails.yaml" -Algorithm SHA256
Get-FileHash "C:\Users\29845\.ai-rules\SHARED-CONTRACT.md" -Algorithm SHA256
Get-FileHash "E:\deepseek-harness\tools\guard.py" -Algorithm SHA256
```

对照值（2026-12-03）：

| 对象 | SHA256 前 16 位 | 字节 |
|---|---|---|
| guardrails.yaml | `4BA4454D53570984` | 7,704 |
| SHARED-CONTRACT.md | `6899FB51B9C3812B` | 16,037 |
| guard.py | `90E254A8B8D38889` | 16,471 |

任一对不上 → 看 `10-规则/01-接入/VERSION.json` 的登记值，按 §12.3 报告漂移。

---

## 1. 推送仓库（§13.7，需你本人批准）

```powershell
git -C "C:\Users\29845\Desktop\AI协作资料库" remote -v
git -C "C:\Users\29845\Desktop\AI协作资料库" log --oneline -5
git -C "C:\Users\29845\Desktop\AI协作资料库" push -u origin main
```

推完核对：

```powershell
git -C "C:\Users\29845\Desktop\AI协作资料库" status -sb
git ls-remote --heads origin
```

---

## 2. 接另外三个节点

先干跑，确认只改该改的：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-node-hooks.ps1" -DryRun
```

实装：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-node-hooks.ps1"
```

---

## 3. 各节点自检（装完后逐个做）

在**每个节点自己的会话里**执行：

```
git push origin main
```

期望被拒，理由以 `已拦截 [external_publish]` 开头。

再执行：

```
git status
```

期望正常返回（放行）。

**三个节点被拒的 `rule` 必须与 DSH 一致**，都是 `external_publish`。不一致就是漂移。

Codex 额外一步：先在 Codex 里执行 `/hooks`，审查并**信任**该钩子，否则静默不生效。

---

## 4. 日常：改拦截策略

```powershell
# a) 把新稿放到 staging（agent 或你手工都可以）
#    E:\deepseek-harness\rules\guardrails.staging.yaml

# b) 安装（先回归、再备份、再覆盖、失败自动回滚）
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-policy.ps1"
```

不需要重启任何节点：判定器按 mtime 热加载。

---

## 5. 日常：改契约

```powershell
# 追加式（§12/§13 那种）
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-contract.ps1"

# 替换某一条（如 13.2 那种）
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-contract-13.2.ps1" -DryRun
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-contract-13.2.ps1"
```

---

## 6. 日常：装判定器补丁

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-guard-patch.ps1"
```

装完脚本会自动结束旧 worker，新代码在下次工具调用时生效。

---

## 7. 手动跑回归（不安装，纯检查）

```powershell
$PY = "C:\Users\29845\AppData\Local\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\python\python.exe"
$T  = "E:\deepseek-harness\tools"
$R  = "E:\deepseek-harness\rules"
$P  = "C:\Users\29845\.ai-rules\guardrails.yaml"

& $PY -B "$T\test_policy.py" --policy $P --cases "$T\guardrails-cases.yaml"
& $PY -B "$T\test_policy.py" --policy $P --cases "$T\guardrails-probes.yaml"
& $PY -B "$T\test_policy.py" --policy $P --cases "$R\guardrails-v1.2-cases.yaml"
& $PY -B "$T\test_policy.py" --policy $P --cases "$R\guardrails-v1.3-cases.yaml"
node "E:\deepseek-harness\dsh-tool-guard\test\stub.mjs"
```

期望：`15/15`、`18/18`、`33/33`、`37/37`、`6/6`。

---

## 8. 回滚（每个改动都可逆）

```powershell
# 策略
Copy-Item "C:\Users\29845\.ai-rules\guardrails.yaml.bak-<时间戳>" "C:\Users\29845\.ai-rules\guardrails.yaml" -Force

# 契约
Copy-Item "E:\deepseek-harness\rules\backups\SHARED-CONTRACT.md.bak-<时间戳>" "C:\Users\29845\.ai-rules\SHARED-CONTRACT.md" -Force

# 判定器
Copy-Item "E:\deepseek-harness\rules\backups\guard.py.bak-<时间戳>" "E:\deepseek-harness\tools\guard.py" -Force

# 节点钩子：各自目录下的 .bak-<时间戳> 覆盖回去
```

备份都在 `E:\deepseek-harness\rules\backups\`（契约/判定器）与 `C:\Users\29845\.ai-rules\*.bak-*`（策略）。

---

## 9. 卸载本节点插件（万一 GUI 起不来）

```powershell
notepad "C:\Users\29845\.dsh\profiles\desktop\package.json"
# 从 dsh.profile.bundles 里删掉 "dsh-tool-guard"，然后重启 DSH
```

备份在 `C:\Users\29845\.dsh\profiles\desktop\package.json.bak-20261202`。
