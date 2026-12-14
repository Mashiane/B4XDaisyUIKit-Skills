<#
.SYNOPSIS
    Verify distribution integrity for B4XDaisyUIKit-Skills.
.DESCRIPTION
    Checks manifests (.claude-plugin/plugin.json, .claude-plugin/marketplace.json,
    plugin.json, skills-registry.json, and JSON corpora), zero UTF-8 BOM hygiene,
    and runs validate-skills.ps1, validate-doc-structure.ps1, check-discovery.ps1 (-RequireGolden),
    check-recipe-drift.ps1, and check-contract.ps1.
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [switch]$CheckFramework,
    [string]$FrameworkFolder = "C:\b4a\workspace\0SithasoDaisyUIKit\B4A"
)

$ErrorActionPreference = "Stop"
$shell = (Get-Process -Id $PID).Path
$failures = New-Object System.Collections.Generic.List[string]

Write-Host "=== B4XDaisyUIKit-Skills verify-dist ===" -ForegroundColor Cyan

$jsonManifests = @(
    ".claude-plugin/plugin.json",
    ".claude-plugin/marketplace.json",
    "plugin.json",
    "skills-registry.json",
    "skills/b4xdaisyuikit/references/component-api.json",
    "skills/b4xdaisyuikit/references/component-events.json",
    "skills/b4xdaisyuikit/references/component-properties.json"
)
foreach ($rel in $jsonManifests) {
    $full = Join-Path $Root $rel
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) {
        $failures.Add("Missing manifest/corpus file: $rel")
        continue
    }
    $bytes = [System.IO.File]::ReadAllBytes($full)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        $failures.Add("UTF-8 BOM found in $rel")
    }
    try {
        [System.IO.File]::ReadAllText($full, [System.Text.UTF8Encoding]::new($false)) | ConvertFrom-Json | Out-Null
    } catch {
        $failures.Add("Invalid JSON in ${rel}: $($_.Exception.Message)")
    }
}

$checks = @(
    @{ Name = "validate-skills.ps1"; Args = @("-RepoRoot", $Root) },
    @{ Name = "validate-doc-structure.ps1"; Args = @("-Root", $Root) },
    @{ Name = "check-discovery.ps1"; Args = @("-Root", $Root, "-RequireGolden") },
    @{ Name = "check-recipe-drift.ps1"; Args = @("-RepoRoot", $Root) },
    @{ Name = "check-contract.ps1"; Args = $(if ($CheckFramework) { @("-Root", $Root, "-FrameworkFolder", $FrameworkFolder) } else { @("-Root", $Root) }) }
)

foreach ($chk in $checks) {
    $scriptPath = Join-Path $Root ("tools\" + $chk.Name)
    & $shell -NoProfile -ExecutionPolicy Bypass -File $scriptPath @($chk.Args)
    if ($LASTEXITCODE -ne 0) {
        $failures.Add("$($chk.Name) failed with exit code $LASTEXITCODE")
    }
}

if ($failures.Count -gt 0) {
    Write-Host "`nFAIL verify-dist ($($failures.Count) issue(s)):" -ForegroundColor Red
    foreach ($f in $failures) { Write-Host "  - $f" -ForegroundColor Red }
    exit 1
}

Write-Host "`nPASS verify-dist: all distribution checks passed." -ForegroundColor Green
exit 0
