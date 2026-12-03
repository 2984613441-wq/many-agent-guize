<#
  安装判定器补丁（v1.4：路径别名归一化）。
  必须由「人」在自己的终端运行——DSH/Claude/Codex/Grok 的钩子不拦人的操作。

  做四件事：
    1. 先在 patches/ 目录用补丁版引擎跑全部 103 条回归，不过就中止（不动线上）
    2. 备份线上 guard.py
    3. 覆盖并复跑回归，失败自动还原
    4. 结束当前 guard worker，使新代码在下次工具调用时生效（无需重启 DSH）

  用法：
    powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-guard-patch.ps1"
#>
param(
  [string]$PatchDir = "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\patches",
  [string]$ToolsDir = "E:\deepseek-harness\tools",
  [string]$Policy   = "C:\Users\29845\.ai-rules\guardrails.yaml",
  [string]$Python   = "C:\Users\29845\AppData\Local\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\python\python.exe"
)

$ErrorActionPreference = "Stop"
$env:PYTHONIOENCODING = "utf-8"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (-not (Test-Path $Python)) { $Python = "python" }

$suites = @(
  @("作者 15", "guardrails-cases.yaml"),
  @("探针 18", "guardrails-probes.yaml"),
  @("v1.2 33", "v12-cases.yaml"),
  @("v1.3 37", "v13-cases.yaml")
)

function Run-All([string]$runnerDir, [string]$casesDir, [string]$label) {
  $ok = $true
  foreach ($s in $suites) {
    $line = (& $Python -B "$runnerDir\test_policy.py" --policy $Policy --cases "$casesDir\$($s[1])" | Select-Object -Last 1)
    Write-Host ("[{0}] {1,-8} {2}" -f $label, $s[0], $line)
    if ("$line" -notmatch '^(\d+)/\1 passed') { $ok = $false }
  }
  return $ok
}

Write-Host "== 1/4 用补丁版引擎预跑回归（不动线上）=="
if (-not (Run-All $PatchDir $PatchDir "patch")) {
  Write-Host "`n中止：补丁版未通过回归，线上 guard.py 未改动。" -ForegroundColor Red
  exit 1
}

Write-Host "`n== 2/4 备份线上 guard.py =="
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$bakDir = "E:\deepseek-harness\rules\backups"
New-Item -ItemType Directory -Force -Path $bakDir | Out-Null
$bak = Join-Path $bakDir "guard.py.bak-$stamp"
Copy-Item "$ToolsDir\guard.py" $bak -Force
Write-Host "备份：$bak"

Write-Host "`n== 3/4 覆盖并复跑 =="
Copy-Item "$PatchDir\guard.py" "$ToolsDir\guard.py" -Force
$sha = (Get-FileHash "$ToolsDir\guard.py" -Algorithm SHA256).Hash
Write-Host ("已写入 guard.py  SHA256 {0}…" -f $sha.Substring(0,16))
if (-not (Run-All $ToolsDir $PatchDir "live")) {
  Write-Host "`n线上回归失败，正在还原…" -ForegroundColor Red
  Copy-Item $bak "$ToolsDir\guard.py" -Force
  Write-Host "已还原：$bak"
  exit 1
}

Write-Host "`n== 4/4 结束旧 worker（新代码下次调用生效）=="
$workers = Get-CimInstance Win32_Process -Filter "Name='python.exe'" |
  Where-Object { $_.CommandLine -match 'guard\.py' -and $_.CommandLine -match '--serve' }
if ($workers) {
  foreach ($w in $workers) {
    Stop-Process -Id $w.ProcessId -Force -ErrorAction SilentlyContinue
    Write-Host ("已结束 worker PID {0}（插件会在下次工具调用时自动重启它）" -f $w.ProcessId)
  }
} else {
  Write-Host "没有正在运行的 worker（下次工具调用会新建）"
}

Write-Host "`n完成。" -ForegroundColor Green
Write-Host "验证："
Write-Host "  1) 在 DSH 里执行 git push —— 仍应被拒（rule=external_publish）"
Write-Host "  2) 用文件工具写 ...\Desktop\AI协作资料库\10-规则\00-共用\_x.md —— 现应被拒（shared_rules_write）"
Write-Host "回滚：Copy-Item `"$bak`" `"$ToolsDir\guard.py`" -Force"
