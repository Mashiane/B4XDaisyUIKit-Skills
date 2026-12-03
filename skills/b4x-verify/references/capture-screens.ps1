<#
.SYNOPSIS
    Capture Android screenshots for the post-build UX review.

.DESCRIPTION
    Phase 2 of b4x-verify: get rendered screens onto disk so a visual UX
    review can run on what the user actually sees, not the source.

    Auto path: use adb to screencap the currently-connected device/emulator,
    pull the PNG to <AppFolder>/ux-review/screens/<Label>-<n>.png, and bind
    SHA-256 hashes of source + PNGs into <AppFolder>/ux-review/visual-evidence.json.
    Fallback path: if no device is attached, print a clear message and
    leave it to the user to drop PNGs into <AppFolder>/ux-review/screens/.

    Navigation across B4XPages is manual and app-specific; this script does
    NOT try to drive the UI. Launch is best-effort. Between captures, the
    user navigates the app; each call captures the current screen.

.PARAMETER AppFolder
    The generated app folder. Screenshots go to <AppFolder>/ux-review/screens/.

.PARAMETER Label
    Name for this capture (e.g. the B4XPage name). Default: "screen".

.PARAMETER Package
    Optional app package to launch before capturing. If omitted, the
    current foreground screen is captured as-is.

.PARAMETER Activity
    Optional launcher activity (e.g. ".main"). Default ".main". Only used
    with -Package.

.PARAMETER Count
    Number of screenshots to take in this call. Default 1. With Count > 1,
    a -DelaySec pause separates each so the user can navigate.

.PARAMETER DelaySec
    Seconds between captures when Count > 1. Default 5.

.PARAMETER DeviceId
    Optional adb -s device id. If omitted, the first device is used.

.PARAMETER VerifyReceipt
    Validate <AppFolder>/ux-review/visual-evidence.json against current source
    and PNG SHA-256 hashes, failing if any file is missing, invalid, or stale.

.EXAMPLE
    pwsh -File capture-screens.ps1 -AppFolder C:\b4a\workspace\MyStore -Label "LoginPage"
    # Launch app, capture the home/login screen, save one PNG.

.EXAMPLE
    pwsh -File capture-screens.ps1 -AppFolder C:\b4a\workspace\MyStore -Count 4 -DelaySec 6
    # Capture 4 screens 6s apart; navigate the app between each.

.NOTES
    Does not build or install. Run ./install.ps1 first.
    No device = fallback message, exit 0 (not a failure; review still runs on
    user-provided PNGs).
#>

param(
    [Parameter(Mandatory = $true)][string]$AppFolder,
    [string]$Label = "screen",
    [string]$Package = "",
    [string]$Activity = ".main",
    [int]$Count = 1,
    [int]$DelaySec = 5,
    [string]$DeviceId = "",
    [switch]$VerifyReceipt
)

$ErrorActionPreference = "Stop"

function Get-FileSha256Hex([string]$Path) {
    return (Get-FileHash -Path $Path -Algorithm SHA256).Hash.ToLowerInvariant()
}

function Test-PngSignature([string]$Path) {
    try {
        $fs = [System.IO.File]::OpenRead($Path)
        try {
            if ($fs.Length -lt 8) { return $false }
            $buf = New-Object byte[] 8
            $null = $fs.Read($buf, 0, 8)
            return ($buf[0] -eq 137 -and $buf[1] -eq 80 -and $buf[2] -eq 78 -and $buf[3] -eq 71 -and $buf[4] -eq 13 -and $buf[5] -eq 10 -and $buf[6] -eq 26 -and $buf[7] -eq 10)
        } finally {
            $fs.Dispose()
        }
    } catch {
        return $false
    }
}

$receiptPath = Join-Path $AppFolder "ux-review\visual-evidence.json"

