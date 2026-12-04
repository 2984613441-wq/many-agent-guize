<#
  把三个非 DSH 节点接入同一套 guardrails。
  必须由「人」运行：.claude / .codex / .grok 受 protected_governance 保护，
  agent 写入会被自己的钩子拒绝（设计本意），也符合 ADR-005「各节点治理文件各自维护」。

  做的事（每个节点）：备份原文件 → 合并 hooks.PreToolUse（保留其他键）→ 回读校验 JSON
  不做的事：不删除、不覆盖无关配置、不改其他键。

  用法：
    powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\29845\Desktop\AI协作资料库\10-规则\01-接入\apply-node-hooks.ps1"
    powershell ... -DryRun        # 只看会改什么
#>
param(
  [string]$Python = "C:\Users\29845\AppData\Local\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\python\python.exe",
  [string]$Adapter = "E:/deepseek-harness/tools/hook_adapter.py",
  [string]$BackupDir = "E:\deepseek-harness\rules\backups",
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (-not (Test-Path $Python)) { $Python = "python" }
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"

function New-HookEntry([string]$node, [string]$Script = "hook_adapter.py", [switch]$FailClosed) {
  $cmd = '"{0}" -B "{1}" --node {2}' -f ($Python -replace '\\','/'), "E:/deepseek-harness/tools/$Script", $node
  $e = @{ type = "command"; command = $cmd; timeout = 10 }
  # Grok 的钩子默认 fail-open（崩溃/超时=放行）；作为安全边界必须显式改为 fail-closed
  if ($FailClosed) { $e["failClosed"] = $true }
  return $e
}

function Install-Node {
  param([string]$Name, [string]$Path, [string]$NodeKey, [string]$Script = "hook_adapter.py", [switch]$FailClosed, [switch]$CreateOnly)

  Write-Host ("`n=== {0} ===" -f $Name)
  Write-Host ("  配置: {0}" -f $Path)

  $dir = Split-Path $Path -Parent
  if (-not (Test-Path $dir)) {
    if ($DryRun) { Write-Host "  [dry] 将创建目录 $dir"; return }
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
  }

  $entry = New-HookEntry $NodeKey $Script -FailClosed:$FailClosed
  if ($CreateOnly -or -not (Test-Path $Path)) {
    if (Test-Path $Path) {
      $bak0 = Join-Path $BackupDir ("{0}.{1}.bak-{2}" -f (Split-Path $Path -Leaf), $Name, $stamp)
      Copy-Item $Path $bak0 -Force
      Write-Host ("  备份: {0}" -f $bak0)
    }
    $obj = [ordered]@{ hooks = [ordered]@{ PreToolUse = @(
      [ordered]@{ matcher = "*"; hooks = @($entry) }
    ) } }
    if ($DryRun) { Write-Host "  [dry] 将新建文件并写入 hooks.PreToolUse"; return }
    $json = ($obj | ConvertTo-Json -Depth 8)
    [System.IO.File]::WriteAllText($Path, $json, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "  已新建"
  } else {
    Copy-Item $Path (Join-Path $BackupDir ("{0}.{1}.bak-{2}" -f (Split-Path $Path -Leaf), $Name, $stamp)) -Force
    $raw = Get-Content $Path -Raw -Encoding UTF8
    try { $j = $raw | ConvertFrom-Json } catch { throw "$Name 原配置不是合法 JSON，已中止（未改动）" }

    if (-not $j.PSObject.Properties.Name.Contains("hooks")) {
      $j | Add-Member -NotePropertyName hooks -NotePropertyValue ([pscustomobject]@{}) -Force
    }
    if (-not $j.hooks.PSObject.Properties.Name.Contains("PreToolUse")) {
      $j.hooks | Add-Member -NotePropertyName PreToolUse -NotePropertyValue @() -Force
    }
    $exists = @($j.hooks.PreToolUse) | Where-Object {
      ($_.hooks | ConvertTo-Json -Compress) -match 'hook_adapter\.py'
    }
    if ($exists) {
      Write-Host "  已存在 hook_adapter 条目，跳过（不重复添加）"
      return
    }
    $j.hooks.PreToolUse = @($j.hooks.PreToolUse) + @([pscustomobject]@{ matcher = "*"; hooks = @($entry) })

    if ($DryRun) { Write-Host "  [dry] 将合并 1 个 PreToolUse 条目"; return }
    $json = ($j | ConvertTo-Json -Depth 10)
    [System.IO.File]::WriteAllText($Path, $json, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "  已合并"
  }

  # 回读校验
  $check = (Get-Content $Path -Raw -Encoding UTF8 | ConvertFrom-Json)
  $hit = ($check | ConvertTo-Json -Depth 10 -Compress) -match 'hook_adapter\.py'
  Write-Host ("  回读: JSON 可解析={0}  含 hook_adapter={1}" -f ($null -ne $check), $hit)
}

New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null

Install-Node -Name "claude" -Path "C:\Users\29845\.claude\settings.json"       -NodeKey "claude"
Install-Node -Name "codex"  -Path "C:\Users\29845\.codex\hooks.json"            -NodeKey "codex"
Install-Node -Name "grok"   -Path "C:\Users\29845\.grok\hooks\guardrails.json" -NodeKey "grok" -Script "hook_grok.py" -FailClosed -CreateOnly

Write-Host "`n=== 装完后的自检（每个节点各跑一次）==="
Write-Host "  1) Claude Code: 让它在终端执行 `git push`  —— 应看到「已拦截 [external_publish] …」"
Write-Host "  2) Codex CLI : 先执行 /hooks 审查并信任该钩子，再执行 `git push` —— 未信任则静默不生效"
Write-Host "  3) Grok CLI  : 执行 `git push` —— 应看到同样的拒绝理由"
Write-Host "  4) 三个节点被拒的 rule 字段必须与 DSH 一致（external_publish）"
Write-Host "`n回滚：各文件旁边的 .bak-$stamp 覆盖回去即可。"
