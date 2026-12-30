# EN: Tests of Apply-VentoyTheme.ps1 on plain folders. No real disk is touched.
# RU: Тесты Apply-VentoyTheme.ps1 на обычных папках. Настоящие диски не трогаются.
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot
$script = Join-Path $repo 'Apply-VentoyTheme.ps1'
$shell = (Get-Process -Id $PID).Path
$work = Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid())
$bad = 0
function Check([string]$Name, [bool]$Good) {
    if ($Good) { Write-Host "ok   $Name" } else { Write-Host "FAIL $Name"; $script:bad++ }
}
function Invoke-Script { & $shell -NoProfile -File $script @args | Out-Host; $LASTEXITCODE }
$utf8 = New-Object System.Text.UTF8Encoding $false
try {
    $new = Join-Path $work 'new'; $old = Join-Path $work 'with space'; $broken = Join-Path $work 'broken'
    foreach ($d in $new, "$old/ventoy", "$broken/ventoy") { New-Item -ItemType Directory -Force $d | Out-Null }
    $alias = [string][char]0x41C + " & 'x' <y>"
    [IO.File]::WriteAllText("$old/ventoy/ventoy.json", '{"control":[{"VTOY_DEFAULT_MENU_MODE":"1"}],"theme":{"file":"/old/theme.txt"},"menu_alias":[{"image":"/a.iso","alias":"' + $alias + '"}]}', $utf8)
    [IO.File]::WriteAllText("$broken/ventoy/ventoy.json", '{broken', $utf8)

    Check 'new stick' ((Invoke-Script -Path $new) -eq 0)
    $t = (Get-Content -Raw "$new/ventoy/ventoy.json" | ConvertFrom-Json).theme
    Check 'every file named in ventoy.json exists' (@(@($t.file) + @($t.fonts) | Where-Object { -not (Test-Path "$new$_") }).Count -eq 0)
    Check 'all files copied' ((Get-ChildItem "$new/ventoy/p4c-black").Count -eq (Get-ChildItem "$repo/p4c-black").Count)
    Check 'existing settings' ((Invoke-Script -Path $old) -eq 0)
    Check 'second run' ((Invoke-Script -Path $old) -eq 0)
    Check 'no nested copy' (-not (Test-Path "$old/ventoy/p4c-black/p4c-black"))
    $raw = [IO.File]::ReadAllText("$old/ventoy/ventoy.json")
    $c = $raw | ConvertFrom-Json
    Check 'other settings kept' ($c.control[0].VTOY_DEFAULT_MENU_MODE -eq '1' -and $c.menu_alias[0].alias -eq $alias)
    Check 'lists stay lists' ($c.control -is [array] -and $c.menu_alias -is [array])
    Check 'plain characters, no \u codes' ($raw.Contains($alias) -and -not $raw.Contains('\u00'))
    Check 'no byte order mark' ([IO.File]::ReadAllBytes("$old/ventoy/ventoy.json")[0] -eq 123)
    Check 'theme replaced' ($c.theme.file -like '*p4c-black*')
    Check 'damaged ventoy.json is refused' ((Invoke-Script -Path $broken) -eq 1)
    Check 'and left as it was' ([IO.File]::ReadAllText("$broken/ventoy/ventoy.json") -eq '{broken' -and -not (Test-Path "$broken/ventoy/p4c-black"))
    Check 'wrong theme name' ((Invoke-Script -Path $new -Theme '../x') -eq 1)
    Check 'wrong drive letter' ((Invoke-Script -Drive 'abc') -eq 1)
} finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
if ($bad) { exit 1 }
Write-Host 'all passed'