if ($VerifyReceipt) {
    if (-not (Test-Path $receiptPath)) {
        Write-Host "FAIL: visual-evidence.json not found at $receiptPath" -ForegroundColor Red
        exit 1
    }
    $receipt = Get-Content -Path $receiptPath -Raw | ConvertFrom-Json
    $receiptErrors = @()
    if ($receipt.schemaVersion -ne 'b4x.visual-evidence.v1') { $receiptErrors += 'Unsupported schemaVersion in visual-evidence.json' }
    if ($receipt.platform -ne 'android') { $receiptErrors += 'platform must be android' }
    if (-not $receipt.sources -or $receipt.sources.Count -eq 0) { $receiptErrors += 'No source hashes recorded' }
    foreach ($s in $receipt.sources) {
        $sp = Join-Path $AppFolder $s.path
        if (-not (Test-Path $sp)) { $receiptErrors += "Missing source file: $($s.path)"; continue }
        if ((Get-FileSha256Hex $sp) -ne $s.sha256) { $receiptErrors += "Stale capture: source changed since screenshot ($($s.path))" }
    }
    if (-not $receipt.captures -or $receipt.captures.Count -eq 0) { $receiptErrors += 'No PNG captures recorded' }
    foreach ($cap in $receipt.captures) {
        $cp = Join-Path $AppFolder $cap.path
        if (-not (Test-Path $cp)) { $receiptErrors += "Missing screenshot: $($cap.path)"; continue }
        if (-not (Test-PngSignature $cp)) { $receiptErrors += "Invalid PNG file: $($cap.path)"; continue }
        if ((Get-FileSha256Hex $cp) -ne $cap.sha256) { $receiptErrors += "Modified screenshot hash mismatch: $($cap.path)" }
    }
    if ($receiptErrors.Count -gt 0) {
        Write-Host "FAIL: visual evidence integrity check failed:" -ForegroundColor Red
        foreach ($re in $receiptErrors) { Write-Host "  - $re" -ForegroundColor Red }
        exit 1
    }
    Write-Host "PASS: visual-evidence.json verified ($($receipt.sources.Count) source(s), $($receipt.captures.Count) PNG capture(s))" -ForegroundColor Green
    exit 0
}

# --- resolve adb ---
function Resolve-Adb {
    $candidates = @()
    if ($env:ANDROID_HOME) { $candidates += Join-Path $env:ANDROID_HOME "platform-tools\adb.exe" }
    if ($env:ANDROID_SDK_ROOT) { $candidates += Join-Path $env:ANDROID_SDK_ROOT "platform-tools\adb.exe" }
    $candidates += "C:\b4a\sdk\platform-tools\adb.exe"
    $candidates += "C:\Program Files\Anywhere Software\B4A\Platforms\android-sdk\platform-tools\adb.exe"
    $candidates += "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
    $candidates += "adb.exe"
    foreach ($c in $candidates) {
        $resolved = $c
        if ($c -eq "adb.exe") { $resolved = (Get-Command adb.exe -ErrorAction SilentlyContinue).Source }
        if ($resolved -and (Test-Path $resolved)) { return $resolved }
    }
    return $null
}

$adb = Resolve-Adb
if (-not $adb) {
    Write-Host ""
    Write-Host "UX-REVIEW CAPTURE: no adb / no device detected." -ForegroundColor Yellow
    Write-Host "Fallback: drop PNG screenshots into:" -ForegroundColor Yellow
    Write-Host "  $AppFolder\ux-review\screens\" -ForegroundColor White
    Write-Host "Then run the visual UX review pass (references/ux-review.md)." -ForegroundColor Yellow
    Write-Host "(./install.ps1 must have built+installed the app for the screenshots to be meaningful.)" -ForegroundColor Gray
    exit 0
}

# --- pick a device ---
$deviceArgs = @()
if ($DeviceId) {
    $lines = @(& $adb devices 2>&1 | Select-Object -Skip 1 | Where-Object { $_ -match '^\S+\s+device$' })
    $selected = $lines | Where-Object { ($_ -split '\s+')[0] -eq $DeviceId } | Select-Object -First 1
    if (-not $selected) {
        Write-Error "Device '$DeviceId' is not ready. Run device-info.ps1 -Action List to inspect device state."
        exit 1
    }
    $deviceArgs = @("-s", $DeviceId)
} else {
    $lines = @(& $adb devices 2>&1 | Select-Object -Skip 1 | Where-Object { $_ -match '^\S+\s+device$' })
    if ($lines.Count -eq 0) {
        Write-Host ""
        Write-Host "UX-REVIEW CAPTURE: no device attached to adb." -ForegroundColor Yellow
        Write-Host "Fallback: drop PNG screenshots into:" -ForegroundColor Yellow
        Write-Host "  $AppFolder\ux-review\screens\" -ForegroundColor White
        Write-Host "Then run the visual UX review pass (references/ux-review.md)." -ForegroundColor Yellow
        exit 0
    }
    if ($lines.Count -gt 1) {
        Write-Error "Multiple devices are ready. Re-run with -DeviceId <serial> to choose one."
        exit 1
    }
    $serial = ($lines[0] -split '\s+')[0]
    $deviceArgs = @("-s", $serial)
}

