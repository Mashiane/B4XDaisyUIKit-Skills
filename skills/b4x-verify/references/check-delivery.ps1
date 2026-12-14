<#
.SYNOPSIS
    Delivery gate for a B4XDaisyUIKit app. The only authority over "delivered".
.DESCRIPTION
    Reads <AppFolder>/.agent/DELIVERY.json (written by run-pipeline.ps1) and
    decides whether the app may be called delivered.

    Exit codes: 0 = DELIVERABLE, 1 = NOT DELIVERABLE, 2 = bad arguments.
#>
param(
    [string]$AppFolder = "",
    [string]$EvidencePath = "",
    [switch]$Json
)

$ErrorActionPreference = "Stop"

if (-not $AppFolder) {
    [Console]::Error.WriteLine("Usage: check-delivery.ps1 -AppFolder <path> [-EvidencePath <path>] [-Json]")
    exit 2
}
if (-not (Test-Path -LiteralPath $AppFolder -PathType Container)) {
    [Console]::Error.WriteLine("App folder not found: $AppFolder")
    exit 2
}

$modulePath = Join-Path $PSScriptRoot "lib\Evidence.psm1"
if (-not (Test-Path -LiteralPath $modulePath)) {
    [Console]::Error.WriteLine("Evidence module not found: $modulePath")
    exit 2
}
Import-Module $modulePath -Force

$appPath = (Resolve-Path -LiteralPath $AppFolder).Path
$result = Test-DeliveryValidity -AppPath $appPath -EvidencePath $EvidencePath

if ($Json) {
    $result | ConvertTo-Json -Depth 5
    exit $result.exitCode
}

$app = Split-Path -Leaf $appPath
$shortDigest = if ($result.digest) { $result.digest.Substring(0, [Math]::Min(12, $result.digest.Length)) } else { 'none' }

if ($result.exitCode -eq 0) {
    Write-Host "DELIVERABLE: $app (G0-G8 PASS, digest $shortDigest)" -ForegroundColor Green
} else {
    Write-Host "NOT DELIVERABLE: $app ($($result.verdict), digest $shortDigest)" -ForegroundColor Red
    foreach ($reason in @($result.reasons)) {
        if ($reason) { Write-Host "  - $reason" -ForegroundColor Yellow }
    }
}

exit $result.exitCode
