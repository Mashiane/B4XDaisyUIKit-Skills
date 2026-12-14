<#
.SYNOPSIS
    Fast negative-knowledge pre-scan for generated B4XDaisyUIKit .bas files.

.DESCRIPTION
    Runs BEFORE verify-conformance.ps1. Catches the bans that the conformance
    gate does NOT check (the negative-knowledge list), so they are fixed before
    the authoritative gate runs. Cheap grep pass, no manifest parsing.

    ERROR (exit 1) = unambiguous rule violations:
      1. Web tech in .bas      - <html, class=, tailwind, <div, <css, style=, <script
      2. Flex/Grid layout ban  - B4XDaisyFlexPanel, B4XDaisyFlexLayout, B4XDaisyGrid

    WARN (exit 0, advisory) = likely bugs to review:
      3. Parent.AddView        - .AddView( present; confirm not mounting a B4XDaisy
                                  component (native panels legitimately use AddView)
      4. Direct sizing         - .Width = N / .Height = N on components (RULE-MOUNT)
      5. Broken validator      - ValidateRequiredControls / ValidateControls(List)
      6. Documented-only used  - ChatBubble, CardActions, CardBody, CardTitle,
                                  CollapseContent, CollapseTitle (need user approval)

    B4XDaisy*.bas (library source) is skipped; scan targets app-authored pages.

    This is advisory shift-left. verify-conformance.ps1 remains the gate.

.PARAMETER AppFolder
    The generated app folder (contains B4XMainPage.bas + page .bas).

.EXAMPLE
    ./pre-scan.ps1 -AppFolder C:\b4a\workspace\MyStore
#>

param(
    [Parameter(Mandatory = $true)][string]$AppFolder
)

$ErrorActionPreference = "Stop"
$exitCode = 0

if (-not (Test-Path $AppFolder)) {
    Write-Host "ERROR: app folder not found: $AppFolder" -ForegroundColor Red
    exit 1
}

$basFiles = Get-ChildItem -Path $AppFolder -Filter "*.bas" -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -notlike 'B4XDaisy*.bas' }
if ($basFiles.Count -eq 0) {
    Write-Host "ERROR: no app .bas files in $AppFolder (B4XDaisy*.bas library source is skipped)" -ForegroundColor Red
    exit 1
}

$errors = @()
$warnings = @()

# Dynamically read Documented-only components from component-manifest.md (fallback to known set if absent)
$docOnly = @()
$manifestPath = Join-Path $PSScriptRoot "..\..\b4xdaisyuikit\references\component-manifest.md"
if (Test-Path $manifestPath) {
    foreach ($mline in (Get-Content $manifestPath)) {
        if ($mline -match '^\|\s*(B4XDaisy[A-Za-z0-9_]+)\s*\|\s*Documented-only\s*\|') {
            $docOnly += $Matches[1]
        }
    }
}
if ($docOnly.Count -eq 0) {
    $docOnly = @(
        'B4XDaisyBoomPathManager','B4XDaisyBoxModel','B4XDaisyButtonPlaceManager',
        'B4XDaisyCardActions','B4XDaisyCardBody','B4XDaisyCardTitle',
        'B4XDaisyChatBubble','B4XDaisyCollapseContent','B4XDaisyCollapseTitle',
        'B4XDaisyCountdownItem','B4XDaisyPiecePlaceManager','B4XDaisyPocketBase'
    )
}

