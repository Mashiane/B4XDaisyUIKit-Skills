<#
.SYNOPSIS
    B4XDaisyUIKit First-Time-Right Delivery Pipeline Runner (G0 -> G8).
.DESCRIPTION
    Executes the G0-G8 gate chain sequentially and writes machine evidence to
    <AppFolder>/.agent/DELIVERY.json via Evidence.psm1.

    Only check-delivery.ps1 exiting 0 certifies the app as DELIVERABLE.
#>
param(
    [Parameter(Mandatory = $true)][string]$AppFolder,
    [string]$DeviceId = "",
    [switch]$SkipBuild,
    [switch]$SkipDevice,
    [switch]$ContractOnly,
    [bool]$StopOnFail = $true,
    [string]$EvidenceOut = ""
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path
$appPath = (Resolve-Path -LiteralPath $AppFolder).Path
$verifyDir = Join-Path $root "skills\b4x-verify\references"
$evidenceModule = Join-Path $verifyDir "lib\Evidence.psm1"
$shell = (Get-Process -Id $PID).Path

Import-Module $evidenceModule -Force

$suiteVersion = 'unknown'
$pluginJson = Join-Path $root 'plugin.json'
if (Test-Path -LiteralPath $pluginJson) {
    try { $suiteVersion = (Get-Content -LiteralPath $pluginJson -Raw | ConvertFrom-Json).version } catch { }
}

$evidencePath = Initialize-Delivery -AppPath $appPath -SuiteVersion $suiteVersion -EvidencePath $EvidenceOut

function Report-Gate {
    param(
        [string]$Gate,
        [string]$Name,
        [string]$Status,
        [string]$Details,
        [string]$Script = "",
        $ExitCode = $null,
        [string[]]$Evidence = @()
    )
    Write-Host "[$Gate] $Name : $Status ($Details)"
    Update-DeliveryGate -EvidencePath $evidencePath -Id $Gate -Status $Status -Script $Script -ExitCode $ExitCode -Evidence $Evidence
    if ($Status -eq "FAIL" -and $StopOnFail) {
        $digest = Get-SourceDigest -AppPath $appPath
        $overall = Complete-Delivery -EvidencePath $evidencePath -Digest $digest
        Write-Host "PIPELINE HALTED at [$Gate]. Overall: $overall" -ForegroundColor Red
        exit 1
    }
}

function Invoke-PS([string]$ScriptPath, [string[]]$ScriptArgs) {
    & $shell -NoProfile -ExecutionPolicy Bypass -File $ScriptPath @ScriptArgs
    return $LASTEXITCODE
}

# G0: Contract gate
$buildIdx = Join-Path $verifyDir "build-contract-index.ps1"
$verifyContract = Join-Path $verifyDir "verify-contract.ps1"
$ec0 = Invoke-PS $buildIdx @('-AppFolder', $appPath)
if ($ec0 -eq 0) { $ec0 = Invoke-PS $verifyContract @('-AppFolder', $appPath) }
Report-Gate "G0" "Contract Gate" $(if ($ec0 -eq 0) { "PASS" } else { "FAIL" }) "Contract index & schema" -Script "verify-contract.ps1" -ExitCode $ec0 -Evidence @("contract/contract.index.json")

if ($ContractOnly) {
    $digest = Get-SourceDigest -AppPath $appPath
    Complete-Delivery -EvidencePath $evidencePath -Digest $digest | Out-Null
    exit 0
}

# G1: Bootstrap / project structure
$b4a = Get-ChildItem -LiteralPath $appPath -Filter "*.b4a" -File -ErrorAction SilentlyContinue | Select-Object -First 1
$mainPage = Join-Path $appPath "B4XMainPage.bas"
$g1Pass = ($null -ne $b4a) -and (Test-Path -LiteralPath $mainPage -PathType Leaf)
Report-Gate "G1" "Bootstrap Structure" $(if ($g1Pass) { "PASS" } else { "FAIL" }) "B4A project + B4XMainPage.bas" -Script "run-pipeline.ps1" -ExitCode $(if ($g1Pass) { 0 } else { 1 }) -Evidence @("B4XMainPage.bas")

# G2: Application manifest
$buildManifest = Join-Path $verifyDir "build-manifest.ps1"
$ec2 = Invoke-PS $buildManifest @('-AppFolder', $appPath)
Report-Gate "G2" "Application Manifest" $(if ($ec2 -eq 0) { "PASS" } else { "FAIL" }) "Component provenance manifest" -Script "build-manifest.ps1" -ExitCode $ec2 -Evidence @(".agent/application-manifest.json")

# G3: Static integrity (pre-scan + verify-conformance + IME static)
$preScan = Join-Path $verifyDir "pre-scan.ps1"
$verifyConf = Join-Path $verifyDir "verify-conformance.ps1"
$verifyIme = Join-Path $verifyDir "verify-ime-forms.ps1"
$ec3 = Invoke-PS $preScan @('-AppFolder', $appPath)
if ($ec3 -eq 0) { $ec3 = Invoke-PS $verifyConf @('-AppFolder', $appPath) }
if ($ec3 -eq 0 -and (Test-Path -LiteralPath $verifyIme)) { $ec3 = Invoke-PS $verifyIme @('-AppFolder', $appPath, '-Phase', 'Static') }
Report-Gate "G3" "Static Integrity" $(if ($ec3 -eq 0) { "PASS" } else { "FAIL" }) "pre-scan + verify-conformance + IME static" -Script "verify-conformance.ps1" -ExitCode $ec3

# G4: Build & install
if ($SkipBuild) {
    Report-Gate "G4" "Build & Install" "NOT RUN" "Skipped via -SkipBuild" -Script "install.ps1"
} else {
    $installScript = Join-Path $appPath "install.ps1"
    if (Test-Path -LiteralPath $installScript) {
        $iArgs = if ($DeviceId) { @('-DeviceId', $DeviceId) } else { @() }
        $ec4 = Invoke-PS $installScript $iArgs
        Report-Gate "G4" "Build & Install" $(if ($ec4 -eq 0) { "PASS" } else { "FAIL" }) "B4ABuilder compile & APK install" -Script "install.ps1" -ExitCode $ec4
    } else {
        Report-Gate "G4" "Build & Install" "BLOCKED" "install.ps1 not found in $appPath" -Script "install.ps1"
    }
}

# G5: Runtime device verification + IME runtime
if ($SkipDevice) {
    Report-Gate "G5" "Device Runtime" "NOT RUN" "Skipped via -SkipDevice" -Script "verify-ime-forms.ps1"
} else {
    $ec5 = Invoke-PS $verifyIme @('-AppFolder', $appPath, '-Phase', 'Runtime')
    Report-Gate "G5" "Device Runtime" $(if ($ec5 -eq 0) { "PASS" } else { "FAIL" }) "Device runtime & IME checks" -Script "verify-ime-forms.ps1" -ExitCode $ec5
}

# G6: Visual capture receipt & UX review
$capScript = Join-Path $verifyDir "capture-screens.ps1"
if ($SkipDevice) {
    Report-Gate "G6" "UX Review" "NOT RUN" "Skipped via -SkipDevice" -Script "capture-screens.ps1"
} else {
    $cArgs = @('-AppFolder', $appPath, '-VerifyReceipt')
    if ($DeviceId) { $cArgs += @('-DeviceId', $DeviceId) }
    $ec6 = Invoke-PS $capScript $cArgs
    $uxReview = Get-ChildItem -LiteralPath (Join-Path $appPath "ux-review") -Filter "UX-REVIEW-*.md" -File -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
    $g6Ok = ($ec6 -eq 0) -and ($null -ne $uxReview) -and ((Get-Content -LiteralPath $uxReview.FullName -Raw) -match 'Status:\s*(?:PASS|Ready)')
    Report-Gate "G6" "UX Review" $(if ($g6Ok) { "PASS" } else { "FAIL" }) "Verified capture receipt & UX-REVIEW" -Script "capture-screens.ps1" -ExitCode $ec6 -Evidence $(if ($uxReview) { @("ux-review/$($uxReview.Name)") } else { @() })
}

# G7: Regression evidence
$regFile = Join-Path $appPath ".agent\REGRESSION.md"
if (Test-Path -LiteralPath $regFile -PathType Leaf) {
    $regOk = (Get-Content -LiteralPath $regFile -Raw) -match '(?im)(?:Status|Verdict):\s*PASS'
    Report-Gate "G7" "Regression" $(if ($regOk) { "PASS" } else { "FAIL" }) ".agent/REGRESSION.md verdict" -Script "b4x-regression" -ExitCode $(if ($regOk) { 0 } else { 1 }) -Evidence @(".agent/REGRESSION.md")
} else {
    Report-Gate "G7" "Regression" "NOT RUN" ".agent/REGRESSION.md missing" -Script "b4x-regression"
}

# G8: Production hardening
$hardScript = Join-Path $verifyDir "verify-production-hardening.ps1"
if (Test-Path -LiteralPath $hardScript) {
    $ec8 = Invoke-PS $hardScript @('-AppFolder', $appPath)
    Report-Gate "G8" "Production Hardening" $(if ($ec8 -eq 0) { "PASS" } else { "FAIL" }) "Hardening gate" -Script "verify-production-hardening.ps1" -ExitCode $ec8
} else {
    Report-Gate "G8" "Production Hardening" "BLOCKED" "verify-production-hardening.ps1 missing"
}

$finalDigest = Get-SourceDigest -AppPath $appPath
$overall = Complete-Delivery -EvidencePath $evidencePath -Digest $finalDigest
Write-Host "Pipeline complete. Overall: $overall (verify with check-delivery.ps1)"
if ($overall -eq 'PASS') { exit 0 } else { exit 1 }
