# Name: Irakiza Blaise
# Student ID: 29289
# Group: I
# Project: MotoTrack
# Purpose: Format the two Phase VI SQL trace files with TKPROF.

param(
    [Parameter(Mandatory = $true)]
    [string]$TraceDirectory,
    [string]$OutputDirectory = 'trace'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$tkprof = Get-Command tkprof -ErrorAction Stop

if (-not (Test-Path -LiteralPath $OutputDirectory)) {
    New-Item -ItemType Directory -Path $OutputDirectory | Out-Null
}

$allowed = Get-ChildItem -LiteralPath $TraceDirectory -File -Filter '*_PHASE6_ALLOWED.trc' |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

$filtered = Get-ChildItem -LiteralPath $TraceDirectory -File -Filter '*_PHASE6_FILTERED.trc' |
    Sort-Object LastWriteTime -Descending |
    Select-Object -First 1

if ($null -eq $allowed -or $null -eq $filtered) {
    throw "Both PHASE6_ALLOWED and PHASE6_FILTERED trace files are required in $TraceDirectory"
}

$allowedOutput = Join-Path $OutputDirectory 'phase6_allowed.prf'
$filteredOutput = Join-Path $OutputDirectory 'phase6_filtered.prf'

& $tkprof.Source $allowed.FullName $allowedOutput 'sort=(exeela,fchela)' 'sys=no'
& $tkprof.Source $filtered.FullName $filteredOutput 'sort=(exeela,fchela)' 'sys=no'

foreach ($output in @($allowedOutput, $filteredOutput)) {
    if (-not (Test-Path -LiteralPath $output)) {
        throw "TKPROF did not create $output"
    }
    $file = Get-Item -LiteralPath $output
    if ($file.Length -eq 0) {
        throw "TKPROF output is empty: $output"
    }
    "Created $output ($($file.Length) bytes)"
}
