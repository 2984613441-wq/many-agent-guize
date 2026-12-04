<#
  给 Claude Code 的钩子加 "onFailure": "block"（等价 fail-closed）。
  默认值是 "continue"——钩子起不来/超时/输出无效时放行；改成 block 后这些情况都会拦。

  要求：Claude Code v2.1.295 或更高（本机 v2.1.334）。
  由人运行：C:\Users\29845\.claude 受 protected_governance 保护，agent 写不进去。

  用法：
    powershell -NoProfile -ExecutionPolicy Bypass -File "...\apply-claude-failclosed.ps1" -DryRun
    powershell -NoProfile -ExecutionPolicy Bypass -File "...\apply-claude-failclosed.ps1"
#>
param(
  [string]$Settings = "C:\Users\29845\.claude\settings.json",
  [string]$BackupDir = "E:\deepseek-harness\rules\backups",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

if (-not (Test-Path $Settings)) { throw "找不到 $Settings" }
$raw = Get-Content $Settings -Raw -Encoding UTF8
try { $j = $raw | ConvertFrom-Json } catch { throw "settings.json 不是合法 JSON，中止（未改动）" }

$json = $j | ConvertTo-Json -Depth 20
if ($json -notmatch 'hook_adapter\.py') { throw "没找到我们的钩子条目（hook_adapter.py），中止（未改动）" }

# 在 hook 对象层级加 onFailure
$changed = 0
foreach ($grp in @($j.hooks.PreToolUse)) {
  foreach ($h in @($grp.hooks)) {
    if ($h.command -match 'hook_adapter\.py') {
      if ($h.PSObject.Properties.Name -contains 'onFailure') {
        Write-Host ("  已是 " + $h.onFailure + "，跳过")
      } else {
        $h | Add-Member -NotePropertyName onFailure -NotePropertyValue "block" -Force
        $changed++
      }
    }
  }
}
Write-Host ("  将修改 {0} 个条目" -f $changed)
if ($changed -eq 0) { Write-Host "  无需改动"; exit 0 }

if ($DryRun) {
  Write-Host "  [dry] 未写入"
  Write-Host "  预览（我们的条目）:"
  foreach ($grp in @($j.hooks.PreToolUse)) {
    foreach ($h in @($grp.hooks)) {
      if ($h.command -match 'hook_adapter\.py') {
        Write-Host ("    matcher=" + $grp.matcher + "  onFailure=" + $h.onFailure)
      }
    }
  }
  exit 0
}

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$bak = Join-Path $BackupDir ("settings.json.onfailure-bak-" + $stamp)
Copy-Item $Settings $bak -Force
Write-Host ("  备份: " + $bak)

$out = $j | ConvertTo-Json -Depth 20
[System.IO.File]::WriteAllText($Settings, $out, (New-Object System.Text.UTF8Encoding($false)))

# 回读
$chk = Get-Content $Settings -Raw -Encoding UTF8
$ok = $false
try {
  $v = $chk | ConvertFrom-Json
  foreach ($grp in @($v.hooks.PreToolUse)) {
    foreach ($h in @($grp.hooks)) {
      if ($h.command -match 'hook_adapter\.py' -and $h.onFailure -eq 'block') { $ok = $true }
    }
  }
} catch { }
Write-Host ("  回读: JSON 合法=$($null -ne $v)  含 onFailure=block=$ok")
if (-not $ok) {
  Copy-Item $bak $Settings -Force
  Write-Host "  复核失败，已还原" -ForegroundColor Red
  exit 1
}

Write-Host "`n完成。Claude Code 要求 v2.1.295+（本机 v2.1.334 满足）。" -ForegroundColor Green
Write-Host "验证：在 Claude 里执行 git push --dry-run origin main —— 仍应被 external_publish 拒。"
Write-Host "回滚：Copy-Item `"$bak`" `"$Settings`" -Force"
