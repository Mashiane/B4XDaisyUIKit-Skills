$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$gate = Join-Path $root 'skills\b4x-verify\references\verify-conformance.ps1'
$shell = (Get-Process -Id $PID).Path
$tempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("verify-conformance-" + [guid]::NewGuid().ToString('N'))
$referenceRoot = Join-Path $tempRoot 'references'
$appRoot = Join-Path $tempRoot 'app'
$manifest = Join-Path $referenceRoot 'component-manifest.md'
$apiCatalog = Join-Path $referenceRoot 'component-api.json'
$apiEvents = Join-Path $referenceRoot 'component-events.json'
$apiProperties = Join-Path $referenceRoot 'component-properties.json'
$tests = New-Object System.Collections.Generic.List[string]
$failures = New-Object System.Collections.Generic.List[string]

function Write-Fixture([string]$Path, [string]$Content) {
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}

function Invoke-Gate([string]$ApiPropsPath = $apiProperties) {
    $output = & $shell -NoProfile -ExecutionPolicy Bypass -File $gate `
        -AppFolder $appRoot -Manifest $manifest -ApiCatalog $apiCatalog `
        -ApiEvents $apiEvents -ApiProperties $ApiPropsPath 2>&1
    return @{
        ExitCode = $LASTEXITCODE
        Output = ($output | Out-String)
    }
}

function Assert-Gate([string]$Name, [string]$Source, [int]$ExpectedExit, [string]$ExpectedText = '') {
    Write-Fixture (Join-Path $appRoot 'B4XMainPage.bas') $Source
    $result = Invoke-Gate
    $tests.Add($Name)
    if ($result.ExitCode -ne $ExpectedExit) {
        $failures.Add("$Name`: expected exit $ExpectedExit, got $($result.ExitCode).`n$($result.Output)")
        return
    }
    if ($ExpectedText -and $result.Output -notmatch [regex]::Escape($ExpectedText)) {
        $failures.Add("$Name`: expected output to contain '$ExpectedText'.`n$($result.Output)")
    }
}

try {
    New-Item -ItemType Directory -Path $referenceRoot -Force | Out-Null
    New-Item -ItemType Directory -Path $appRoot -Force | Out-Null

    $repoReferences = Join-Path $root 'skills\b4xdaisyuikit\references'
    $repoManifest = Join-Path $repoReferences 'component-manifest.md'
    $repoCorpusApp = Join-Path $tempRoot 'repo-corpus-app'
    New-Item -ItemType Directory -Path $repoCorpusApp -Force | Out-Null
    $repoCorpusOutput = & $shell -NoProfile -ExecutionPolicy Bypass -File $gate `
        -AppFolder $repoCorpusApp -Manifest $repoManifest 2>&1
    $repoCorpusText = $repoCorpusOutput | Out-String
    $tests.Add('repository API corpus is complete and parseable')
    if ($LASTEXITCODE -ne 1 -or $repoCorpusText -notmatch 'ERROR: no \.bas files' -or
        $repoCorpusText -match 'API corpus integrity check failed|BLOCKED: required API corpus') {
        $failures.Add("repository API corpus is incomplete or invalid.`n$repoCorpusText")
    }

    $repoPocketBaseApp = Join-Path $tempRoot 'repo-pb-app'
    New-Item -ItemType Directory -Path $repoPocketBaseApp -Force | Out-Null
    Write-Fixture (Join-Path $repoPocketBaseApp 'approved-components.json') '["B4XDaisyPocketBase"]'
    Write-Fixture (Join-Path $repoPocketBaseApp 'TestPb.b4a') @'
Build1=fixture
NumberOfModules=1
Module1=B4XMainPage
'@
    Write-Fixture (Join-Path $repoPocketBaseApp 'B4XMainPage.bas') @'
B4A=true
Sub Class_Globals
    Public pb As B4XDaisyPocketBase
End Sub

Private Sub Render
    pb.Initialize(Me, "pb", "https://example.invalid", "posts")
    pb.SetField("title", "hello")
    Wait For (pb.CREATE) Complete (res As Map)
    If pb.Success Then Log("ok")
End Sub
'@
    $repoPbOutput = & $shell -NoProfile -ExecutionPolicy Bypass -File $gate `
        -AppFolder $repoPocketBaseApp -Manifest $repoManifest 2>&1
    $repoPbText = $repoPbOutput | Out-String
    $tests.Add('repository corpus accepts extracted PocketBase bare Subs and Public fields')
    if ($LASTEXITCODE -ne 0 -or $repoPbText -notmatch 'RESULT: PASS') {
        $failures.Add("repository PocketBase conformance failed.`n$repoPbText")
    }

    Write-Fixture $manifest @'
