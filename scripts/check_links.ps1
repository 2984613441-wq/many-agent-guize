param([string]$Root = "C:\Users\29845\Desktop\AI协作资料库")
$bad = @()
$count = 0
$md = New-Object System.Collections.ArrayList
function Walk($dir) {
    foreach ($i in Get-ChildItem $dir -Force -ErrorAction SilentlyContinue) {
        if ($i.PSIsContainer) {
            if ($i.Attributes -band [IO.FileAttributes]::ReparsePoint) { continue }
            Walk $i.FullName
        } elseif ($i.Extension -eq '.md') {
            [void]$md.Add($i.FullName)
        }
    }
}
Walk $Root
$count = $md.Count
foreach ($f in $md) {
    $text = Get-Content $f -Raw -Encoding UTF8
    foreach ($m in [regex]::Matches($text, '\]\(([^)]+)\)')) {
        $link = $m.Groups[1].Value.Trim()
        if ($link -match '^(https?:|mailto:|#)') { continue }
        $link = ($link -split '#')[0]
        if (-not $link) { continue }
        $dir = Split-Path $f -Parent
        $target = Join-Path $dir $link
        if (-not (Test-Path $target)) {
            $rel = $f.Substring($Root.Length)
            $bad += ("{0} -> {1}" -f $rel, $link)
        }
    }
}
"markdown_files: $count"
"broken_links: $($bad.Count)"
$bad | ForEach-Object { "  $_" }
