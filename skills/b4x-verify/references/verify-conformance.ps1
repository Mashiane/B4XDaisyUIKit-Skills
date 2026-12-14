<#
.SYNOPSIS
    Conformance + API + coverage + compile-readiness + UX quality gate for a generated B4XDaisyUIKit app.

.DESCRIPTION
    Five checks against the frozen component manifest and the extracted API corpus:
      1. CONFORMANCE  - every B4XDaisy* type referenced in the app's .bas files
                         exists in component-manifest.md. Reports invented APIs.
                         The manifest is the ONLY source of type existence; component
                         guides never expand the authoritative component universe.
      2. API MEMBERS  - every member invoked on a component-typed variable
                         (Private/Public/Dim x As B4XDaisy*) must exist in that
                         component's extracted API (component-api/events/properties.json):
                         method, property, public field, or declared event. Unknown
                         members and wrong method/event argument counts FAIL.
                         Standard B4A View members are allowlisted.
      3. DOCUMENTED-ONLY - use of components the manifest marks Documented-only
                         FAILS unless listed in <AppFolder>\approved-components.json.
      4. COMPILE-READINESS - every ModuleN= name in the .b4a has a matching .bas,
                         and NumberOfModules matches the count. B4XMainPage present.
      5. UX & QUALITY GATE - verifies AutoFit, BringToFront, non-empty Catch logging,
                         and touch conflict handling on gesture components.

    Exit code 0 = pass, 1 = fail. Fail = do not ship.

    NOTE: member scanning is regex-based. Apostrophe/Rem comments and string
    literals are excluded, but unusual multiline syntax may not be parsed.

.PARAMETER AppFolder
    The generated app folder (contains <AppName>.b4a + B4XMainPage.bas + page .bas).

.PARAMETER Manifest
    Path to component-manifest.md. Defaults to the sibling b4xdaisyuikit skill manifest.

.PARAMETER ApiCatalog
    Path to component-api.json. Defaults beside the manifest. Missing or
    incomplete API corpus files block verification (exit 1).

.PARAMETER ApiEvents
    Path to component-events.json. Defaults beside the manifest.

.PARAMETER ApiProperties
    Path to component-properties.json. Defaults beside the manifest.

.EXAMPLE
    ./verify-conformance.ps1 -AppFolder C:\b4a\workspace\MyStore
#>

param(
    [Parameter(Mandatory = $true)][string]$AppFolder,
    [string]$Manifest = "",
    [string]$ApiCatalog = "",
    [string]$ApiEvents = "",
    [string]$ApiProperties = ""
)

$ErrorActionPreference = "Stop"
$exitCode = 0

function Get-TopLevelArgumentCount([string]$Text) {
    if ([string]::IsNullOrWhiteSpace($Text)) { return 0 }

    $count = 1
    $depth = 0
    $inString = $false
    for ($i = 0; $i -lt $Text.Length; $i++) {
        $ch = $Text[$i]
        if ($inString) {
            if ($ch -eq '"') {
                if ($i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '"') { $i++ }
                else { $inString = $false }
            }
            continue
        }
        if ($ch -eq '"') { $inString = $true; continue }
        if ($ch -eq '(') { $depth++; continue }
        if ($ch -eq ')') { $depth--; continue }
        if ($ch -eq ',' -and $depth -eq 0) { $count++ }
    }
    return $count
}

function Get-CallArgumentCount([string]$Text, [int]$OpenParenIndex) {
    $depth = 0
    $commas = 0
    $hasArgument = $false
    $inString = $false
    for ($i = $OpenParenIndex; $i -lt $Text.Length; $i++) {
        $ch = $Text[$i]
        if ($inString) {
            if ($ch -eq '"') {
                if ($i + 1 -lt $Text.Length -and $Text[$i + 1] -eq '"') { $i++ }
                else { $inString = $false }
            }
            continue
        }
        if ($ch -eq '"') { $inString = $true; $hasArgument = $true; continue }
        if ($ch -eq '(') {
            $depth++
            if ($depth -gt 1) { $hasArgument = $true }
            continue
        }
        if ($ch -eq ')') {
            $depth--
            if ($depth -eq 0) {
                if (-not $hasArgument) { return 0 }
                return ($commas + 1)
            }
            continue
        }
        if ($depth -eq 1 -and $ch -eq ',') { $commas++; continue }
        if ($depth -eq 1 -and -not [char]::IsWhiteSpace($ch)) { $hasArgument = $true }
    }
    return -1
}

