<#
.SYNOPSIS
    Archives the API metadata of a documentation version, so that the version can be built again later without compiling Stride.
.DESCRIPTION
    The API metadata is what docfx metadata generates from the Stride sources into en/api (the *.yml files and .manifest). It's the only
    input of a versioned build that isn't in git, and generating it again needs the Stride sources and the .NET of that version, which get
    harder to restore as the version gets older. Everything else (pages, media, template) comes back with a checkout of the stride-docs
    commit recorded in the archive, so a version can be built again with a newer template from its archive (BuildDocs.ps1 -ArchivedApi).

    The archive, api-metadata-<version>.zip, holds api/ (the content of en/api) and api-metadata.json: the version, the date, the
    stride-docs and Stride commits, the target framework of en/docfx.json, the docfx version and the hash of the metadata configuration.
    With -Upload, it replaces the asset of the version on the api-metadata release of stride-docs, created when missing.

    The builds of GitHub Actions (.github/actions/setup-stride) use the archive of the release, else one of the Actions cache, when it has
    the Stride commit, the docfx version and the configuration hash they would generate the metadata with; otherwise they generate it,
    archive it and cache it, and a production deploy (.github/workflows/stride-docs-deploy-azure.yml) uploads it to the release.
.PARAMETER Version
    The documentation version the metadata is of, i.e. 4.4.
.PARAMETER DocsPath
    The stride-docs checkout whose en/api holds the metadata, the default is the folder of this script.
.PARAMETER StridePath
    The Stride checkout the metadata was generated from, the default is the stride folder next to DocsPath.
.PARAMETER Config
    The hash of the metadata configuration (the metadata section of en/docfx.json and filterConfig.yml), as setup-stride computes it.
.PARAMETER OutputPath
    The archive to write, the default is api-metadata-<version>.zip in the current folder.
.PARAMETER Upload
    Uploads the archive to the api-metadata release of stride-docs with the GitHub CLI, replacing the asset of the version.
.PARAMETER UploadOnly
    Uploads the archive of OutputPath written earlier (i.e. by the build job of a deploy, which the deploy job uploads), without
    writing it.
.EXAMPLE
    .\Save-ApiMetadata.ps1 -Version 4.4 -Upload
#>

param (
    [Parameter(Mandatory)]
    [string]$Version,
    [string]$DocsPath = $PSScriptRoot,
    [string]$StridePath,
    [string]$Config,
    [string]$OutputPath,
    [switch]$Upload,
    [switch]$UploadOnly
)

$ErrorActionPreference = 'Stop'

if (-not $StridePath) { $StridePath = Join-Path $DocsPath '..\stride' }
if (-not $OutputPath) { $OutputPath = Join-Path (Get-Location) "api-metadata-$Version.zip" }
$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)

function Publish-Archive {
    $repository = if ($env:GITHUB_REPOSITORY) { $env:GITHUB_REPOSITORY } else { 'stride3d/stride-docs' }
    gh release view api-metadata --repo $repository *> $null
    if ($LASTEXITCODE -ne 0) {
        gh release create api-metadata --repo $repository --target master --prerelease --latest=false --title 'API metadata' `
            --notes 'The API metadata of each documentation version, which docfx metadata generates from the Stride sources: BuildDocs.ps1 -ArchivedApi builds a version again from it, without compiling Stride. See Save-ApiMetadata.ps1.'
        if ($LASTEXITCODE -ne 0) { throw "Couldn't create the api-metadata release of $repository." }
    }
    gh release upload api-metadata $OutputPath --repo $repository --clobber
    if ($LASTEXITCODE -ne 0) { throw "Couldn't upload $OutputPath to the api-metadata release of $repository." }
    Write-Host "Uploaded to https://github.com/$repository/releases/tag/api-metadata"
}

if ($UploadOnly) {
    Publish-Archive
    return
}

$api = Join-Path $DocsPath 'en/api'
if (-not (Test-Path (Join-Path $api '.manifest'))) {
    throw "$api has no .manifest: generate the API metadata first (docfx metadata en/docfx.json)."
}

function Get-Commit {
    param ([string]$Path)

    # .git is a file in a worktree
    if (-not (Test-Path (Join-Path $Path '.git'))) { return $null }
    $info = [ordered]@{ commit = "$(git -C $Path rev-parse HEAD)" }
    $branch = git -C $Path rev-parse --abbrev-ref HEAD
    if ($branch -and $branch -ne 'HEAD') { $info.branch = "$branch" }
    else {
        $tag = git -C $Path describe --tags --exact-match HEAD 2>$null
        if ($tag) { $info.tag = "$tag" }
    }
    return $info
}

$metadata = [ordered]@{
    version = $Version
    date = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
}
if ($env:GITHUB_ACTIONS -eq 'true') {
    $metadata.run = "$env:GITHUB_SERVER_URL/$env:GITHUB_REPOSITORY/actions/runs/$env:GITHUB_RUN_ID"
}
$metadata.docs = Get-Commit $DocsPath
$stride = Get-Commit $StridePath
if ($stride) { $metadata.stride = $stride }
$docfxJson = Get-Content (Join-Path $DocsPath 'en/docfx.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$targetFramework = @($docfxJson.metadata | ForEach-Object { $_.src } | ForEach-Object { $_.properties.TargetFramework } | Where-Object { $_ }) | Select-Object -First 1
if ($targetFramework) { $metadata.targetFramework = $targetFramework }
# A later docfx has to read the metadata of an earlier one
if (Get-Command docfx -ErrorAction SilentlyContinue) {
    $metadata.docfx = "$(docfx --version | Select-Object -First 1)".Trim()
}
if ($Config) { $metadata.config = $Config }

$stage = Join-Path ([System.IO.Path]::GetTempPath()) "api-metadata-$Version-$([guid]::NewGuid().ToString('N'))"
try {
    # Only what docfx metadata writes: en/api also has the tracked index.md and .gitignore
    $files = @(Get-ChildItem $api -Recurse -File -Filter *.yml) + @(Get-Item (Join-Path $api '.manifest') -Force)
    $root = (Resolve-Path $api).Path
    foreach ($file in $files) {
        $destination = Join-Path "$stage/api" $file.FullName.Substring($root.Length).TrimStart('\', '/')
        New-Item -ItemType Directory -Force (Split-Path $destination) | Out-Null
        Copy-Item $file.FullName $destination
    }
    [System.IO.File]::WriteAllText("$stage/api-metadata.json", ($metadata | ConvertTo-Json), [System.Text.UTF8Encoding]::new($false))

    Add-Type -AssemblyName System.IO.Compression.FileSystem
    if (Test-Path $OutputPath) { Remove-Item $OutputPath }
    New-Item -ItemType Directory -Force (Split-Path $OutputPath) | Out-Null
    [System.IO.Compression.ZipFile]::CreateFromDirectory($stage, $OutputPath, [System.IO.Compression.CompressionLevel]::Optimal, $false)
} finally {
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "$OutputPath`: $($files.Count) files, $([math]::Round((Get-Item $OutputPath).Length / 1MB, 1)) MB"

if ($Upload) { Publish-Archive }
