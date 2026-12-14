<#
.SYNOPSIS
    Skill Coverage Contract check for B4XDaisyUIKit-Skills.
.DESCRIPTION
    Verifies every class in component-api.json has backing doc(s) in components/*.md
    and every component doc maps via **Class**: `<Class>` to an existing library class.
    Allows documented 1:N variant/alias docs (e.g. avatar/mask, division/skeleton,
    input/textarea, link/text) and optionally verifies live B4XDaisy*.bas source modules.
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot),
    [string]$FrameworkFolder = ""
)

$ErrorActionPreference = "Stop"

$skillDir = Join-Path $Root "skills\b4xdaisyuikit"
$apiPath = Join-Path $skillDir "references\component-api.json"
$compDir = Join-Path $skillDir "components"

if (-not (Test-Path -LiteralPath $apiPath -PathType Leaf)) {
    Write-Host "ERROR: missing $apiPath" -ForegroundColor Red
    exit 2
}

$apiData = [System.IO.File]::ReadAllText($apiPath, [System.Text.UTF8Encoding]::new($false)) | ConvertFrom-Json
$apiClasses = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::Ordinal)
foreach ($prop in $apiData.components.PSObject.Properties) {
    [void]$apiClasses.Add($prop.Name)
}

$docToClass = @{}
$classToDocs = @{}
$missingClassTag = New-Object System.Collections.Generic.List[string]
$orphanDocClass = New-Object System.Collections.Generic.List[string]

foreach ($md in (Get-ChildItem -LiteralPath $compDir -Filter "*.md" -File)) {
    $text = [System.IO.File]::ReadAllText($md.FullName, [System.Text.UTF8Encoding]::new($false))
    $m = [regex]::Match($text, '\*\*Class\*\*:\s*`([^`]+)`')
    if (-not $m.Success) {
        $missingClassTag.Add($md.Name)
        continue
    }
    $cls = $m.Groups[1].Value.Trim()
    $docToClass[$md.Name] = $cls
    if (-not $classToDocs.ContainsKey($cls)) {
        $classToDocs[$cls] = New-Object System.Collections.Generic.List[string]
    }
    $classToDocs[$cls].Add($md.Name)
    if (-not $apiClasses.Contains($cls)) {
        $orphanDocClass.Add("$($md.Name) -> $cls")
    }
}

$missingDocs = @($apiClasses | Where-Object { -not $classToDocs.ContainsKey($_) } | Sort-Object)

Write-Host "API corpus classes:           $($apiClasses.Count)" -ForegroundColor Gray
Write-Host "Component markdown docs:      $($docToClass.Count + $missingClassTag.Count)" -ForegroundColor Gray
Write-Host "Unique classes documented:    $($classToDocs.Count)" -ForegroundColor Gray
Write-Host "Missing **Class**: tags:      $($missingClassTag.Count)" -ForegroundColor Gray
Write-Host "API classes without docs:     $($missingDocs.Count)" -ForegroundColor Gray
Write-Host "Docs citing unknown class:    $($orphanDocClass.Count)" -ForegroundColor Gray

if ($FrameworkFolder) {
    if (-not (Test-Path -LiteralPath $FrameworkFolder)) {
        Write-Host "ERROR: FrameworkFolder not found: $FrameworkFolder" -ForegroundColor Red
        exit 2
    }
    $basFiles = @(Get-ChildItem -LiteralPath $FrameworkFolder -Filter "B4XDaisy*.bas" -File | ForEach-Object { $_.BaseName })
    $missingFromApi = @($basFiles | Where-Object { -not $apiClasses.Contains($_) } | Sort-Object)
    if ($missingFromApi.Count -gt 0) {
        Write-Host "FAIL - source B4XDaisy*.bas missing from component-api.json: $($missingFromApi -join ', ')" -ForegroundColor Red
        exit 1
    }
    Write-Host "Live B4XDaisy*.bas verified:  $($basFiles.Count)" -ForegroundColor Gray
}

if ($missingClassTag.Count -gt 0) {
    Write-Host "FAIL - missing **Class** header in: $($missingClassTag -join ', ')" -ForegroundColor Red
    exit 1
}
if ($missingDocs.Count -gt 0) {
    Write-Host "FAIL - API classes missing component docs: $($missingDocs -join ', ')" -ForegroundColor Red
    exit 1
}
if ($orphanDocClass.Count -gt 0) {
    Write-Host "FAIL - component docs cite unknown API class: $($orphanDocClass -join ', ')" -ForegroundColor Red
    exit 1
}

Write-Host "PASS - contract satisfied ($($apiClasses.Count) API classes <-> $($docToClass.Count) component docs)" -ForegroundColor Green
exit 0
