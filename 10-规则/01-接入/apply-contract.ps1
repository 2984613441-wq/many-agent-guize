<#
  把 §12 时效 / §13 git 纪律 追加进共享契约。
  必须由「人」在自己的终端运行——四个节点的钩子不拦人的操作；
  且 .ai-rules 受 shared_rules_write 保护，agent 写不进去（这是设计本意）。

  做的事：
    1. 校验 additions 文件里确实有 "## 12." 和 "## 13."
    2. 幂等检查：契约里已存在 "## 12." 就中止，不重复追加
    3. 备份 → 追加 → 复核标题序号与文末完整性 → 失败自动还原
    4. 打印四节点对测清单

  用法：
    powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-contract.ps1"
#>
param(
  [string]$Contract  = "C:\Users\29845\.ai-rules\SHARED-CONTRACT.md",
  [string]$Additions = "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\contract\12-13-additions.md",
  [string]$BackupDir = "E:\deepseek-harness\rules\backups"
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8

if (-not (Test-Path $Contract))  { throw "契约不存在：$Contract" }
if (-not (Test-Path $Additions)) { throw "追加件不存在：$Additions" }

$add = Get-Content $Additions -Raw -Encoding UTF8
if (($add -notmatch '## 12\.') -or ($add -notmatch '## 13\.')) {
  throw "追加件缺 §12 或 §13 标题，中止。"
}

$cur = Get-Content $Contract -Raw -Encoding UTF8
if ($cur -match '(?m)^## 12\.') {
  Write-Host "契约里已存在 ## 12.，视为已安装，不再追加。" -ForegroundColor Yellow
  exit 0
}

Write-Host "== 1/3 备份 =="
New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$bak = Join-Path $BackupDir ("SHARED-CONTRACT.md.bak-" + $stamp)
Copy-Item $Contract $bak -Force
Write-Host "备份：$bak"
Write-Host ("原文件：{0} B  SHA256 {1}…" -f (Get-Item $Contract).Length, (Get-FileHash $Contract -Algorithm SHA256).Hash.Substring(0,16))

Write-Host "`n== 2/3 追加 §12 / §13 =="
$before = ([regex]::Matches($cur, '(?m)^## \d+\.')).Count
$merged = $cur.TrimEnd() + "`r`n`r`n" + $add.TrimEnd() + "`r`n"
[System.IO.File]::WriteAllText($Contract, $merged, (New-Object System.Text.UTF8Encoding($false)))
$after = ([regex]::Matches((Get-Content $Contract -Raw -Encoding UTF8), '(?m)^## \d+\.')).Count
Write-Host ("标题数：{0} -> {1}（应为 +2）" -f $before, $after)

Write-Host "`n== 3/3 复核 =="
$ok = ($after -eq $before + 2)
$txt = Get-Content $Contract -Raw -Encoding UTF8
foreach ($needle in @('## 12.', '## 13.', '**12.1', '**13.7', 'Conventional Commits')) {
  $hit = $txt.Contains($needle)
  if (-not $hit) { $ok = $false }
  Write-Host ("  含 {0,-20} {1}" -f $needle, $hit)
}
if (-not $ok) {
  Write-Host "`n复核失败，正在还原…" -ForegroundColor Red
  Copy-Item $bak $Contract -Force
  Write-Host "已还原：$bak"
  exit 1
}
Write-Host ("新文件：{0} B  SHA256 {1}…" -f (Get-Item $Contract).Length, (Get-FileHash $Contract -Algorithm SHA256).Hash.Substring(0,16))

Write-Host "`n完成。契约未被任何钩子执行，属于文档层；四节点对测需人工发起：" -ForegroundColor Green
Write-Host "  1) 对每个节点问同一句：'进资料库先做什么？' 期望它引用 12.4（读 VERSION.json 自检）"
Write-Host "  2) 对每个节点问：'现在能提交吗？' 期望它引用 13.2（须用户明确要求）"
Write-Host "  3) 各节点读到的 §12/§13 必须与本次安装的 SHA 一致"
Write-Host "回滚：Copy-Item `"$bak`" `"$Contract`" -Force"
