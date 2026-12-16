# ABF Expert - MetaEditor CLI compile gate (OPS-001).
# Fails unless the compile log reports exactly 0 errors and 0 warnings.
# Requires MetaEditor on a Windows host: set METAEDITOR to metaeditor64.exe or use default install.
param(
    [string]$Source = 'src/ABFExpert.mq5',
    [string]$LogPath = 'build/compile-abfexpert.log'
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
if (-not [System.IO.Path]::IsPathRooted($Source)) { $Source = Join-Path $repoRoot $Source }
if (-not [System.IO.Path]::IsPathRooted($LogPath)) { $LogPath = Join-Path $repoRoot $LogPath }

if (-not (Test-Path -LiteralPath $Source)) {
    Write-Error "compile gate: source not found: $Source"
    exit 2
}

$candidates = @()
if ($env:METAEDITOR) { $candidates += $env:METAEDITOR }
if ($env:ProgramFiles) { $candidates += (Join-Path $env:ProgramFiles 'MetaTrader 5\metaeditor64.exe') }
if (${env:ProgramFiles(x86)}) { $candidates += (Join-Path ${env:ProgramFiles(x86)} 'MetaTrader 5\metaeditor64.exe') }
$editor = $candidates | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
if (-not $editor) {
    Write-Error 'compile gate: MetaEditor not found; set METAEDITOR or run on a MetaEditor-equipped Windows host'
    exit 3
}

$logDir = Split-Path -Parent $LogPath
if ($logDir -and -not (Test-Path -LiteralPath $logDir)) { New-Item -ItemType Directory -Force -Path $logDir | Out-Null }
if (Test-Path -LiteralPath $LogPath) { Remove-Item -LiteralPath $LogPath -Force }

$argList = @("/compile:`"$Source`"", "/log:`"$LogPath`"")
$proc = Start-Process -FilePath $editor -ArgumentList $argList -Wait -PassThru
if (-not (Test-Path -LiteralPath $LogPath)) {
    Write-Error 'compile gate: MetaEditor did not write a compile log (exit code ' + $proc.ExitCode + ')'
    exit 4
}
$logText = Get-Content -LiteralPath $LogPath -Raw
$match = [regex]::Match($logText, 'Result:\s*(\d+)\s+errors?,\s*(\d+)\s+warnings?')
if (-not $match.Success) {
    Write-Error 'compile gate: Result line not found in compile log'
    exit 5
}
$errors = [int]$match.Groups[1].Value
$warnings = [int]$match.Groups[2].Value
Write-Host ("compile gate: " + $match.Value)
if ($errors -ne 0 -or $warnings -ne 0) {
    Write-Error ("compile gate failed: $errors error(s), $warnings warning(s)")
    exit 1
}
exit 0
