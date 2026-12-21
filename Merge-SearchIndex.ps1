<#
.SYNOPSIS
    Merges the search indexes of a site folder, so that searching from any page finds the pages of both builds.
.DESCRIPTION
    The versioned build (<version>/) and the unversioned one (en/) each write a search index of their own pages. Each index gets
    the pages of both: its keys are paths from the root of a build, so it works from both (links to the other build go through
    the redirects of the site). They're the same paths in every version, so an index has the versioned pages of a single version:
    - <version>/en/index.json: that version, and the unversioned pages
    - en/index.json, and <latest>/en/index.json: latest, where its results open without ?v= (keepReaderVersion in main.js), and
      the unversioned pages

    The half that isn't in the folder comes from the deployed site (-SiteUrl). The index of a folder that isn't in it is written
    alone (i.e. en/index.json when only the latest version is), for the deploy to update that file without the rest of its folder.
.PARAMETER Path
    A folder laid out like the site: <version>/en/index.json for each version built, en/index.json and versions.json when the
    unversioned sections are built.
.PARAMETER SiteUrl
    The site the folder is deployed to. Without it, the indexes only hold what the folder has.
.EXAMPLE
    .\Merge-SearchIndex.ps1 -Path site -SiteUrl https://doc.stride3d.net
#>

param (
    [Parameter(Mandatory)]
    [string]$Path,
    [string]$SiteUrl
)

$ErrorActionPreference = 'Stop'
# The progress bar of Windows PowerShell slows down downloads a lot
$ProgressPreference = 'SilentlyContinue'

function Read-SearchIndex {
    # The pages of a search index (a file of the folder, or a URL of the site) in one half of the documentation:
    # Versioned or Unversioned. $null when the site doesn't have it.
    param ([string]$Index, [ValidateSet('Versioned', 'Unversioned')][string]$Half)

    $file = $Index
    if ($Index -match '^https?://') {
        Write-Host "Reading the $($Half.ToLower()) pages of $Index"
        $file = [System.IO.Path]::GetTempFileName()
        try {
            # Into a file: Windows PowerShell decodes a response without charset as ISO-8859-1
            Invoke-WebRequest $Index -OutFile $file -UseBasicParsing
        } catch {
            Remove-Item $file
            if ($_.Exception.Response.StatusCode -ne [System.Net.HttpStatusCode]::NotFound) { throw }
            Write-Warning "$Index doesn't exist: the search indexes won't have its $($Half.ToLower()) pages."
            return $null
        }
    }

    $json = Get-Content $file -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($file -ne $Index) { Remove-Item $file }

    $pages = [ordered]@{}
    foreach ($property in $json.PSObject.Properties) {
        # The 404 and home pages are different in each build
        if (@('404.html', 'index.html') -contains $property.Name) { continue }
        # i.e. contributors, contributors/index.html, or contributors/**
        $unversioned = @($sections | Where-Object { $property.Name -eq $_ -or $property.Name -like "$_/*" }).Count -gt 0
        if ($unversioned -eq ($Half -eq 'Unversioned')) {
            $pages[$property.Name] = $property.Value
        }
    }
    return $pages
}

function Write-SearchIndex {
    param ([string]$Index, [object[]]$Halves)

    Write-Host "Writing $Index"
    $merged = [ordered]@{}
    foreach ($half in $Halves | Where-Object { $_ }) {
        foreach ($key in $half.Keys) { $merged[$key] = $half[$key] }
    }
    $directory = New-Item -ItemType Directory -Force -Path (Join-Path $Path (Split-Path $Index))
    [System.IO.File]::WriteAllText((Join-Path $directory.FullName (Split-Path $Index -Leaf)), ($merged | ConvertTo-Json -Depth 5 -Compress), [System.Text.UTF8Encoding]::new($false))
}

Write-Host -ForegroundColor Yellow "Merging the search indexes of $Path..."

$unversionedBuilt = Test-Path (Join-Path $Path 'en/index.json')
# The unversioned sections deploy with the root files: their build has the versions.json the site gets. Versions deployed alone
# take the deployed one, as a version's branch can have an older one
$versionsJson = if (($unversionedBuilt -or -not $SiteUrl) -and (Test-Path (Join-Path $Path 'versions.json'))) {
    Get-Content (Join-Path $Path 'versions.json') -Raw -Encoding UTF8 | ConvertFrom-Json
} elseif ($SiteUrl) {
    Invoke-RestMethod "$SiteUrl/versions.json" -UseBasicParsing
} else {
    Get-Content (Join-Path $PSScriptRoot 'versions.json') -Raw -Encoding UTF8 | ConvertFrom-Json
}
$latest = $versionsJson.latest
$sections = @($versionsJson.unversioned)
$versions = @(Get-ChildItem -Directory $Path | Where-Object { $_.Name -match '^\d+\.\d+$' -and (Test-Path "$($_.FullName)/en/index.json") } | ForEach-Object { $_.Name })

$unversionedPages = if ($unversionedBuilt) {
    Read-SearchIndex (Join-Path $Path 'en/index.json') Unversioned
} elseif ($SiteUrl) {
    Read-SearchIndex "$SiteUrl/en/index.json" Unversioned
}

$versionPages = @{}
foreach ($version in $versions) {
    $versionPages[$version] = Read-SearchIndex (Join-Path $Path "$version/en/index.json") Versioned
    Write-SearchIndex "$version/en/index.json" $versionPages[$version], $unversionedPages
}
# Without a site, the highest version of the folder stands for latest when the folder doesn't have it
$latestPages = if ($versionPages.Contains($latest)) {
    $versionPages[$latest]
} elseif (-not $SiteUrl -and $versions) {
    $versionPages[($versions | Sort-Object { [version]$_ } | Select-Object -Last 1)]
}

if (-not $unversionedBuilt) {
    # The deployed en/index.json gets the versioned pages of latest just built
    if ($latestPages -and $unversionedPages) { Write-SearchIndex 'en/index.json' $latestPages, $unversionedPages }
    return
}

if (-not $latestPages -and $SiteUrl) {
    $latestPages = Read-SearchIndex "$SiteUrl/$latest/en/index.json" Versioned
    # The deployed <latest>/en/index.json gets the unversioned pages just built
    if ($latestPages) { Write-SearchIndex "$latest/en/index.json" $latestPages, $unversionedPages }
}
Write-SearchIndex 'en/index.json' $latestPages, $unversionedPages
