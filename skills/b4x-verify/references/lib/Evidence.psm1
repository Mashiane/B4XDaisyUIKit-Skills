<#
.SYNOPSIS
    Delivery evidence helpers for the B4XDaisyUIKit gate pipeline (G0-G8).
.DESCRIPTION
    Single implementation of the .agent/DELIVERY.json contract shared by
    run-pipeline.ps1 (writer) and check-delivery.ps1 (sole delivery authority).

    Digest scope is source-only (.b4a, .bas, Files/, contract/), excluding
    Objects/, ux-review/, .agent/, __pycache__/, and derived contract/contract.index.json.
#>

$script:GateOrder = @('G0', 'G1', 'G2', 'G3', 'G4', 'G5', 'G6', 'G7', 'G8')

function Get-GateOrder { return $script:GateOrder }

function Resolve-AppRoot {
    param([Parameter(Mandatory = $true)][string]$AppPath)
    return (Resolve-Path -LiteralPath $AppPath).Path.TrimEnd('\', '/')
}

function Get-DeliveryPath {
    param(
        [Parameter(Mandatory = $true)][string]$AppPath,
        [string]$EvidencePath = ""
    )
    $root = Resolve-AppRoot -AppPath $AppPath
    if ($EvidencePath) { return $EvidencePath }
    return (Join-Path $root ".agent\DELIVERY.json")
}

function Get-SourceManifest {
    param([Parameter(Mandatory = $true)][string]$AppPath)

    $root = Resolve-AppRoot -AppPath $AppPath
    $excludeDirs = @('objects', 'ux-review', '.agent', '__pycache__')
    $includeRoots = @('contract', 'files')
    $items = New-Object System.Collections.Generic.List[string]

    Get-ChildItem -LiteralPath $root -Recurse -File -ErrorAction SilentlyContinue | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length + 1)
        $parts = $rel -split '\\'
        if ($parts.Length -gt 1) {
            foreach ($d in $parts[0..($parts.Length - 2)]) {
                if ($excludeDirs -contains $d.ToLower()) { return }
            }
        }
        if ($rel -ieq 'contract\contract.index.json') { return }
        $ext = $_.Extension.ToLower()
        $top = $parts[0].ToLower()
        if ($ext -eq '.b4a' -or $ext -eq '.bas') { $items.Add($rel) }
        elseif ($includeRoots -contains $top) { $items.Add($rel) }
    }

    return @($items | Sort-Object { $_.ToLower() })
}

function Get-SourceDigest {
    param([Parameter(Mandatory = $true)][string]$AppPath)

    $root = Resolve-AppRoot -AppPath $AppPath
    $manifest = Get-SourceManifest -AppPath $root
    $sb = New-Object System.Text.StringBuilder

    foreach ($rel in $manifest) {
        $full = Join-Path $root $rel
        $fileHash = (Get-FileHash -LiteralPath $full -Algorithm SHA256).Hash
        [void]$sb.Append($rel.ToLower()).Append(':').Append($fileHash).Append("`n")
    }

    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($sb.ToString())
        $hash = ($sha.ComputeHash($bytes) | ForEach-Object { $_.ToString('x2') }) -join ''
    } finally {
        $sha.Dispose()
    }

    return [pscustomobject]@{
        algorithm      = 'sha256'
        sourceManifest = $manifest
        hash           = $hash
    }
}

