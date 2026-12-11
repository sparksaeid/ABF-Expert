<#
.SYNOPSIS
    Creates a redacted copy of the private evidence vault, safe to hand to
    an external model (e.g. Claude chat) for SRS drafting.

.DESCRIPTION
    Raw dumps contain on-chart history label objects (autotrade*) with
    ticket ids / prices / profits from the reference account, license
    countdown texts, and chart screenshots with the license row. The
    redacted copy:
      - drops every autotrade* object row from *_objects.csv
      - replaces PPUI_LIC / PPUI_LIC_BIG text with <redacted>
      - skips all .png screenshots (kept only in the private vault)
      - copies bars CSVs, chartinfo and journal excerpts as-is
    and verifies no autotrade rows / license texts remain. Writes an
    index.json with SHA-256 of every redacted output file.

.PARAMETER Vault
    Private vault root. Default: ..\ABF-Expert-Evidence next to the repo.

.PARAMETER Out
    Redacted output root. Default: ..\ABF-Expert-Evidence-Redacted.
#>
param(
    [string]$Vault = '',
    [string]$Out = ''
)
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSCommandPath))
if ($Vault -eq '') { $Vault = Join-Path (Split-Path $repoRoot -Parent) 'ABF-Expert-Evidence' }
if ($Out -eq '') { $Out = Join-Path (Split-Path $repoRoot -Parent) 'ABF-Expert-Evidence-Redacted' }
if (-not (Test-Path $Vault)) { throw "Vault not found: $Vault" }

New-Item -ItemType Directory -Force $Out | Out-Null
$index = @()
$stats = [ordered]@{ objects_rows_dropped = 0; png_skipped = 0; files_copied = 0 }

Get-ChildItem $Vault -Directory | Where-Object Name -like 'CAP-*' | Sort-Object Name | ForEach-Object {
    $session = $_.Name
    Get-ChildItem $_.FullName -Directory | Sort-Object Name | ForEach-Object {
        $capDir = $_
        $dstDir = Join-Path (Join-Path $Out $session) $capDir.Name
        New-Item -ItemType Directory -Force $dstDir | Out-Null
        Get-ChildItem $capDir.FullName -File | ForEach-Object {
            $srcFile = $_.FullName
            if ($_.Extension -eq '.png') { $stats.png_skipped++; return }
            $dstFile = Join-Path $dstDir $_.Name
            if ($_.Name -like '*_objects.csv') {
                $rows = Import-Csv $srcFile
                $kept = @($rows | Where-Object { $_.name -notlike 'autotrade*' })
                $stats.objects_rows_dropped += ($rows.Count - $kept.Count)
                foreach ($r in $kept) {
                    if ($r.name -in @('PPUI_LIC', 'PPUI_LIC_BIG')) { $r.text = '<redacted>' }
                }
                $kept | Export-Csv $dstFile -NoTypeInformation -Encoding UTF8
            } else {
                Copy-Item $srcFile $dstFile -Force
                $stats.files_copied++
            }
            $index += [ordered]@{
                path = $dstFile.Substring($Out.Length + 1)
                bytes = (Get-Item $dstFile).Length
                sha256 = (Get-FileHash $dstFile -Algorithm SHA256).Hash
            }
        }
    }
    # Session preset .set files (inputs only) are copied by the loop above
    # via the presets subfolder when present as a capture-like directory;
    # manifests are copied at session level below.
    $manifestSrc = Join-Path $_.FullName 'manifest.json'
    if (Test-Path $manifestSrc) {
        Copy-Item $manifestSrc (Join-Path (Join-Path $Out $session) 'manifest.json') -Force
    }
}

$index | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $Out 'index.json') -Encoding UTF8

# Verification: no autotrade rows, no license countdown text.
$bad = Get-ChildItem $Out -Recurse -Filter '*_objects.csv' |
    Select-String -Pattern 'autotrade|License:' -List
if ($bad) { throw "Redaction verification FAILED: $($bad.Path -join ', ')" }

"Redacted copy: $Out"
"files indexed: $($index.Count); autotrade rows dropped: $($stats.objects_rows_dropped); png skipped: $($stats.png_skipped)"
"verification: clean (no autotrade rows, no license texts in redacted objects)"
