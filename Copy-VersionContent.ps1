<#
.SYNOPSIS
    Replaces the pages of this checkout of master with those of an older documentation version, so that BuildDocs.ps1 builds that
    version with master's template, scripts and docfx.
.DESCRIPTION
    From the checkout of the version's branch (i.e. master-4.2), it copies:
    - en/: the version's pages, except the files of the site, kept from master (template, docfx.json, toc.yml...), and the unversioned
      sections of versions.json, which are built from master into /en/ and redirected there from every version. en/media keeps
      master's files and gets those of the version that master doesn't have.
    - jp/: the whole folder.
    The top bar (en/toc.yml) stays master's, without the versioned items whose section the version doesn't have.

    It writes _content.json with the path of the version's checkout: BuildDocs.ps1 records its commit as the docs commit of
    build.json, and the commit of this checkout as the template commit.

    It deletes the pages of this checkout, so it refuses to run when en/ or jp/ have changes that aren't committed.
.PARAMETER ContentPath
    The checkout of the version's branch, i.e. ..\stride-docs-4.2.
.PARAMETER DocsPath
    The checkout of master whose pages are replaced, the default is the folder of this script.
.PARAMETER ListSiteFiles
    Only writes the names of the files of the site in en/, one per line, without copying anything. Every version is built with
    them: the deploy workflow tells their changes from those of the pages of master's version with this list.
.EXAMPLE
    .\Copy-VersionContent.ps1 -ContentPath ..\stride-docs-4.2
    .\BuildDocs.ps1 -BuildAll -Sections Versioned -Version 4.2 -ArchivedApi
#>

[CmdletBinding(DefaultParameterSetName = 'Copy')]
param (
    [Parameter(Mandatory, ParameterSetName = 'Copy')]
    [string]$ContentPath,
    [Parameter(ParameterSetName = 'Copy')]
    [string]$DocsPath,
    [Parameter(Mandatory, ParameterSetName = 'List')]
    [switch]$ListSiteFiles
)

$ErrorActionPreference = 'Stop'

# Files of the site rather than of a version
$siteFiles = @('template', 'docfx.json', 'filterConfig.yml', 'languages.json', 'toc.yml', '404.md', 'favicon.ico', 'favicon.png', '.gitignore', '.nojekyll', 'media')
if ($ListSiteFiles) {
    $siteFiles
    return
}

# Not a default value of the parameter: Windows PowerShell leaves $PSScriptRoot empty there
if (-not $DocsPath) { $DocsPath = $PSScriptRoot }

function Write-Utf8File {
    param ([string]$Path, [string]$Content)
    # Without BOM, PowerShell 5.1 would add one with -Encoding UTF8
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.UTF8Encoding]::new($false))
}

$ContentPath = (Resolve-Path $ContentPath).Path
$DocsPath = (Resolve-Path $DocsPath).Path

if (git -C $DocsPath status --porcelain -- en jp) {
    throw "$DocsPath has changes in en/ or jp/ that aren't committed: this script would replace them."
}

$versions = Get-Content (Join-Path $DocsPath "versions.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$unversioned = @($versions.unversioned)
$kept = $siteFiles + $unversioned

$en = Join-Path $DocsPath "en"
$versionEn = Join-Path $ContentPath "en"

Write-Host -ForegroundColor Yellow "Copying the pages of $ContentPath into $DocsPath"
Get-ChildItem -Force $en | Where-Object { $_.Name -notin $kept } | Remove-Item -Recurse -Force
Get-ChildItem -Force $versionEn | Where-Object { $_.Name -notin $kept } | Copy-Item -Destination $en -Recurse

$versionMedia = Join-Path $versionEn "media"
if (Test-Path $versionMedia) {
    foreach ($file in Get-ChildItem -Recurse -File $versionMedia) {
        $target = Join-Path $en ("media" + $file.FullName.Substring($versionMedia.Length))
        if (-not (Test-Path $target)) {
            New-Item -ItemType Directory -Force -Path (Split-Path $target) | Out-Null
            Copy-Item $file.FullName $target
        }
    }
}

$jp = Join-Path $DocsPath "jp"
if (Test-Path $jp) { Remove-Item $jp -Recurse -Force }
if (Test-Path (Join-Path $ContentPath "jp")) { Copy-Item (Join-Path $ContentPath "jp") $jp -Recurse }

# The section of an item of a toc.yml (the first folder of its href), or $null for a page at the root, i.e. index.md
function Get-TocSection {
    param ([string[]]$ItemLines)
    foreach ($line in $ItemLines) {
        if ($line -match '^\s*-?\s*href:\s*(\S+)' -and $Matches[1].Contains('/')) { return ($Matches[1] -split '/')[0] }
    }
    return $null
}

# Items of a toc.yml: each starts at a "- name:" line and goes on with its indented lines. Top-level comments are items alone
function Get-TocItems {
    param ([string]$Path)
    $items = [System.Collections.Generic.List[object]]::new()
    foreach ($line in Get-Content $Path -Encoding UTF8) {
        if ($items.Count -gt 0 -and $line -match '^\s+\S' -and $items[$items.Count - 1][0] -match '^- ') {
            $items[$items.Count - 1] += $line
        } else {
            $items.Add(@($line))
        }
    }
    return ,$items
}

$toc = Join-Path $en "toc.yml"
$masterItems = Get-TocItems $toc
$masterSections = @($masterItems | ForEach-Object { Get-TocSection $_ } | Where-Object { $_ })
$lines = foreach ($item in $masterItems) {
    $section = Get-TocSection $item
    if ($item[0] -match '^- ' -and $section -and $section -notin $unversioned -and -not (Test-Path (Join-Path $en $section))) {
        Write-Host "Top bar: removing $($item[0].Substring(2).Trim()), the version has no $section/"
        continue
    }
    $item
}
Write-Utf8File $toc (($lines -join "`n") + "`n")

foreach ($item in Get-TocItems (Join-Path $versionEn "toc.yml")) {
    $section = Get-TocSection $item
    if ($item[0] -match '^- ' -and $section -and $section -notin $unversioned -and $section -notin $masterSections) {
        Write-Warning "Top bar: the version has a section that master's top bar doesn't list, $section/ ($($item[0].Substring(2).Trim()))."
    }
}

Write-Utf8File (Join-Path $DocsPath "_content.json") (([ordered]@{ path = $ContentPath } | ConvertTo-Json) + "`n")
Write-Host -ForegroundColor Yellow "Pages of $ContentPath copied, see _content.json"