function Resolve-SafeEvidencePath {
    param(
        [Parameter(Mandatory = $true)][string]$AppPath,
        [Parameter(Mandatory = $true)][AllowEmptyString()][string]$RelativePath,
        [Parameter(Mandatory = $true)][string]$Label,
        [Parameter(Mandatory = $true)][AllowEmptyCollection()][System.Collections.Generic.List[string]]$Problems
    )

    if ([string]::IsNullOrWhiteSpace($RelativePath) -or [System.IO.Path]::IsPathRooted($RelativePath)) {
        $Problems.Add("$Label must be a non-empty relative path")
        return $null
    }

    $root = Resolve-AppRoot -AppPath $AppPath
    $candidate = [System.IO.Path]::GetFullPath([System.IO.Path]::Combine($root, ($RelativePath -replace '/', '\')))
    $prefix = $root.TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    if (-not $candidate.StartsWith($prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        $Problems.Add("$Label escapes the application folder: $RelativePath")
        return $null
    }
    return $candidate
}

function Initialize-Delivery {
    param(
        [Parameter(Mandatory = $true)][string]$AppPath,
        [string]$SuiteVersion = 'unknown',
        [string]$EvidencePath = ""
    )

    $root = Resolve-AppRoot -AppPath $AppPath
    $outPath = Get-DeliveryPath -AppPath $root -EvidencePath $EvidencePath
    $outDir = Split-Path -Parent $outPath
    if (-not (Test-Path -LiteralPath $outDir)) {
        New-Item -ItemType Directory -Path $outDir -Force | Out-Null
    }

    $gates = [ordered]@{}
    foreach ($g in $script:GateOrder) {
        $gates[$g] = [ordered]@{
            status   = 'NOT RUN'
            script   = ''
            exitCode = $null
            evidence = @()
        }
    }

    $payload = [ordered]@{
        schemaVersion = 1
        app           = (Split-Path -Leaf $root)
        suiteVersion  = $SuiteVersion
        generatedAt   = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
        completedAt   = $null
        sourceDigest  = $null
        overall       = 'NOT RUN'
        gates         = $gates
    }

    [System.IO.File]::WriteAllText($outPath, ($payload | ConvertTo-Json -Depth 10), [System.Text.UTF8Encoding]::new($false))
    return $outPath
}

function Update-DeliveryGate {
    param(
        [Parameter(Mandatory = $true)][string]$EvidencePath,
        [Parameter(Mandatory = $true)][string]$Id,
        [Parameter(Mandatory = $true)][ValidateSet('PASS','FAIL','BLOCKED','NOT RUN','NOT APPLICABLE')][string]$Status,
        [string]$Script = '',
        $ExitCode = $null,
        [string[]]$Evidence = @()
    )

    $data = Get-Content -LiteralPath $EvidencePath -Raw -Encoding UTF8 | ConvertFrom-Json
    $data.gates.$Id = [pscustomobject]@{
        status   = $Status
        script   = $Script
        exitCode = $ExitCode
        evidence = @($Evidence)
    }
    [System.IO.File]::WriteAllText($EvidencePath, ($data | ConvertTo-Json -Depth 10), [System.Text.UTF8Encoding]::new($false))
}

function Complete-Delivery {
    param(
        [Parameter(Mandatory = $true)][string]$EvidencePath,
        [Parameter(Mandatory = $true)]$Digest
    )

    $data = Get-Content -LiteralPath $EvidencePath -Raw -Encoding UTF8 | ConvertFrom-Json
    $data.sourceDigest = $Digest
    $data.completedAt = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')

    $allPass = $true
    $hasFail = $false
    foreach ($g in $script:GateOrder) {
        $st = $data.gates.$g.status
        if ($st -eq 'FAIL') { $hasFail = $true; $allPass = $false }
        elseif ($st -ne 'PASS') { $allPass = $false }
    }
    $overall = if ($allPass) { 'PASS' } elseif ($hasFail) { 'FAIL' } else { 'BLOCKED' }
    $data.overall = $overall
    [System.IO.File]::WriteAllText($EvidencePath, ($data | ConvertTo-Json -Depth 10), [System.Text.UTF8Encoding]::new($false))
    return $overall
}

function Test-DeliveryValidity {
    param(
        [Parameter(Mandatory = $true)][string]$AppPath,
        [string]$EvidencePath = ""
    )

    $root = Resolve-AppRoot -AppPath $AppPath
    $path = Get-DeliveryPath -AppPath $root -EvidencePath $EvidencePath
    $reasons = New-Object 'System.Collections.Generic.List[string]'

    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        return [pscustomobject]@{
            exitCode = 1; verdict = 'MISSING'; digest = $null
            reasons = @("DELIVERY.json not found at $path (run run-pipeline.ps1)")
        }
    }

    try {
        $data = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
    } catch {
        return [pscustomobject]@{
            exitCode = 1; verdict = 'INVALID'; digest = $null
            reasons = @("DELIVERY.json is not valid JSON: $($_.Exception.Message)")
        }
    }

    if ($data.schemaVersion -ne 1) { $reasons.Add('schemaVersion must be 1') }
    if ($data.overall -ne 'PASS') { $reasons.Add("overall=$($data.overall) (must be PASS)") }

    $currentDigest = Get-SourceDigest -AppPath $root
    $recordedHash = if ($data.sourceDigest) { [string]$data.sourceDigest.hash } else { '' }
    if (-not $recordedHash -or $recordedHash -notmatch '^[a-fA-F0-9]{64}$') {
        $reasons.Add('recorded sourceDigest missing or invalid')
    } elseif ($recordedHash -ine $currentDigest.hash) {
        $reasons.Add("sourceDigest mismatch: source files modified after pipeline run")
    }

    foreach ($g in $script:GateOrder) {
        $row = $data.gates.$g
        if ($null -eq $row) { $reasons.Add("missing gate row: $g"); continue }
        if ($row.status -ne 'PASS') { $reasons.Add("$g status=$($row.status)"); continue }
        if ($row.exitCode -ne 0) { $reasons.Add("$g exitCode=$($row.exitCode)") }
        foreach ($ev in @($row.evidence)) {
            if ($null -eq $ev) { continue }
            $safe = Resolve-SafeEvidencePath -AppPath $root -RelativePath ([string]$ev) -Label "$g evidence" -Problems $reasons
            if ($safe -and -not (Test-Path -LiteralPath $safe)) {
                $reasons.Add("$g cited evidence missing: $ev")
            }
        }
    }

    $verdict = if ($reasons.Count -eq 0) { 'PASS' } elseif ($recordedHash -and $recordedHash -ine $currentDigest.hash) { 'STALE' } else { 'FAIL' }
    return [pscustomobject]@{
        exitCode = if ($reasons.Count -eq 0) { 0 } else { 1 }
        verdict  = $verdict
        digest   = $recordedHash
        reasons  = $reasons.ToArray()
    }
}

Export-ModuleMember -Function Get-GateOrder, Resolve-AppRoot, Get-DeliveryPath, Get-SourceManifest, Get-SourceDigest, Resolve-SafeEvidencePath, Initialize-Delivery, Update-DeliveryGate, Complete-Delivery, Test-DeliveryValidity
