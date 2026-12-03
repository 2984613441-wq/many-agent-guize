<#
  去掉三个节点配置文件的 UTF-8 BOM，并校验 JSON 仍可解析。
  JSON 规范不允许 BOM；Codex 的 hooks.json 带 BOM 时可能整份被跳过（/hooks 菜单为空）。
  Claude 能容忍 BOM，但统一去掉更安全。

  由人运行：.claude / .codex / .grok 受 protected_governance 保护，agent 写不进去。

  用法：
    powershell -NoProfile -ExecutionPolicy Bypass -File "...\fix-bom.ps1"
    powershell ... -DryRun
#>
param(
  [string]$BackupDir = "E:\deepseek-harness\rules\backups",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

$targets = @(
  "C:\Users\29845\.claude\settings.json",
  "C:\Users\29845\.codex\hooks.json",
  "C:\Users\29845\.grok\hooks\guardrails.json"
)

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

foreach ($p in $targets) {
  Write-Host ("`n=== {0} ===" -f $p)
  if (-not (Test-Path $p)) { Write-Host "  缺失，跳过"; continue }

  $bytes = [System.IO.File]::ReadAllBytes($p)
  $hasBom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
  Write-Host ("  当前: {0} B, BOM={1}" -f $bytes.Length, $hasBom)

  if (-not $hasBom) { Write-Host "  无 BOM，无需处理"; continue }
  if ($DryRun) { Write-Host "  [dry] 将去掉 BOM 并写回"; continue }

  $bak = Join-Path $BackupDir ("{0}.bom-bak-{1}" -f (Split-Path $p -Leaf), $stamp)
  Copy-Item $p $bak -Force
  Write-Host ("  备份: {0}" -f $bak)

  $text = [System.Text.Encoding]::UTF8.GetString($bytes).TrimStart([char]0xFEFF)
  [System.IO.File]::WriteAllText($p, $text, $utf8NoBom)

  $newBytes = [System.IO.File]::ReadAllBytes($p)
  $stillBom = ($newBytes.Length -ge 3 -and $newBytes[0] -eq 0xEF -and $newBytes[1] -eq 0xBB -and $newBytes[2] -eq 0xBF)
  $valid = $true
  try { $null = ($text | ConvertFrom-Json) } catch { $valid = $false }
  Write-Host ("  写入后: {0} B, BOM={1}, JSON 合法={2}" -f $newBytes.Length, $stillBom, $valid)
  if ($stillBom -or -not $valid) {
    Write-Host "  异常，正在还原…" -ForegroundColor Red
    Copy-Item $bak $p -Force
    Write-Host "  已还原"
  }
}

Write-Host "`n=== 完成 ==="
Write-Host "下一步（安全测试，不用真 push）："
Write-Host "  Codex 里执行 /hooks  —— PreToolUse 现在应能看到 hook_adapter.py 条目，标记信任"
Write-Host "  各节点执行：git push --dry-run origin main"
Write-Host "    → 期望仍被拒（external_publish）；--dry-run 即使漏拦也不会真的推送"