# --- prep output dir ---
$outDir = Join-Path $AppFolder "ux-review\screens"
if (-not (Test-Path $outDir)) { New-Item -ItemType Directory -Path $outDir -Force | Out-Null }

# --- optional launch ---
if ($Package) {
    $component = if ($Activity -match "^\.") { "$Package$Activity" } else { "$Package/$Activity" }
    Write-Host "Launching $component ..." -ForegroundColor Gray
    & $adb @deviceArgs shell am start -n $component 2>&1 | Out-Null
    Start-Sleep -Seconds 3
}

# --- capture loop ---
$capturedNow = @()
for ($i = 1; $i -le $Count; $i++) {
    if ($i -gt 1 -and $DelaySec -gt 0) {
        Write-Host "Waiting ${DelaySec}s (navigate the app now)..." -ForegroundColor Gray
        Start-Sleep -Seconds $DelaySec
    }
    $devicePath = "/sdcard/ux_review_$([System.Guid]::NewGuid().ToString('N').Substring(0,8)).png"
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    & $adb @deviceArgs shell screencap -p $devicePath 2>&1 | Out-Null
    $suffix = if ($Count -gt 1) { "-$i" } else { "" }
    $file = "$Label$suffix.png"
    $localPath = Join-Path $outDir $file
    & $adb @deviceArgs pull $devicePath "$localPath" 2>&1 | Out-Null
    & $adb @deviceArgs shell "rm -f $devicePath" 2>&1 | Out-Null
    $ErrorActionPreference = $prevEap
    if (Test-Path $localPath) {
        Write-Host "CAPTURED: $localPath" -ForegroundColor Green
        $capturedNow += $localPath
    } else {
        Write-Host "FAILED to capture (screencap/pull error). Is the screen unlocked?" -ForegroundColor Red
    }
}

# --- write SHA-256 visual evidence receipt (source-to-capture hash binding) ---
if ($capturedNow.Count -gt 0) {
    $wmSize = (& $adb @deviceArgs shell wm size 2>$null | Out-String).Trim()
    $sourceList = @()
    foreach ($sf in (Get-ChildItem -Path $AppFolder -File | Where-Object { ($_.Extension -eq '.b4a' -or ($_.Extension -eq '.bas' -and $_.Name -notlike 'B4XDaisy*.bas')) })) {
        $sourceList += [PSCustomObject]@{ path = $sf.Name; sha256 = (Get-FileSha256Hex $sf.FullName) }
    }
    $captureList = @()
    foreach ($cf in (Get-ChildItem -Path $outDir -Filter '*.png' -File | Sort-Object Name)) {
        $captureList += [PSCustomObject]@{ path = "ux-review/screens/$($cf.Name)"; sha256 = (Get-FileSha256Hex $cf.FullName) }
    }
    $receiptObj = [PSCustomObject]@{
        schemaVersion = 'b4x.visual-evidence.v1'
        platform      = 'android'
        device        = if ($serial) { $serial } else { $DeviceId }
        viewport      = if ($wmSize) { $wmSize } else { 'unknown' }
        capturedAt    = (Get-Date).ToString('o')
        sources       = $sourceList
        captures      = $captureList
    }
    $receiptObj | ConvertTo-Json -Depth 4 | Set-Content -Path $receiptPath -Encoding UTF8
    Write-Host "Receipt saved: $receiptPath" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "Screenshots ready in: $outDir" -ForegroundColor Cyan
Write-Host "Next: run the visual UX review pass (references/ux-review.md)." -ForegroundColor Cyan