foreach ($f in $basFiles) {
    $rawLines = Get-Content $f.FullName
    # Strip B4X single-quote comment lines so comments do not trigger false positives
    $text = (($rawLines | Where-Object { $_ -notmatch "^\s*'" }) -join "`n")
    $name = $f.Name

    # 1. Web tech ban (NEG-001 - NEG-004) - native B4X only, no HTML/CSS/Tailwind/WebView.
    if ($text -match '<\s*/?(html|head|body|div|span|script|style|css|table|tr|td|th|button|input|form|img|nav|section|header|footer|ul|ol|li|label|p|h[1-6])\b') {
        $errors += "$name : [NEG-001] HTML tag detected - native B4X only, no HTML/CSS/Tailwind/WebView"
    }
    if ($text -match '(?i)\b(WebView|LoadHtml)\b') {
        $errors += "$name : [NEG-004] WebView / LoadHtml detected - native B4X views only"
    }
    if ($text -match '(?<![\w.])class\s*=\s*["'']') {
        $warnings += "$name : [NEG-002] class= attribute syntax found - review, could be an HTML class string (native B4X uses token setters, not class=)"
    }

    # 2. Flex/Grid layout ban (NEG-008, NEG-009) - banned layout containers.
    if ($text -match 'B4XDaisyFlexPanel|B4XDaisyFlexLayout|B4XDaisyGrid') {
        $errors += "$name : [NEG-008/NEG-009] banned layout container (FlexPanel/FlexLayout/Grid) - use B4XDaisyScaffold/Column/Row or PageScroll"
    }

    # 3. Parent.AddView (NEG-013) - mounting B4XDaisy components must use .AddToParent.
    # Native panels legitimately call .AddView for non-B4XDaisy views, so this
    # is a WARN for review, not a hard fail.
    if ($text -match '\.AddView\s*\(') {
        $warnings += "$name : [NEG-013] .AddView(...) found - confirm it is not mounting a B4XDaisy component (use component.AddToParent)"
    }

    # 4. Direct sizing on components (NEG-006) - use AddToParent with explicit dimensions.
    $directSize = [regex]::Matches($text, '(?mi)\.\s*(Width|Height)\s*=\s*\d')
    if ($directSize.Count -gt 0) {
        $warnings += "$name : [NEG-006] $($directSize.Count) direct .Width/.Height = N assignment(s) - confirm not on a B4XDaisy component (use AddToParent)"
    }

    # 5. Broken validator (NEG-027) - ValidateRequiredControls throws + non-short-circuit And.
    if ($text -match 'ValidateRequiredControls|ValidateControls\s*\(') {
        $warnings += "$name : [NEG-027] ValidateRequiredControls/ValidateControls(List) is broken - use per-component Validate() + branch"
    }

    # 6. Documented-only components used without approval (NEG-029, NEG-038).
    foreach ($d in $docOnly) {
        if ($text -match $d) {
            $warnings += "$name : [NEG-029/NEG-038] $d is Documented-only - needs explicit user approval before use"
        }
    }

    # 7. Mechanical finish counts (anti-slop: inert handlers, CTA sprawl, chrome emoji, radius drift, duplicate intent labels).
    foreach ($subMatch in [regex]::Matches($text, '(?ms)^\s*(?:Private|Public)?\s*Sub\s+([A-Za-z0-9_]+_Click)\s*\([^\)]*\)\s*(.*?)^\s*End Sub')) {
        $subName = $subMatch.Groups[1].Value
        $subBody = ($subMatch.Groups[2].Value -split "`r?`n" | Where-Object { $_.Trim() -ne '' }) -join "`n"
        if ($subBody -eq '' -or $subBody -match '(?i)\b(TODO|not implemented|coming soon)\b') {
            $warnings += "$name : [FINISH-INERT] $subName has an empty or placeholder body"
        }
    }

    $btnVars = @{}
    foreach ($bm in [regex]::Matches($text, '(?mi)\b(?:Private|Public|Dim)\s+([A-Za-z0-9_]+)\s+As\s+B4XDaisyButton\b')) {
        $btnVars[$bm.Groups[1].Value.ToLowerInvariant()] = $bm.Groups[1].Value
    }
    if ($name -notlike 'B4XMainPage*' -and $btnVars.Count -gt 0) {
        $primaryButtons = New-Object System.Collections.Generic.HashSet[string]
        $intentBuckets = @{
            save   = New-Object System.Collections.Generic.HashSet[string]
            start  = New-Object System.Collections.Generic.HashSet[string]
            cancel = New-Object System.Collections.Generic.HashSet[string]
            next   = New-Object System.Collections.Generic.HashSet[string]
        }
        foreach ($vLower in $btnVars.Keys) {
            $esc = [regex]::Escape($vLower)
            if ($text -match "(?i)\b$esc\s*\.(?:\s*set)?Variant\s*(?:=\s*|\(\s*)`"primary`"") {
                [void]$primaryButtons.Add($btnVars[$vLower])
            }
            foreach ($tm in [regex]::Matches($text, "(?i)\b$esc\s*\.(?:\s*set)?Text\s*(?:=\s*|\(\s*)`"([^`"]{1,40})`"")) {
                $lbl = ($tm.Groups[1].Value.Trim().ToLowerInvariant() -replace '\s+', ' ')
                if ($lbl -match '^(?:save|save changes|apply|update)$') { [void]$intentBuckets['save'].Add($lbl) }
                elseif ($lbl -match '^(?:get started|start(?: now| free)?|begin|try (?:it|now))$') { [void]$intentBuckets['start'].Add($lbl) }
                elseif ($lbl -match '^(?:cancel|dismiss|close)$') { [void]$intentBuckets['cancel'].Add($lbl) }
                elseif ($lbl -match '^(?:continue|next|proceed)$') { [void]$intentBuckets['next'].Add($lbl) }
            }
        }
        if ($primaryButtons.Count -gt 1) {
            $warnings += "$name : [FINISH-CTA] $($primaryButtons.Count) B4XDaisyButton controls use Variant=`"primary`" ($(($primaryButtons | Sort-Object) -join ', ')) - keep 1 primary CTA per viewport"
        }
        foreach ($k in $intentBuckets.Keys) {
            if ($intentBuckets[$k].Count -gt 1) {
                $warnings += "$name : [FINISH-DUP-LABEL] Multiple labels for intent '$k': $(($intentBuckets[$k] | Sort-Object) -join ', ')"
            }
        }
    }

    if ($text -match '\.(?:Text|Title|Subtitle|LabelAbove)\s*=\s*"[^"]*[\uD83C-\uDBFF][\uDC00-\uDFFF]') {
        $warnings += "$name : [FINISH-EMOJI] Emoji glyph detected in UI chrome Text/Title/LabelAbove - use SVG icon from Files/ instead"
    }

    $radii = New-Object System.Collections.Generic.HashSet[string]
    foreach ($rm in [regex]::Matches($text, '(?i)\.(?:\s*set)?Rounded\s*(?:=\s*|\(\s*)"([^"]+)"')) {
        $rv = $rm.Groups[1].Value.Trim().ToLowerInvariant()
        if ($rv -ne 'theme' -and $rv -ne '') { [void]$radii.Add($rv) }
    }
    if ($radii.Count -gt 2) {
        $warnings += "$name : [FINISH-RADIUS] $($radii.Count) distinct Rounded tokens used ($(($radii | Sort-Object) -join ', ')) - lock to a single radius scale"
    }

    # 8. Bitmap resize hygiene (Native Feel / P2) - raw LoadBitmap without LoadBitmapResize risks OOM / jank.
    if ($text -match '(?i)\bxui\.LoadBitmap\s*\(' -and $text -notmatch '(?i)LoadBitmapResize') {
        $warnings += "$name : [PERF-BITMAP] Raw xui.LoadBitmap(...) found without LoadBitmapResize(...) - size bitmaps to container dip dimensions"
    }

    # 9. Motion duration ceiling (Emil / design-quality-playbook) - ShiftSiblingsBelow > 300ms feels sluggish.
    foreach ($sm in [regex]::Matches($text, '(?i)ShiftSiblingsBelow\s*\([^,]+,[^,]+,\s*(\d+)\s*\)')) {
        $ms = [int]$sm.Groups[1].Value
        if ($ms -gt 300) {
            $warnings += "$name : [MOTION-DURATION] ShiftSiblingsBelow duration ${ms}ms > 300ms ceiling - keep UI settle transitions <= 250ms"
        }
    }
}

# --- Report ---
Write-Host ""
Write-Host "=== PRE-SCAN (negative-knowledge bans) ===" -ForegroundColor Cyan

if ($errors.Count -eq 0) {
    Write-Host "PASS: no unambiguous ban violations" -ForegroundColor Green
} else {
    $exitCode = 1
    Write-Host "FAIL: $($errors.Count) ban violation(s):" -ForegroundColor Red
    foreach ($e in $errors) { Write-Host "  - $e" -ForegroundColor Red }
}

if ($warnings.Count -gt 0) {
    Write-Host "WARN: $($warnings.Count) advisory finding(s) (review before verify-conformance):" -ForegroundColor Yellow
    foreach ($w in $warnings) { Write-Host "  - $w" -ForegroundColor Yellow }
}

if ($errors.Count -eq 0 -and $warnings.Count -eq 0) {
    Write-Host "RESULT: CLEAN (no bans, no advisories)" -ForegroundColor Green
} elseif ($errors.Count -eq 0) {
    Write-Host "RESULT: WARN (advisories only, fix if real before verify-conformance)" -ForegroundColor Yellow
} else {
    Write-Host "RESULT: FAIL (fix ban violations, then pre-scan again, then verify-conformance)" -ForegroundColor Red
}
exit $exitCode