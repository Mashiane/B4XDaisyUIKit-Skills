$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$evidenceModule = Join-Path $root 'skills\b4x-verify\references\lib\Evidence.psm1'
$checkDelivery = Join-Path $root 'skills\b4x-verify\references\check-delivery.ps1'
$shell = (Get-Process -Id $PID).Path
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("b4x-delivery-" + [guid]::NewGuid().ToString('N'))
$tests = New-Object System.Collections.Generic.List[string]
$failures = New-Object System.Collections.Generic.List[string]

function Write-Utf8([string]$Path, [string]$Content) {
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}

function Run-Check([string]$App) {
    $out = & $shell -NoProfile -ExecutionPolicy Bypass -File $checkDelivery -AppFolder $App 2>&1
    return @{ ExitCode = $LASTEXITCODE; Output = ($out | Out-String) }
}

try {
    Import-Module $evidenceModule -Force
    New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null
    Write-Utf8 (Join-Path $tempRoot 'TestApp.b4a') "Build1=Default`nNumberOfModules=1`nModule1=B4XMainPage`n"
    Write-Utf8 (Join-Path $tempRoot 'B4XMainPage.bas') "B4A=true`nSub Class_Globals`nEnd Sub`n"
    Write-Utf8 (Join-Path $tempRoot 'contract\contract.index.json') '{"status":"PASS"}'
    Write-Utf8 (Join-Path $tempRoot '.agent\application-manifest.json') '{"status":"PASS"}'
    Write-Utf8 (Join-Path $tempRoot 'ux-review\UX-REVIEW-20261214.md') "Status: PASS`n"
    Write-Utf8 (Join-Path $tempRoot '.agent\REGRESSION.md') "Status: PASS`n"

    # 1. Missing DELIVERY.json fails
    $r1 = Run-Check $tempRoot
    $tests.Add('missing DELIVERY.json fails')
    if ($r1.ExitCode -ne 1 -or $r1.Output -notmatch 'NOT DELIVERABLE') { $failures.Add("missing DELIVERY.json: $($r1.Output)") }

    # 2. Complete passing G0-G8 with matching digest passes
    $evPath = Initialize-Delivery -AppPath $tempRoot -SuiteVersion '15.00'
    foreach ($g in (Get-GateOrder)) {
        $ev = switch ($g) {
            'G0' { @('contract/contract.index.json') }
            'G1' { @('B4XMainPage.bas') }
            'G2' { @('.agent/application-manifest.json') }
            'G6' { @('ux-review/UX-REVIEW-20261214.md') }
            'G7' { @('.agent/REGRESSION.md') }
            default { @() }
        }
        Update-DeliveryGate -EvidencePath $evPath -Id $g -Status 'PASS' -Script 'test' -ExitCode 0 -Evidence $ev
    }
    $digest = Get-SourceDigest -AppPath $tempRoot
    $overall = Complete-Delivery -EvidencePath $evPath -Digest $digest
    $r2 = Run-Check $tempRoot
    $tests.Add('current G0-G8 PASS receipt is DELIVERABLE')
    if ($overall -ne 'PASS' -or $r2.ExitCode -ne 0 -or $r2.Output -notmatch 'DELIVERABLE:') {
        $failures.Add("valid receipt failed: overall=$overall`n$($r2.Output)")
    }

    # 3. Escaping evidence path is rejected
    Update-DeliveryGate -EvidencePath $evPath -Id 'G6' -Status 'PASS' -Script 'test' -ExitCode 0 -Evidence @('..\outside.md')
    Complete-Delivery -EvidencePath $evPath -Digest (Get-SourceDigest -AppPath $tempRoot) | Out-Null
    $r3 = Run-Check $tempRoot
    $tests.Add('path escaping app folder is rejected')
    if ($r3.ExitCode -ne 1 -or $r3.Output -notmatch 'escapes') { $failures.Add("escape check failed: $($r3.Output)") }

    # 4. Restore valid G6 then mutate .bas -> STALE
    Update-DeliveryGate -EvidencePath $evPath -Id 'G6' -Status 'PASS' -Script 'test' -ExitCode 0 -Evidence @('ux-review/UX-REVIEW-20261214.md')
    Complete-Delivery -EvidencePath $evPath -Digest (Get-SourceDigest -AppPath $tempRoot) | Out-Null
    Write-Utf8 (Join-Path $tempRoot 'B4XMainPage.bas') "B4A=true`nSub Class_Globals`n    Private changed As Int`nEnd Sub`n"
    $r4 = Run-Check $tempRoot
    $tests.Add('post-run .bas edit invalidates digest as STALE')
    if ($r4.ExitCode -ne 1 -or $r4.Output -notmatch 'STALE') { $failures.Add("stale digest check failed: $($r4.Output)") }

    # 5. Visual evidence receipt verifier (G6 SHA-256 integrity)
    $verifyVisualPy = Join-Path $root 'skills\b4x-verify\references\verify_visual_evidence.py'
    $shotPath = Join-Path $tempRoot 'ux-review\screens\main.png'
    $shotDir = Split-Path -Parent $shotPath
    if (-not (Test-Path -LiteralPath $shotDir)) { New-Item -ItemType Directory -Path $shotDir -Force | Out-Null }
    [System.IO.File]::WriteAllBytes($shotPath, [byte[]](137, 80, 78, 71, 13, 10, 26, 10))
    $basHash = (Get-FileHash (Join-Path $tempRoot 'B4XMainPage.bas') -Algorithm SHA256).Hash.ToLowerInvariant()
    $shotHash = (Get-FileHash $shotPath -Algorithm SHA256).Hash.ToLowerInvariant()
    $vePath = Join-Path $tempRoot 'ux-review\visual-evidence.json'
    $veValid = @{
        schemaVersion = 'sithaso.visual-evidence.v1'
        scope = 'screen:main'
        platform = 'android'
        comparison = 'existing-system'
        sources = @(@{ path = '../B4XMainPage.bas'; sha256 = $basHash })
        requiredChecks = @(@{ id = 'main-render' })
        checks = @(
            @{
                id = 'main-render'
                status = 'pass'
                state = 'loaded'
                kind = 'interaction'
                steps = @('launch')
                environment = @{ width = 1080; height = 2400 }
                artifacts = @(@{ path = 'screens/main.png'; kind = 'image'; sha256 = $shotHash })
            }
        )
        unresolved = @()
    } | ConvertTo-Json -Depth 10
    Write-Utf8 $vePath $veValid
    $veOut = & python $verifyVisualPy $vePath 2>&1
    $tests.Add('G6 visual evidence accepts hash-matched PNG + source')
    if ($LASTEXITCODE -ne 0) { $failures.Add("valid visual evidence failed ($LASTEXITCODE): $($veOut | Out-String)") }

    # 6. Stale PNG bytes fail visual evidence verification with EXIT_INTEGRITY (3)
    [System.IO.File]::WriteAllBytes($shotPath, [byte[]](1, 2, 3, 4))
    $veBadOut = & python $verifyVisualPy $vePath 2>&1
    $tests.Add('G6 visual evidence rejects stale PNG hash')
    if ($LASTEXITCODE -ne 3 -or ($veBadOut | Out-String) -notmatch 'stale sha256') {
        $failures.Add("stale visual evidence failed ($LASTEXITCODE): $($veBadOut | Out-String)")
    }

    # 7. Missing G7 regression file fails delivery check
    Update-DeliveryGate -EvidencePath $evPath -Id 'G7' -Status 'PASS' -Script 'test' -ExitCode 0 -Evidence @('.agent/MISSING-REGRESSION.md')
    Complete-Delivery -EvidencePath $evPath -Digest (Get-SourceDigest -AppPath $tempRoot) | Out-Null
    $r7 = Run-Check $tempRoot
    $tests.Add('G7 missing regression evidence file fails delivery')
    if ($r7.ExitCode -ne 1 -or $r7.Output -notmatch 'missing') { $failures.Add("missing G7 evidence failed: $($r7.Output)") }

    Write-Output "delivery-evidence tests: $($tests.Count) case(s), $($failures.Count) failure(s)"
    foreach ($f in $failures) { Write-Output "FAIL: $f" }
    if ($failures.Count -gt 0) { exit 1 }
} finally {
    if (Test-Path -LiteralPath $tempRoot) { Remove-Item -LiteralPath $tempRoot -Recurse -Force }
}
