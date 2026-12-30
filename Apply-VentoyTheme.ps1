# EN: Puts a black theme on a Ventoy USB stick (Windows).
#   Apply-VentoyTheme.bat               pick the stick from a list
#   Apply-VentoyTheme.bat -Drive F      drive F:
#   Apply-VentoyTheme.bat -Theme NAME   another theme folder next to this script
#   In ventoy.json only the "theme" section changes. ISO files are not touched.
# RU: Ставит чёрную тему на флешку Ventoy (Windows).
#   Apply-VentoyTheme.bat               выбрать флешку из списка
#   Apply-VentoyTheme.bat -Drive F      диск F:
#   Apply-VentoyTheme.bat -Theme ИМЯ    другая папка с темой рядом со скриптом
#   В ventoy.json меняется только раздел "theme". ISO не трогаются.
param(
    [string]$Drive,
    [string]$Path,
    [string]$Theme = 'p4c-black'
)
$ErrorActionPreference = 'Stop'

function Stop-WithMessage([string]$Text) {
    Write-Host $Text -ForegroundColor Red
    exit 1
}

if ($Theme -notmatch '^[A-Za-z0-9_-][A-Za-z0-9._-]*$') { Stop-WithMessage "Wrong theme name: $Theme" }
$source = Join-Path $PSScriptRoot $Theme
if (-not (Test-Path -LiteralPath (Join-Path $source 'ventoy.json'))) { Stop-WithMessage "No such theme next to the script: $Theme" }

if (-not $Path) {
    if (-not $Drive) {
        $found = @(Get-Volume | Where-Object { $_.DriveType -eq 'Removable' -and $_.DriveLetter -and $_.FileSystemLabel -ne 'VTOYEFI' })
        if ($found.Count -eq 0) { Stop-WithMessage 'No removable drives found. Name the drive yourself: -Drive F' }
        Write-Host 'Removable drives:'
        $found | ForEach-Object { Write-Host "  $($_.DriveLetter):  $($_.FileSystemLabel)" }
        $Drive = Read-Host 'Letter of the Ventoy stick'
    }
    $Drive = $Drive.Trim().TrimEnd('\').TrimEnd(':')
    if ($Drive -notmatch '^[A-Za-z]$') { Stop-WithMessage "Wrong drive letter: $Drive" }
    $Path = "${Drive}:\"
    if ((Test-Path -LiteralPath $Path) -and -not (Test-Path -LiteralPath (Join-Path $Path 'ventoy'))) {
        Write-Host "There is no ventoy folder on $Path. It is normal for a new stick, but check the letter." -ForegroundColor Yellow
        if ((Read-Host 'Continue? (y/n)') -ne 'y') { exit 1 }
    }
}
if (-not (Test-Path -LiteralPath $Path)) { Stop-WithMessage "Not found: $Path" }

$target = Join-Path $Path 'ventoy'
$jsonPath = Join-Path $target 'ventoy.json'
$utf8 = New-Object System.Text.UTF8Encoding $false

$config = New-Object PSObject
if (Test-Path -LiteralPath $jsonPath) {
    $text = [IO.File]::ReadAllText($jsonPath)
    if ($text.Trim()) {
        try { $config = $text | ConvertFrom-Json } catch { $config = $null }
        if ($config -isnot [System.Management.Automation.PSCustomObject]) {
            Stop-WithMessage "ventoy.json on the stick is damaged, fix or delete it: $jsonPath"
        }
    }
}

$section = ([IO.File]::ReadAllText((Join-Path $source 'ventoy.json')) | ConvertFrom-Json).theme
$config | Add-Member -NotePropertyName theme -NotePropertyValue $section -Force

$json = ConvertTo-Json -InputObject $config -Depth 30
# EN: Windows PowerShell writes & ' < > as \uXXXX; Ventoy may not decode that in file names
# RU: Windows PowerShell пишет & ' < > как \uXXXX; в именах файлов Ventoy может это не разобрать
$json = [regex]::Replace($json, '(?<!\\)((?:\\\\)*)\\u00(26|27|3c|3e)', {
        param($m) $m.Groups[1].Value + [char][Convert]::ToInt32($m.Groups[2].Value, 16) })

New-Item -ItemType Directory -Path $target -Force | Out-Null
$copy = Join-Path $target $Theme
if (Test-Path -LiteralPath $copy) { Remove-Item -LiteralPath $copy -Recurse -Force }
Copy-Item -LiteralPath $source -Destination $target -Recurse -Force
[IO.File]::WriteAllText($jsonPath, $json + "`n", $utf8)

Write-Host "Done, the theme $Theme is installed in $target" -ForegroundColor Green
Write-Host 'Eject the stick before you pull it out.'
