<#
.SYNOPSIS
    Checks the redirects, files and headers of a deployed documentation site against site-tests.tsv.
.DESCRIPTION
    Each line of site-tests.tsv is a request made without following redirects: its status, the end of its Location header and
    some response headers are compared with the expected ones. Every failure is listed, then the script fails if there's one.
.PARAMETER BaseUrl
    The site, i.e. https://doc.stride3d.net or https://staging.doc.stride3d.net.
.PARAMETER Slot
    production (the default) or staging: the Cache-Control that the files must have.
.PARAMETER Tests
    The checks, site-tests.tsv next to this script by default.
.PARAMETER RetryMinutes
    How long to check the failed lines again, once a minute, before failing: Front Door takes minutes to apply a change of its
    rules or a purge. 0 (the default) fails at once.
.EXAMPLE
    .\Test-Site.ps1 -BaseUrl https://staging.doc.stride3d.net -Slot staging
#>

param (
    [Parameter(Mandatory)]
    [string]$BaseUrl,
    [ValidateSet('production', 'staging')]
    [string]$Slot = 'production',
    [string]$Tests,
    [int]$RetryMinutes = 0
)

$ErrorActionPreference = 'Stop'

# Not a default value of the parameter: Windows PowerShell leaves $PSScriptRoot empty there
if (-not $Tests) { $Tests = Join-Path $PSScriptRoot 'site-tests.tsv' }

$latest = (Get-Content (Join-Path $PSScriptRoot 'versions.json') -Raw -Encoding UTF8 | ConvertFrom-Json).latest
$cacheControl = if ($Slot -eq 'staging') { 'no-cache' } else { 'max-age=3600' }
$BaseUrl = $BaseUrl.TrimEnd('/')

Add-Type -AssemblyName System.Net.Http
$handler = [System.Net.Http.HttpClientHandler]::new()
$handler.AllowAutoRedirect = $false
$client = [System.Net.Http.HttpClient]::new($handler)
$client.Timeout = [TimeSpan]::FromSeconds(30)
$client.DefaultRequestHeaders.UserAgent.ParseAdd('stride-docs-site-tests')

# The problems of a line of the tests, none when the site answers as expected
function Test-Line {
    param ([string]$Line)
    $columns = $Line.Replace('{latest}', $latest).Replace('{cache-control}', $cacheControl) -split "`t"
    $path, $status = $columns[0], [int]$columns[1]
    $location = if ($columns.Count -gt 2) { $columns[2] } else { '' }
    $headers = if ($columns.Count -gt 3) { $columns[3] -split '; ' } else { @() }

    # No answer (DNS, certificate, timeout...) is a problem of the line too, so that it's checked again until the deadline
    try { $response = $client.GetAsync("$BaseUrl$path").GetAwaiter().GetResult() }
    catch { return "$path : $($_.Exception.GetBaseException().Message)" }
    $problems = @()
    if ([int]$response.StatusCode -ne $status) { $problems += "status $([int]$response.StatusCode), expected $status" }
    $actualLocation = if ($response.Headers.Location) { $response.Headers.Location.OriginalString } else { '' }
    if ($location -and $location -ne '*' -and -not $actualLocation.EndsWith($location)) {
        $problems += "Location '$actualLocation', expected ...$location"
    }
    foreach ($header in $headers) {
        $name, $expected = $header -split ': ', 2
        $values = $null
        if (-not $response.Headers.TryGetValues($name, [ref]$values)) { $response.Content.Headers.TryGetValues($name, [ref]$values) | Out-Null }
        $actual = if ($values) { $values -join ', ' } else { '' }
        # i.e. Content-Type: text/html matches text/html; charset=utf-8
        if (-not $actual.StartsWith($expected)) { $problems += "$name '$actual', expected '$expected'" }
    }
    $response.Dispose()
    if ($problems) { "$path : $($problems -join '; ')" }
}

$lines = @(Get-Content $Tests -Encoding UTF8 | Where-Object { $_.Trim() -and -not $_.StartsWith('#') })
$deadline = (Get-Date).AddMinutes($RetryMinutes)
$remaining = $lines
while ($true) {
    $failed = @()
    foreach ($line in $remaining) {
        $problem = Test-Line $line
        if ($problem) {
            $failed += $line
            Write-Host -ForegroundColor Red "FAIL $problem"
        } else {
            Write-Host "ok   $(($line.Replace('{latest}', $latest) -split "`t")[0])"
        }
    }
    if (-not $failed -or (Get-Date) -gt $deadline) { break }
    Write-Host "$($failed.Count) checks failed: checking them again in a minute"
    Start-Sleep -Seconds 60
    $remaining = $failed
}

if ($failed) {
    throw "$($failed.Count) of $($lines.Count) checks failed on $BaseUrl."
}
Write-Host -ForegroundColor Green "$($lines.Count) checks passed on $BaseUrl."
