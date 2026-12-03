<#
  用「受约束的持续授权」替换共享契约 §13.2（保留其余全部内容）。
  必须由「人」运行：.ai-rules 受 shared_rules_write 保护，agent 写不进去。

  做法：按行定位——从 `**13.2 ` 开头那行，到 `**13.3 ` 开头那行之前，整段替换；
  其他行一字不动。备份 → 替换 → 复核（标题数不变、旧句消失、新子条齐全）→ 失败还原。

  用法：
    powershell -NoProfile -ExecutionPolicy Bypass -File "...\apply-contract-13.2.ps1"
    powershell ... -DryRun
#>
param(
  [string]$Contract  = "C:\Users\29845\.ai-rules\SHARED-CONTRACT.md",
  [string]$Replacement = "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\contract\13.2-replacement.md",
  [string]$BackupDir = "E:\deepseek-harness\rules\backups",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

$lines = Get-Content $Contract -Encoding UTF8
$new = (Get-Content $Replacement -Raw -Encoding UTF8).TrimEnd() -split "`r?`n"

$startIdx = -1; $endIdx = -1
for ($i = 0; $i -lt $lines.Count; $i++) {
  if ($startIdx -lt 0 -and $lines[$i] -match '^\*\*13\.2[\s　]') { $startIdx = $i }
  elseif ($startIdx -ge 0 -and $lines[$i] -match '^\*\*13\.3[\s　]') { $endIdx = $i; break }
}
if ($startIdx -lt 0 -or $endIdx -lt 0) { throw "定位失败：找不到 13.2 与 13.3 的边界，未改动。" }

Write-Host ("定位：第 {0} 行 到 第 {1} 行之前（共替换 {2} 行 → {3} 行）" -f ($startIdx+1), ($endIdx+1), ($endIdx-$startIdx), $new.Count)
Write-Host "`n--- 将被替换掉的原文 ---"
$lines[$startIdx..($endIdx-1)] | ForEach-Object { Write-Host ("  " + $_) }
Write-Host "`n--- 将写入的新文（首行 / 末行）---"
Write-Host ("  " + $new[0]); Write-Host ("  " + $new[-1])

if ($DryRun) { Write-Host "`n[dry] 未写入。"; exit 0 }

$hBefore = ($lines | Where-Object { $_ -match '^## \d+\.' }).Count
$merged = @()
if ($startIdx -gt 0) { $merged += $lines[0..($startIdx-1)] }
$merged += $new
$merged += ""
$merged += $lines[$endIdx..($lines.Count-1)]

Write-Host "`n== 备份 =="
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$bak = Join-Path $BackupDir ("SHARED-CONTRACT.md.bak-" + $stamp)
Copy-Item $Contract $bak -Force
Write-Host "备份：$bak"

Write-Host "`n== 写入 =="
[System.IO.File]::WriteAllText($Contract, (($merged -join "`r`n") + "`r`n"), (New-Object System.Text.UTF8Encoding($false)))

Write-Host "`n== 复核 =="
$txt = Get-Content $Contract -Raw -Encoding UTF8
$hAfter = ([regex]::Matches($txt, '(?m)^## \d+\.')).Count
$checks = [ordered]@{
  "章节数不变"        = ($hAfter -eq $hBefore)
  "13.2.1 存在"       = $txt.Contains('**13.2.1')
  "13.2.2 存在"       = $txt.Contains('**13.2.2')
  "13.2.3 存在"       = $txt.Contains('**13.2.3')
  "旧句已消失"        = -not $txt.Contains('仅在用户明确要求为本次范围创建提交时')
  "13.7 仍原样"       = $txt.Contains('向共享库或远端推送按 L4 处理')
}
$ok = $true
foreach ($k in $checks.Keys) { Write-Host ("  {0,-12} {1}" -f $k, $checks[$k]); if (-not $checks[$k]) { $ok = $false } }

if (-not $ok) {
  Write-Host "`n复核失败，正在还原…" -ForegroundColor Red
  Copy-Item $bak $Contract -Force
  Write-Host "已还原：$bak"
  exit 1
}
Write-Host ("`n新文件：{0} B  SHA256 {1}…" -f (Get-Item $Contract).Length, (Get-FileHash $Contract -Algorithm SHA256).Hash.Substring(0,16))
Write-Host "完成。`n回滚：Copy-Item `"$bak`" `"$Contract`" -Force" -ForegroundColor Green