function Get-B4XExecutableText([string]$Text) {
    $result = New-Object System.Collections.Generic.List[string]
    foreach ($line in ($Text -split "`r?`n")) {
        if ($line -match '^\s*Rem(?:\s|$)') { $result.Add(""); continue }
        $builder = New-Object System.Text.StringBuilder
        $inString = $false
        for ($i = 0; $i -lt $line.Length; $i++) {
            $ch = $line[$i]
            if ($inString) {
                if ($ch -eq '"') {
                    if ($i + 1 -lt $line.Length -and $line[$i + 1] -eq '"') {
                        [void]$builder.Append('""')
                        $i++
                    } else {
                        [void]$builder.Append('"')
                        $inString = $false
                    }
                }
                continue
            }
            if ($ch -eq "'") { break }
            if ($ch -eq '"') {
                [void]$builder.Append('"')
                $inString = $true
                continue
            }
            [void]$builder.Append($ch)
        }
        $result.Add($builder.ToString())
    }
    return [regex]::Replace(($result -join "`n"), '"(?:""|[^"])*"', '""')
}

if ([string]::IsNullOrWhiteSpace($Manifest)) {
    $Manifest = Join-Path $PSScriptRoot "..\..\b4xdaisyuikit\references\component-manifest.md"
}
if (-not (Test-Path -LiteralPath $Manifest)) {
    Write-Host "ERROR: manifest not found: $Manifest" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $AppFolder)) {
    Write-Host "ERROR: app folder not found: $AppFolder" -ForegroundColor Red
    exit 1
}

$manifestText = Get-Content $Manifest -Raw

# --- Known classes come only from the manifest support index. ---
$known = New-Object System.Collections.Generic.HashSet[string]
$manifestComponents = New-Object System.Collections.Generic.HashSet[string]
foreach ($line in ($manifestText -split "`n")) {
    if ($line -match '^\|\s*(B4XDaisy[A-Za-z0-9_]+)\s*\|') {
        [void]$known.Add($Matches[1])
        [void]$manifestComponents.Add($Matches[1])
    }
}

# --- Documented-only set = Support index status column (components only) ---
$docOnly = New-Object System.Collections.Generic.HashSet[string]
foreach ($line in ($manifestText -split "`n")) {
    if ($line -match '^\|\s*(B4XDaisy[A-Za-z0-9_]+)\s*\|\s*Documented-only\s*\|') {
        [void]$docOnly.Add($Matches[1])
    }
}

Write-Host "Manifest known B4XDaisy* tokens: $($known.Count) ($($docOnly.Count) Documented-only components)" -ForegroundColor Gray
Write-Host "Severity: [P0]=ship-blocker (exit 1)  [P2]=advisory (exit 0)" -ForegroundColor Gray

if ([string]::IsNullOrWhiteSpace($ApiCatalog)) { $ApiCatalog = Join-Path (Split-Path $Manifest) "component-api.json" }
if ([string]::IsNullOrWhiteSpace($ApiEvents)) { $ApiEvents = Join-Path (Split-Path $Manifest) "component-events.json" }
if ([string]::IsNullOrWhiteSpace($ApiProperties)) { $ApiProperties = Join-Path (Split-Path $Manifest) "component-properties.json" }