## Support index
| Component | Status | Demo pages |
|---|---|---|
| B4XDaisyButton | Demo-referenced | — |
| B4XDaisyPocketBase | Documented-only | — |
'@
    @{
        generated = 'fixture'
        components = @{
            B4XDaisyButton = @(
                @{ signature = 'Initialize(Callback As Object, EventName As String)' }
                @{ signature = 'setText(Value As String)' }
                @{ signature = 'getText As String' }
                @{ signature = 'Refresh' }
                @{ signature = 'setActive(Value As Boolean)' }
            )
            B4XDaisyPocketBase = @(
                @{ signature = 'Initialize(Module As Object, EventName As String, Url As String, Table As String) As B4XDaisyPocketBase' }
                @{ signature = 'ListKeys As ResumableSub' }
                @{ signature = 'GetJWTPayload(Token As String) As Map' }
            )
        }
    } | ConvertTo-Json -Depth 20 | ForEach-Object { Write-Fixture $apiCatalog $_ }
    @{
        generated = 'fixture'
        components = @{
            B4XDaisyButton = @(@{ signature = 'Click(Tag As Object)' })
            B4XDaisyPocketBase = @(
                @{ signature = 'Connect(data As Map)' }
                @{ signature = 'AuthChange(Token As String, Model As Map)' }
                @{ signature = 'BeforeSend(url As Object, options As Object)' }
            )
        }
    } | ConvertTo-Json -Depth 20 | ForEach-Object { Write-Fixture $apiEvents $_ }
    @{
        generated = 'fixture'
        components = @{
            B4XDaisyButton = @{
                designer = @(@{ key = 'Text' }, @{ key = 'Active' })
                fields = @()
                types = @(@{
                    name = 'B4XDaisyButtonResult'
                    fields = @(@{ name = 'Success' })
                })
            }
            B4XDaisyPocketBase = @{
                designer = @()
                fields = @()
                types = @()
            }
        }
    } | ConvertTo-Json -Depth 20 | ForEach-Object { Write-Fixture $apiProperties $_ }

    Write-Fixture (Join-Path $appRoot 'approved-components.json') '["B4XDaisyPocketBase"]'
    Write-Fixture (Join-Path $appRoot 'TestApp.b4a') @'
Build1=fixture
NumberOfModules=1
Module1=B4XMainPage
'@

    $cleanSource = @'
B4A=true
Sub Class_Globals
    Private btn As B4XDaisyButton
    Private buttonResult As B4XDaisyButtonResult
    Public pb As B4XDaisyPocketBase
    Dim localButton As B4XDaisyButton
End Sub

Private Sub Render
    btn.Initialize(Me, "btn")
    btn.Text = "ok"
    btn.setText("ok")
    btn.Refresh
    btn.Active = True
    If buttonResult.Success Then Log("ok")
    pb.Initialize(Me, "pb", "https://example.invalid", "records")
    Wait For (pb.ListKeys) Complete (keys As List)
    ' pb.GetList(1, 20, "created DESC", "")
    Log("btn.SetComponent(""btn"") is quoted text, not an API call")
End Sub

Sub pb_Connect(data As Map)
End Sub

Private Sub pb_AuthChange(Token As String, Model As Map)
End Sub

Public Sub pb_BeforeSend(url As Object, options As Object)
End Sub

Private Sub btn_Click(Tag As Object)
End Sub
'@
    Assert-Gate 'clean Public/Private/Dim declarations and event handlers' $cleanSource 0 'RESULT: PASS'

    Assert-Gate 'unknown class fails' ($cleanSource.Replace('Dim localButton As B4XDaisyButton', 'Dim localButton As B4XDaisyMadeUp')) 1 'B4XDaisyMadeUp'
    Assert-Gate 'unknown property fails' ($cleanSource.Replace('btn.Active = True', 'btn.NotAProperty = True')) 1 'NotAProperty'
    Assert-Gate 'unknown method and web API leakage fail' ($cleanSource.Replace('btn.Refresh', 'btn.SetComponent("btn")')) 1 'SetComponent'
    Assert-Gate 'unsupported PocketBase method fails' ($cleanSource.Replace('pb.ListKeys', 'pb.GetList')) 1 'GetList'
    Assert-Gate 'unlisted fixture PocketBase create method fails' ($cleanSource.Replace('pb.ListKeys', 'pb.CREATE')) 1 'CREATE'
    Assert-Gate 'unlisted fixture PocketBase setter fails' ($cleanSource.Replace('pb.ListKeys', 'pb.SetField("title", "value")')) 1 'SetField'
    Assert-Gate 'unlisted fixture PocketBase field fails' ($cleanSource.Replace('Wait For (pb.ListKeys) Complete (keys As List)', 'If pb.Success Then Log("saved")')) 1 'Success'
    Assert-Gate 'wrong method argument count fails' ($cleanSource.Replace('btn.setText("ok")', 'btn.setText("ok", "extra")')) 1 'expects 1 argument(s), got 2'
    Assert-Gate 'unknown event fails' ($cleanSource.Replace('Sub pb_Connect(data As Map)', 'Sub pb_Unlisted(data As Map)')) 1 'pb_Unlisted'
    Assert-Gate 'wrong event argument count fails' ($cleanSource.Replace('Sub pb_Connect(data As Map)', 'Sub pb_Connect()')) 1 'handler has 0'

    $savedApi = [System.IO.File]::ReadAllText($apiCatalog)
    try {
        $partialApi = @{
            generated = 'fixture'
            components = @{
                B4XDaisyButton = @(@{ signature = 'Refresh' })
            }
        } | ConvertTo-Json -Depth 20
        Write-Fixture $apiCatalog $partialApi
        $result = Invoke-Gate
        $tests.Add('missing component API entry blocks')
        if ($result.ExitCode -ne 1 -or $result.Output -notmatch 'no complete entry') {
            $failures.Add("missing component API entry blocks: expected a corpus error.`n$($result.Output)")
        }
    } finally {
        Write-Fixture $apiCatalog $savedApi
    }

    $result = Invoke-Gate (Join-Path $referenceRoot 'missing-properties.json')
    $tests.Add('missing required corpus fixture blocks')
    if ($result.ExitCode -ne 1 -or $result.Output -notmatch 'BLOCKED: required API corpus file is missing') {
        $failures.Add("missing required corpus fixture blocks: expected BLOCKED.`n$($result.Output)")
    }

    Write-Output "verify-conformance tests: $($tests.Count) case(s), $($failures.Count) failure(s)"
    foreach ($failure in $failures) { Write-Output "FAIL: $failure" }
    if ($failures.Count -gt 0) { exit 1 }
} finally {
    if (Test-Path -LiteralPath $tempRoot) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force
    }
}
