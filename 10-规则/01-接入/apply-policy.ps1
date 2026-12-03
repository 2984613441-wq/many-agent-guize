<#
  人工受信入口：把 staging 策略装到正式位置。
  必须由「人」在自己的终端里运行——DSH / Claude / Codex / Grok 的钩子不拦人的操作。

  流程固定为：先对 staging 跑两套回归 → 全过才备份并覆盖 → 再对正式件复跑。
  任何一步失败都中止，不写盘。

  用法：
    powershell -NoProfile -File E:\deepseek-harness\tools\apply-policy.ps1
    powershell -NoProfile -File E:\deepseek-harness\tools\apply-policy.ps1 -Staging E:\deepseek-harness\rules\guardrails.staging.yaml
#>
param(
  [string]$Staging = "E:\deepseek-harness\rules\guardrails.staging.yaml",
  [string]$Target = "C:\Users\29845\.ai-rules\guardrails.yaml",
  [string]$Python = "C:\Users\29845\AppData\Local\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\python\python.exe",
  [string]$Tools = "E:\deepseek-harness\tools"
)

$ErrorActionPreference = "Stop"
$env:PYTHONIOENCODING = "utf-8"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

if (-not (Test-Path $Python)) { $Python = "python" }
if (-not (Test-Path $Staging)) { throw "staging 不存在：$Staging" }

function Run-Suites([string]$policy, [string]$label) {
  $a = & $Python -B "$Tools\test_policy.py" --policy $policy
  $b = & $Python -B "$Tools\test_policy.py" --policy $policy --cases "$Tools\guardrails-probes.yaml"
  $aLast = ($a | Select-Object -Last 1)
  $bLast = ($b | Select-Object -Last 1)
  Write-Host "[$label] 作者用例 $aLast"
  Write-Host "[$label] 助手探针 $bLast"
  $ok = $true
  foreach ($line in @($aLast, $bLast)) {
    if ("$line" -notmatch '^(\d+)/\1 passed') { $ok = $false }
  }
  return $ok
}

Write-Host "== 1/3 对 staging 预跑回归 =="
if (-not (Run-Suites $Staging "staging")) {
  Write-Host "`n中止：staging 未通过回归，正式件未改动。" -ForegroundColor Red
  exit 1
}

Write-Host "`n== 2/3 备份并覆盖 =="
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$bak = "$Target.bak-$stamp"
if (Test-Path $Target) {
  Copy-Item $Target $bak -Force
  Write-Host "备份：$bak"
}
Copy-Item $Staging $Target -Force
$len = (Get-Item $Target).Length
$sha = (Get-FileHash $Target -Algorithm SHA256).Hash
Write-Host "已写入：$Target  ($len B, SHA256 $($sha.Substring(0,16))…)"

Write-Host "`n== 3/3 对正式件复跑 =="
if (-not (Run-Suites $Target "target")) {
  Write-Host "`n正式件回归失败，正在回滚…" -ForegroundColor Red
  if ($bak -and (Test-Path $bak)) { Copy-Item $bak $Target -Force }
  Write-Host "已回滚到 $bak"
  exit 1
}

Write-Host "`n完成。判定器按 mtime 热加载，无需重启任何节点。" -ForegroundColor Green
Write-Host "回滚命令：Copy-Item `"$bak`" `"$Target`" -Force"