$apiFiles = @($ApiCatalog, $ApiEvents, $ApiProperties)
foreach ($path in $apiFiles) {
    if (-not (Test-Path -LiteralPath $path)) {
        Write-Host "BLOCKED: required API corpus file is missing: $path" -ForegroundColor Red
        exit 1
    }
}
try {
    $apiCatalogData = Get-Content -LiteralPath $ApiCatalog -Raw | ConvertFrom-Json
    $apiEventData = Get-Content -LiteralPath $ApiEvents -Raw | ConvertFrom-Json
    $apiPropertyData = Get-Content -LiteralPath $ApiProperties -Raw | ConvertFrom-Json
} catch {
    Write-Host "ERROR: unable to parse required API corpus: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
if ($null -eq $apiCatalogData.components -or $null -eq $apiEventData.components -or $null -eq $apiPropertyData.components) {
    Write-Host "ERROR: API corpus files must each contain a components object." -ForegroundColor Red
    exit 1
}

$apiMethods = @{}       # component (lower) -> method (lower) -> HashSet[int] arities
$apiPropertiesByClass = @{} # component (lower) -> HashSet[lowercase property/field]
$apiEventsByClass = @{} # component (lower) -> event (lower) -> arity
$apiStructs = @{}       # struct type (lower) -> HashSet[lowercase field names]
$corpusErrors = @()

foreach ($component in $apiCatalogData.components.PSObject.Properties) {
    $className = $component.Name
    $classKey = $className.ToLowerInvariant()
    $apiMethods[$classKey] = @{}
    foreach ($method in @($component.Value)) {
        if ($null -eq $method.signature -or
            $method.signature -notmatch '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*(?:\((.*)\))?(?:\s+As\s+.+)?\s*$') {
            $corpusErrors += "$ApiCatalog`: malformed method signature for $className"
            continue
        }
        $methodName = $Matches[1].ToLowerInvariant()
        $arity = Get-TopLevelArgumentCount $Matches[2]
        if (-not $apiMethods[$classKey].ContainsKey($methodName)) {
            $apiMethods[$classKey][$methodName] = New-Object 'System.Collections.Generic.HashSet[int]'
        }
        [void]$apiMethods[$classKey][$methodName].Add($arity)
    }
}

foreach ($component in $apiEventData.components.PSObject.Properties) {
    $classKey = $component.Name.ToLowerInvariant()
    $apiEventsByClass[$classKey] = @{}
    foreach ($event in @($component.Value)) {
        if ($null -eq $event.signature -or
            $event.signature -notmatch '^\s*([A-Za-z_][A-Za-z0-9_]*)\s*(?:\((.*)\))?\s*$') {
            $corpusErrors += "$ApiEvents`: malformed event signature for $($component.Name)"
            continue
        }
        $eventName = $Matches[1].ToLowerInvariant()
        $apiEventsByClass[$classKey][$eventName] = Get-TopLevelArgumentCount $Matches[2]
    }
}

foreach ($component in $apiPropertyData.components.PSObject.Properties) {
    $classKey = $component.Name.ToLowerInvariant()
    $apiPropertiesByClass[$classKey] = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($property in @($component.Value.designer)) {
        if ($property.key) { [void]$apiPropertiesByClass[$classKey].Add(([string]$property.key).ToLowerInvariant()) }
    }
    foreach ($field in @($component.Value.fields)) {
        if ($field.name) { [void]$apiPropertiesByClass[$classKey].Add(([string]$field.name).ToLowerInvariant()) }
    }
    foreach ($type in @($component.Value.types)) {
        if (-not $type.name) { continue }
        $typeName = ([string]$type.name).ToLowerInvariant()
        $fields = New-Object 'System.Collections.Generic.HashSet[string]'
        foreach ($field in @($type.fields)) {
            if ($field.name) { [void]$fields.Add(([string]$field.name).ToLowerInvariant()) }
        }
        $apiStructs[$typeName] = $fields
        if ($type.name -match '^B4XDaisy[A-Za-z0-9_]+$') { [void]$known.Add([string]$type.name) }
    }
}

$apiClassNames = New-Object System.Collections.Generic.HashSet[string]
foreach ($name in $apiCatalogData.components.PSObject.Properties.Name) { [void]$apiClassNames.Add($name) }
$apiEventClassNames = New-Object System.Collections.Generic.HashSet[string]
foreach ($name in $apiEventData.components.PSObject.Properties.Name) { [void]$apiEventClassNames.Add($name) }
$apiPropertyClassNames = New-Object System.Collections.Generic.HashSet[string]
foreach ($name in $apiPropertyData.components.PSObject.Properties.Name) { [void]$apiPropertyClassNames.Add($name) }
foreach ($name in $manifestComponents) {
    if (-not $apiClassNames.Contains($name) -or
        -not $apiEventClassNames.Contains($name) -or
        -not $apiPropertyClassNames.Contains($name)) {
        $corpusErrors += "API corpus has no complete entry for manifest component $name"
    }
}
foreach ($name in $apiClassNames) {
    if (-not $manifestComponents.Contains($name)) { $corpusErrors += "API corpus contains component absent from manifest: $name" }
}
if ($corpusErrors.Count -gt 0) {
    Write-Host "ERROR: API corpus integrity check failed:" -ForegroundColor Red
    foreach ($problem in $corpusErrors) { Write-Host "  - $problem" -ForegroundColor Red }
    exit 1
}

# Standard B4A/B4XView members usable on any view or object wrapper.
$builtinMembers = New-Object System.Collections.Generic.HashSet[string]
foreach ($m in @('left','top','width','height','visible','tag','enabled','color',
                 'background','backgroundcolor','requestfocus','bringtofront','sendtoback',
                 'removeview','setlayoutanimated','setcoloranimated','settextsizeanimated',
                 'invalidate','invalidate2','invalidate3','parent','snippet','padding')) {
    [void]$builtinMembers.Add($m)
}
# Standard events any view can raise regardless of declared #Event list.
$builtinEvents = New-Object System.Collections.Generic.HashSet[string]
foreach ($e in @('click','longclick','touch','focuschanged','valuechanged','checkedchange',
                 'textchanged','enterpressed','itemclick','keydown','keyup')) {
    [void]$builtinEvents.Add($e)
}

# --- Collect app .bas files ---
$basFiles = Get-ChildItem -Path $AppFolder -Filter "*.bas" -File -ErrorAction SilentlyContinue
if ($basFiles.Count -eq 0) {
    Write-Host "ERROR: no .bas files in $AppFolder" -ForegroundColor Red
    exit 1
}

# --- CONFORMANCE + DOCUMENTED-ONLY: scan As B4XDaisy* refs ---
$referenced = New-Object System.Collections.Generic.HashSet[string]
$refByFile = @{}
$codeByFile = @{}
foreach ($f in $basFiles) {
    $code = Get-B4XExecutableText (Get-Content $f.FullName -Raw)
    $codeByFile[$f.FullName] = $code
    $matches = [regex]::Matches($code, 'B4XDaisy[A-Za-z0-9_]+')
    foreach ($m in $matches) {
        [void]$referenced.Add($m.Value)
        if (-not $refByFile.ContainsKey($m.Value)) { $refByFile[$m.Value] = @() }
        $refByFile[$m.Value] += $f.Name
    }
}

Write-Host ""
Write-Host "=== [P0] CONFORMANCE (invented APIs) ===" -ForegroundColor Cyan
$invented = @()
foreach ($r in ($referenced | Sort-Object)) {
    if (-not $known.Contains($r)) { $invented += $r }
}
if ($invented.Count -eq 0) {
    Write-Host "PASS: all $($referenced.Count) referenced components exist in manifest" -ForegroundColor Green
} else {
    $exitCode = 1
    Write-Host "FAIL: $($invented.Count) referenced component(s) NOT in manifest:" -ForegroundColor Red
    foreach ($i in $invented) { Write-Host "  - $i  (in: $($refByFile[$i] -join ', '))" -ForegroundColor Red }
}

Write-Host ""
Write-Host "=== [P0] DOCUMENTED-ONLY usage (hard gate) ===" -ForegroundColor Cyan
$docUsed = @()
foreach ($r in ($referenced | Sort-Object)) {
    if ($docOnly.Contains($r)) { $docUsed += $r }
}
if ($docUsed.Count -eq 0) {
    Write-Host "PASS: no Documented-only components used" -ForegroundColor Green
} else {
    # Manifest rule 3: Documented-only components require explicit user approval.
    # Approval is recorded in <AppFolder>\approved-components.json (JSON array of
    # B4XDaisy* component names). Without approval this is a blocking FAIL.
    $approvedPath = Join-Path $AppFolder "approved-components.json"
    $approved = New-Object System.Collections.Generic.HashSet[string]
    if (Test-Path $approvedPath) {
        try {
            foreach ($a in (Get-Content $approvedPath -Raw | ConvertFrom-Json)) {
                [void]$approved.Add([string]$a)
            }
        } catch {
            $exitCode = 1
            Write-Host "FAIL: approved-components.json exists but is not a valid JSON string array: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    $unapproved = @($docUsed | Where-Object { -not $approved.Contains($_) })
    if ($unapproved.Count -eq 0) {
        Write-Host "PASS: $($docUsed.Count) Documented-only component(s) used, all user-approved in approved-components.json:" -ForegroundColor Green
        foreach ($d in $docUsed) { Write-Host "  - $d  (in: $($refByFile[$d] -join ', '))" -ForegroundColor Green }
    } else {
        $exitCode = 1
        Write-Host "FAIL: $($unapproved.Count) Documented-only component(s) used without explicit user approval:" -ForegroundColor Red
        foreach ($d in $unapproved) { Write-Host "  - $d  (in: $($refByFile[$d] -join ', '))" -ForegroundColor Red }
        Write-Host "      Approval: add the component name(s) to $approvedPath" -ForegroundColor Red
    }
}

# --- API MEMBER VERIFICATION: member existence against the extracted library API ---
$apiProblems = @()
Write-Host ""
Write-Host "=== [P0] API MEMBERS (member-level verification vs extracted library API) ===" -ForegroundColor Cyan
$variableDeclaration = '(?im)^\s*(?:(?:Private|Public|Dim)\s+)?([A-Za-z_][A-Za-z0-9_]*)\s+As\s+(B4XDaisy[A-Za-z0-9_]*)\b'
foreach ($f in $basFiles) {
    $code = $codeByFile[$f.FullName]
    $varTypes = @{}
    foreach ($dm in [regex]::Matches($code, $variableDeclaration)) {
        $v = $dm.Groups[1].Value.ToLowerInvariant()
        $t = $dm.Groups[2].Value.ToLowerInvariant()
        if (-not $varTypes.ContainsKey($v)) { $varTypes[$v] = New-Object System.Collections.Generic.HashSet[string] }
        [void]$varTypes[$v].Add($t)
    }
    if ($varTypes.Count -eq 0) { continue }

    foreach ($am in [regex]::Matches($code, '(?i)(?<![A-Za-z0-9_\.])([a-z_][a-z0-9_]*)\.([a-z_][a-z0-9_]*)')) {
        $v = $am.Groups[1].Value.ToLowerInvariant()
        if (-not $varTypes.ContainsKey($v)) { continue }
        $member = $am.Groups[2].Value.ToLowerInvariant()
        $afterMember = $am.Index + $am.Length
        while ($afterMember -lt $code.Length -and [char]::IsWhiteSpace($code[$afterMember])) { $afterMember++ }
        $isCall = $afterMember -lt $code.Length -and $code[$afterMember] -eq '('
        $argumentCount = -1
        if ($isCall) { $argumentCount = Get-CallArgumentCount $code $afterMember }
        $ok = $false
        $reason = ""
        foreach ($t in $varTypes[$v]) {
            if ($isCall) {
                if ($argumentCount -lt 0) {
                    $reason = "has an unterminated argument list"
                    continue
                }
                if ($apiMethods.ContainsKey($t) -and $apiMethods[$t].ContainsKey($member)) {
                    if ($apiMethods[$t][$member].Contains($argumentCount)) { $ok = $true; break }
                    $expected = @($apiMethods[$t][$member] | Sort-Object) -join " or "
                    $reason = "expects $expected argument(s), got $argumentCount"
                } else {
                    $reason = "is not a public method"
                }
                continue
            }

            if ($builtinMembers.Contains($member)) { $ok = $true; break }
            if ($apiPropertiesByClass.ContainsKey($t) -and $apiPropertiesByClass[$t].Contains($member)) {
                $ok = $true
                break
            }
            if ($apiMethods.ContainsKey($t) -and
                (($apiMethods[$t].ContainsKey("get$member") -and $apiMethods[$t]["get$member"].Contains(0)) -or
                 ($apiMethods[$t].ContainsKey("set$member") -and $apiMethods[$t]["set$member"].Contains(1)) -or
                 ($apiMethods[$t].ContainsKey($member) -and $apiMethods[$t][$member].Contains(0)))) {
                $ok = $true
                break
            }
            if ($apiStructs.ContainsKey($t) -and $apiStructs[$t].Contains($member)) { $ok = $true; break }
            $reason = "is not in the public API"
        }
        if (-not $ok) {
            $apiProblems += "$($f.Name): '$($am.Groups[2].Value)' $reason on [$($varTypes[$v] -join ', ')] (variable '$($am.Groups[1].Value)')"
        }
    }

    $handlerPattern = '(?im)^\s*(?:(?:Private|Public)\s+)?Sub\s+([a-z_][a-z0-9_]*)_([A-Za-z0-9_]+)\s*\(([^)]*)\)'
    foreach ($sm in [regex]::Matches($code, $handlerPattern)) {
        $v = $sm.Groups[1].Value.ToLowerInvariant()
        if (-not $varTypes.ContainsKey($v)) { continue }
        $ev = $sm.Groups[2].Value.ToLowerInvariant()
        if ($builtinEvents.Contains($ev)) { continue }
        $handlerArity = Get-TopLevelArgumentCount $sm.Groups[3].Value
        $ok = $false
        $reason = "is not declared"
        foreach ($t in $varTypes[$v]) {
            if ($apiEventsByClass.ContainsKey($t) -and $apiEventsByClass[$t].ContainsKey($ev)) {
                $expectedArity = $apiEventsByClass[$t][$ev]
                if ($handlerArity -eq $expectedArity) { $ok = $true; break }
                $reason = "declares $expectedArity argument(s), handler has $handlerArity"
            }
        }
        if (-not $ok) {
            $apiProblems += "$($f.Name): event handler Sub $($sm.Groups[1].Value)_$($sm.Groups[2].Value) $reason for [$($varTypes[$v] -join ', ')]"
        }
    }
}
if ($apiProblems.Count -eq 0) {
    Write-Host "PASS: API members and event handlers match the extracted signatures" -ForegroundColor Green
} else {
    $exitCode = 1
    Write-Host "FAIL: $($apiProblems.Count) API member/event problem(s):" -ForegroundColor Red
    foreach ($p in $apiProblems) { Write-Host "  - $p" -ForegroundColor Red }
}

# --- COMPILE-READINESS: project file + module wiring + file groups + headers ---
$b4a = Get-ChildItem -Path $AppFolder -Filter "*.b4a" -File -ErrorAction SilentlyContinue | Select-Object -First 1
Write-Host ""
Write-Host "=== [P0] COMPILE-READINESS (project file) ===" -ForegroundColor Cyan
if ($null -eq $b4a) {
    $exitCode = 1
    Write-Host "FAIL: no .b4a project file in $AppFolder" -ForegroundColor Red
    exit $exitCode
}
$b4aText = Get-Content $b4a.FullName -Raw

$problems = @()

# .b4a design-text header must be the first content (Build1= on line 1, no
# leading comment block). B4ABuilder throws KeyNotFoundException otherwise.
$b4aFirst = (Get-Content $b4a.FullName -TotalCount 1).TrimStart([char]0xFEFF).Trim()
if ($b4aFirst -notlike "Build1=*") {
    $problems += ".b4a first line is '$b4aFirst' but must be 'Build1=...' (no comment/blank before the design-text header)"
}

# LibraryN wiring
$libraryNames = @()
foreach ($m in [regex]::Matches($b4aText, '(?m)^Library\d+=(.+)$')) { $libraryNames += $m.Groups[1].Value.Trim().ToLowerInvariant() }
$numLibs = -1
if ($b4aText -match '(?m)^NumberOfLibraries=(\d+)') { $numLibs = [int]$Matches[1] }
if ($numLibs -ge 0 -and $numLibs -ne $libraryNames.Count) {
    $problems += "NumberOfLibraries=$numLibs but $($libraryNames.Count) LibraryN lines"
}

# Companion chart wiring (SithasoMPACharts requires LibraryN=sithasompacharts + both #AdditionalJar directives)
$allAppText = $b4aText + "`n" + (($basFiles | ForEach-Object { Get-Content $_.FullName -Raw }) -join "`n")
$nonCommentAppText = (($allAppText -split "`r?`n") | Where-Object { $_ -notmatch "^\s*'" }) -join "`n"
if ($nonCommentAppText -match '(?i)\bSithasoMPACharts\b') {
    if ($libraryNames -notcontains "sithasompacharts") {
        $problems += "SithasoMPACharts referenced in source but 'LibraryN=sithasompacharts' is missing from $($b4a.Name)"
    }
    if ($nonCommentAppText -notmatch '(?mi)^\s*#AdditionalJar:\s*mpChartLib(?:\.jar)?\s*$') {
        $problems += "SithasoMPACharts referenced in source but '#AdditionalJar: mpChartLib' is missing"
    }
    if ($nonCommentAppText -notmatch '(?mi)^\s*#AdditionalJar:\s*kotlin-stdlib-2\.0\.21(?:\.jar)?\s*$') {
        $problems += "SithasoMPACharts referenced in source but '#AdditionalJar: kotlin-stdlib-2.0.21' is missing"
    }
}

# ModuleN wiring
$moduleNames = @()
foreach ($m in [regex]::Matches($b4aText, '(?m)^Module\d+=(.+)$')) { $moduleNames += $m.Groups[1].Value.Trim() }
$numModules = -1
if ($b4aText -match '(?m)^NumberOfModules=(\d+)') { $numModules = [int]$Matches[1] }
if ($moduleNames.Count -eq 0) { $problems += "no ModuleN= lines found" }
if ($numModules -ge 0 -and $numModules -ne $moduleNames.Count) {
    $problems += "NumberOfModules=$numModules but $($moduleNames.Count) ModuleN lines"
}
if ($moduleNames -notcontains "B4XMainPage") {
    $problems += "B4XMainPage not listed as a ModuleN (B4XPages requires it)"
}
foreach ($mn in $moduleNames) {
    $basPath = Join-Path $AppFolder "$mn.bas"
    if (-not (Test-Path $basPath)) { $problems += "module '$mn' has no matching $mn.bas" }
}

# FileN + FileGroupN: one group per file, each file present in Files/
$fileNames = @()
foreach ($m in [regex]::Matches($b4aText, '(?m)^File(\d+)=(.+)$')) { $fileNames += [PSCustomObject]@{ N=[int]$m.Groups[1].Value; Name=$m.Groups[2].Value.Trim() } }
$fileGroupCount = ([regex]::Matches($b4aText, '(?m)^FileGroup\d+=' )).Count
$numFiles = -1
if ($b4aText -match '(?m)^NumberOfFiles=(\d+)') { $numFiles = [int]$Matches[1] }
if ($numFiles -ge 0 -and $numFiles -ne $fileNames.Count) {
    $problems += "NumberOfFiles=$numFiles but $($fileNames.Count) FileN lines"
}
if ($fileGroupCount -ne $fileNames.Count) {
    $problems += "$($fileNames.Count) FileN lines but $fileGroupCount FileGroupN lines (need exactly one FileGroupN=Default Group per FileN, else KeyNotFound)"
}
$filesDir = Join-Path $AppFolder "Files"
foreach ($f in $fileNames) {
    if (-not (Test-Path (Join-Path $filesDir $f.Name))) { $problems += "File$($f.N)=$($f.Name) not found in Files\" }
}

# #AdditionalRes target must exist (template uses project-local 'res')
foreach ($m in [regex]::Matches($b4aText, '(?m)^\s*#AdditionalRes:\s*(.+)$')) {
    $resRel = $m.Groups[1].Value.Trim()
    $resPath = Join-Path $AppFolder $resRel
    if (-not (Test-Path $resPath)) { $problems += "#AdditionalRes: $resRel not found ($resPath)" }
}

# Each .bas design-text header must start with B4A=true on line 1
foreach ($f in $basFiles) {
    $first = (Get-Content $f.FullName -TotalCount 1)
    if ($null -ne $first) {
        $first = $first.TrimStart([char]0xFEFF).Trim()
        if ($first -ne "B4A=true") {
            $problems += "$($f.Name) first line is '$first' but must be 'B4A=true' (no comment/blank before the design-text header)"
        }
    }
}

if ($problems.Count -eq 0) {
    Write-Host "PASS: project file wiring and headers valid" -ForegroundColor Green
} else {
    $exitCode = 1
    Write-Host "FAIL: compile readiness problem(s):" -ForegroundColor Red
    foreach ($p in $problems) { Write-Host "  - $p" -ForegroundColor Red }
}

# --- STATIC LAYOUT & UX QUALITY GATE ---
Write-Host ""
Write-Host "=== [P0/P2] STATIC LAYOUT & UX QUALITY GATE ([P0] violations, [P2] advisories) ===" -ForegroundColor Cyan
$layoutProblems = @()
$warnings = @()

foreach ($f in $basFiles) {
    $text = Get-Content $f.FullName -Raw
    
    # Check 1: AutoFit called if B4XDaisyPageScroll is referenced
    if ($text -match 'B4XDaisyPageScroll' -or $text -match '\bpageScroll\b') {
        if ($text -notmatch '(?i)\.AutoFit\b') {
            $layoutProblems += "$($f.Name) uses B4XDaisyPageScroll but never calls .AutoFit (RULE-LAYOUT-003: required at end of scroll rendering)"
        }
    }
    
    # Check 2: navbar.getView.BringToFront anti-pattern
    if ($text -match '(?i)\.getView\.BringToFront') {
        $layoutProblems += "$($f.Name) calls .getView.BringToFront (RULE-INTERACT-001: call .BringToFront directly on the component)"
    }

    # Check 3: Empty Catch block detection (RULE-CODE-002)
    if ($text -match '(?m)^\s*Catch\s*[\r\n]+\s*End\s*Try') {
        $warnings += "$($f.Name) has empty Catch block(s) without structured logging (RULE-CODE-002: log with LastException.Message)"
    }
    
    # Check 4: Gesture components without touch interception protection (RULE-INTERACT-002)
    $hasGestureComp = ($text -match 'B4XDaisyColorWheel' -or $text -match 'B4XDaisyRange' -or $text -match 'B4XDaisyDualRange' -or $text -match 'B4XDaisyCarousel')
    $hasScrollContainer = ($text -match 'B4XDaisyPageScroll' -or $text -match 'ScrollView' -or $text -match 'HorizontalScrollView')
    if ($hasGestureComp -and $hasScrollContainer) {
        if ($text -notmatch 'DisallowParentIntercept' -and $text -notmatch 'requestDisallowInterceptTouchEvent') {
            $warnings += "$($f.Name) embeds gesture/range components inside a scroll container without DisallowParentIntercept (RULE-INTERACT-002)"
        }
    }

    # Check 5: Hungarian prefix spot-check (RULE-CODE-001) -- advisory L3
    if ($text -match '(?m)^\s*Sub\s+\w+\s*\(\s*[A-Z][a-z]+ As ') {
        if ($text -match '(?m)Sub\s+\w+\s*\(\s*(sText|iLeft|bEnabled|vParent|mProps|lst\w+)\b') {
            # has at least one correctly prefixed param -> not warned
        } else {
            $warnings += "$($f.Name) params lack Hungarian prefixes (RULE-CODE-001: sText,iLeft,bEnabled,vParent,mProps,lstItems)"
        }
    }

    # Check 6: B4XDaisyPageScroll.Clear before render (RULE-LAYOUT-001) -- advisory
    if ($text -match 'B4XDaisyPageScroll' -and $text -match 'RenderPage|RenderContent') {
        if ($text -notmatch '\.Clear\b') {
            $warnings += "$($f.Name) renders scroll content but never calls .Clear (RULE-LAYOUT-001: Clear before re-render on resize)"
        }
    }

    # Check 7: Hardcoded px without dip (RULE-ANTI-003) -- advisory
    $pxHits = [regex]::Matches($text, '(?m)\b(Width|Height|Left|Top)\s*=\s*\d+\b(?!dip)')
    if ($pxHits.Count -gt 0) {
        # filter known non-B4XView numeric assigns (constants) -- keep warn light
        $warnings += "$($f.Name) has raw pixel assign without dip -- verify RULE-ANTI-003"
    }
}

if ($layoutProblems.Count -eq 0) {
    Write-Host "PASS: static layout rules (AutoFit, BringToFront) satisfied" -ForegroundColor Green
} else {
    $exitCode = 1
    Write-Host "FAIL: static layout violation(s):" -ForegroundColor Red
    foreach ($lp in $layoutProblems) { Write-Host "  - $lp" -ForegroundColor Red }
}

if ($warnings.Count -gt 0) {
    Write-Host "WARN [P2]: Quality and UX advisory warning(s):" -ForegroundColor Yellow
    foreach ($w in $warnings) { Write-Host "  - $w" -ForegroundColor Yellow }
}

# --- SUMMARY RESULT ---
if ($problems.Count -eq 0 -and $layoutProblems.Count -eq 0 -and $invented.Count -eq 0 -and $apiProblems.Count -eq 0) {
    Write-Host ""
    Write-Host "RESULT: PASS (all conformance, API member, compile-readiness, and UX layout checks passed)" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "RESULT: FAIL [P0] (fix errors above before ./install.ps1)" -ForegroundColor Red
}
exit $exitCode