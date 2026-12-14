<#
.SYNOPSIS
    Validate markdown documentation structure across B4XDaisyUIKit-Skills.
.DESCRIPTION
    Enforces:
      - No undefined NEG-* or RULE-* citations outside exempted README/template files.
      - No broken relative markdown file links or heading anchors.
      - Every guide under skills/b4xdaisyuikit/references/*.md and chapters/*.md is reachable
        from skills/b4xdaisyuikit/SKILL.md or an already-linked skill/reference doc.
    Exit codes: 0 = PASS, 1 = FAIL.
#>
param(
    [string]$Root = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"

$skillsRoot = Join-Path $Root "skills"
$coreSkill = Join-Path $skillsRoot "b4xdaisyuikit"
$mdFiles = Get-ChildItem -LiteralPath $skillsRoot -Recurse -Filter "*.md" -File

$definedIds = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
foreach ($f in $mdFiles) {
    $text = [System.IO.File]::ReadAllText($f.FullName, [System.Text.UTF8Encoding]::new($false))
    foreach ($m in [regex]::Matches($text, '(?m)^(?:#{2,4}\s+|[-*]\s+\*\*`?|\|\s*\*\*`?)(NEG-\d+|RULE-[A-Z]+-\d+)\b')) {
        [void]$definedIds.Add($m.Groups[1].Value)
    }
}

$errors = New-Object System.Collections.Generic.List[string]
$referencedIds = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

foreach ($f in $mdFiles) {
    $rel = $f.FullName.Substring($Root.Length).TrimStart('\', '/').Replace('\', '/')
    $text = [System.IO.File]::ReadAllText($f.FullName, [System.Text.UTF8Encoding]::new($false))
    $lines = $text -split "`r?`n"

    # Strip fenced code blocks and template placeholder IDs
    $outside = New-Object System.Text.StringBuilder
    $inFence = $false
    foreach ($line in $lines) {
        if ($line -match '^\s*```') { $inFence = -not $inFence; continue }
        if (-not $inFence) { [void]$outside.AppendLine($line) }
    }
    $cleanText = $outside.ToString()

    if ($rel -notmatch 'template\.md$') {
        foreach ($m in [regex]::Matches($cleanText, '\b(NEG-\d+|RULE-[A-Z]+-\d+)\b')) {
            $id = $m.Groups[1].Value
            [void]$referencedIds.Add($id)
            if (-not $definedIds.Contains($id)) {
                $errors.Add("Undefined $id referenced in $rel")
            }
        }
    }

    foreach ($m in [regex]::Matches($cleanText, '\]\(([^)#:\s][^)#]*?)(?:#([^)]+))?\)')) {
        $targetRaw = $m.Groups[1].Value.Trim()
        if ($targetRaw -match '^(?:https?:|mailto:|#)') { continue }
        $targetRel = $targetRaw -replace '/', '\'
        $resolved = Join-Path $f.DirectoryName $targetRel
        if (-not (Test-Path -LiteralPath $resolved)) {
            $errors.Add("Broken relative link in ${rel}: $targetRaw")
            continue
        }
        if ($m.Groups[2].Success -and $resolved.EndsWith('.md', [System.StringComparison]::OrdinalIgnoreCase)) {
            $anchor = ($m.Groups[2].Value.Trim().TrimStart('#')).ToLowerInvariant()
            $targetText = [System.IO.File]::ReadAllText($resolved, [System.Text.UTF8Encoding]::new($false))
            $found = $false
            foreach ($h in [regex]::Matches($targetText, '(?m)^#+\s+(.+)$')) {
                $slug = ($h.Groups[1].Value.ToLowerInvariant() -replace '[^a-z0-9\s-]', '').Trim() -replace '\s+', '-'
                if ($slug -eq $anchor -or $slug.Contains($anchor) -or $anchor.Contains($slug)) {
                    $found = $true
                    break
                }
            }
            if (-not $found) {
                $errors.Add("Broken anchor '#$anchor' in ${rel} -> $targetRaw")
            }
        }
    }
}

# Check reachability of b4xdaisyuikit/references/*.md and chapters/*.md from SKILL.md / sibling skills
$allLinksCorpus = ($mdFiles | ForEach-Object { [System.IO.File]::ReadAllText($_.FullName, [System.Text.UTF8Encoding]::new($false)) }) -join "`n"
foreach ($sub in @("references", "chapters")) {
    $dir = Join-Path $coreSkill $sub
    if (-not (Test-Path -LiteralPath $dir)) { continue }
    foreach ($doc in (Get-ChildItem -LiteralPath $dir -Filter "*.md" -File)) {
        if ($allLinksCorpus -notmatch [regex]::Escape($doc.Name)) {
            $errors.Add("Unlinked $sub doc: skills/b4xdaisyuikit/$sub/$($doc.Name)")
        }
    }
}

$ruleCount = @($definedIds | Where-Object { $_ -like 'RULE-*' }).Count
$negCount = @($definedIds | Where-Object { $_ -like 'NEG-*' }).Count
Write-Host "validate-doc-structure: $($mdFiles.Count) files, $ruleCount RULE-* defs, $negCount NEG-* defs, $($errors.Count) error(s)"
foreach ($e in $errors) { Write-Host "ERROR: $e" -ForegroundColor Red }
if ($errors.Count -gt 0) { exit 1 } else { exit 0 }
