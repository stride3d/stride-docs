# Generation Pipeline

## Introduction

As of now, **Docfx** does not natively support the generation of multi-language and multi-version documentation. To address this limitation, the Stride team has developed a PowerShell script. Initially, separate scripts were created for each language; however, these have since been consolidated into a single script named [`BuildDocs.ps1`](https://github.com/stride3d/stride-docs/blob/staging/BuildDocs.ps1). This unified script is capable of generating documentation in all supported languages.

The script serves two main purposes:

- It features a non-interactive mode, utilized by the Continuous Integration/Continuous Deployment (CI/CD) pipeline to automatically generate documentation for all languages and the most recent version, eliminating the need for user intervention.
- It also offers an interactive command-line UI, allowing users to select which languages they wish to generate documentation for.

## A Simplified Overview

Here's a straightforward explanation of how the documentation generation process works.

The `/en` folder serves as the repository for the primary documentation files. When documentation for another language (e.g., Japanese) is built, the files from `/en` are copied over to a temporary folder, for example, `/jp-tmp`. This ensures that the non-English versions will contain all the files present in the `/en` folder. Files that have been translated (found in folders like `/jp`) will overwrite their English counterparts in the temp folder `/jp-tmp`.

Docfx is invoked multiple times, once for each language, to create the documentation. The generated documents are stored in the `_site` folder, organized according to the latest version information obtained from `version.json`. For example:

```
/_site/4.1/en
/_site/4.1/jp
```

### Docfx Files Processed

This section outlines the file processing carried out by Docfx during the documentation generation:

- **Table of Contents (TOC) Files:** 7 files processed
- **Assets:** 1620 items (images, videos, etc.) included
- **Conceptual Files:** 358 files processed, resulting in 304 HTML files
- **Warnings (No API Metadata):** 44 instances encountered
- **Warnings (API Metadata):** 200 instances of missing or incorrect references
- **API Files:** 2825 files processed, resulting in 2133 HTML files

## Docs Build Workflow

In this part, we elaborate on the individual steps involved in the documentation build workflow for the Stride Docs project.

- **Start**
  - Initiates the workflow by reading the `$BuildAll` parameter.
    - If set to 'Yes', it proceeds to generate all languages and the Stride API automatically, which is particularly useful for CI/CD.
    - If set to 'No', it will prompt the user to select languages through an interactive command-line UI.
  - Sets the `$Version` parameter based on the `-Version` command-line argument or fetches it from `version.json` if the argument is not provided.
  - `-Sections` chooses the builds: `All` (default), `Versioned` (the version folder and the other languages) or `Unversioned` (`_site/en`, without API). The post-processing of each build doesn't read the output of the other one, so that each can be deployed alone.
- **Read-LanguageConfigurations**
  - Reads `languages.json` to identify which languages should be generated. A language whose `LastVersion` is older than the version built is left out: its translation stopped following the English pages.
- **BuildAll**
  - Pre-configures some variables for non-interactive mode, effectively skipping the `Get-UserInput` step.
- **Get-UserInput**
  - In interactive mode, this step prompts the user to choose the languages to generate, as well as whether to launch a local web server.
- **Ask-IncludeAPI**
  - Further queries if the user wants the Stride API included in the documentation build.
- **Ask-UseExistingAPI**
  - Queries if the user wants to re-use already generated Stride API yml files.
- **Start-LocalWebsite**
  - If selected, launches a local web server to host the generated website.
- **Copy-EngineDocs**
  - Copies `en/upgrade` and `en/diagnostics` from the `docs` folder of the [stride](https://github.com/stride3d/stride) checkout next to `stride-docs`, where they're written with the engine code. The paths are the same, so their links are copied as they are. Files in an `includes` folder (such as `en/upgrade/includes`) are excluded from the pages by `en/docfx.json`: they're only included in pages. A folder that the checkout doesn't have stays as it is: the older versions have their diagnostics in `en/`, copied from their branch by `Copy-VersionContent.ps1` (see [Older versions](github-actions.md#older-versions)).
- **Generate-APIDoc**
  - Executes `docfx.exe` to generate the metadata needed for the Stride API documentation.
- **Remove-APIDoc**
  - Removes the generated API metadata.
- **Restore-ApiMetadata**
  - With `-ApiMetadata <path or URL>` or `-ArchivedApi`, takes the place of Generate-APIDoc: unzips an archive written by `Save-ApiMetadata.ps1` into `en/api`, with `-ArchivedApi` the archive of the version on the `api-metadata` release. The builds of GitHub Actions pass the archive that `setup-stride` found or generated (see [API metadata archive](github-actions.md#api-metadata-archive)).
- **Build-EnglishDoc**
  - Uses `docfx.exe` to build the versioned English documentation (all sections of `en\docfx.json` but the unversioned ones), incorporating the Stride API documentation if metadata is available.
- **Build-UnversionedDoc**
  - Uses `docfx.exe` to build the sections that aren't versioned (`unversioned` in `versions.json`: contributing, community resources and release notes) into `_site/en`, with a navbar generated from `en\toc.yml` (its versioned sections link to `/latest/`, `main.js` adjusts them to the version the reader comes from).
- **PostProcessing Steps**
  - PostProcessing-FixingSitemap
    - Adjusts the `sitemap.xml` to use '/latest/en' paths, allowing the most current version to maintain a consistent URL.
  - PostProcessing-PageDates
    - Writes "Last updated on" and the date of the last commit of the page's Markdown file before its "Edit this page" link, and that date as `<lastmod>` in `sitemap.xml` (for every build, and every language). The date comes from the history of the pages' checkout (`Get-PageDates`, the version's branch for an older version), so a page only changes when its Markdown does. Pages without Markdown (the API) get no date.
    - "Edit this page" of an older version opens the page on its branch (i.e. `master-4.4`): `Write-DocfxConfig` sets the branch of `_gitContribute`.
  - PostProcessing-Languages
    - Writes the `languages.json` of the version folder, which the language menu reads (`main.js`), with only the languages built for the version.
  - PostProcessing-Fixing404AbsolutePath
    - Modifies asset (CSS, JS, ) paths in `404.html` to be absolute, as the site serves the 404 page for any path (for both builds).
  - PostProcessing-LinksToUnversionedSections, PostProcessing-LinksToVersionedDocs
    - Fix the links between both builds, which docfx keeps as they're written: links to unversioned sections stay relative to the version (the Front Door rules redirect them to `en/`), links of the release notes and of the upgrade guide to the versioned documentation go to the documentation of their version (the Front Door rules redirect a version that isn't deployed to latest).
  - Merge-SearchIndex.ps1
    - Merges the search indexes of both builds, so that searching from any page finds all sections: the index of the version folder has that version, the one of `_site/en` the latest version. The deploy runs it again on what it deploys, with `-SiteUrl`: the half that isn't built comes from the deployed site, and the index of a folder that isn't built is written alone (i.e. `en/index.json`), see [Search index](github-actions.md#search-index).
  - Copy-ExtraItems
    - Copies the markdown of the release notes (`<version>.md`) into `_site/en/release-notes`, loaded by the Stride Launcher.
    - Writes `build.json` into the version folder and `_site/en`, when they're built: the stride-docs and stride commits, linked from the footer. When `_content.json` exists (written by `Copy-VersionContent.ps1`, to build an older version with the template of `master`, see [Older versions](github-actions.md#older-versions)), `docs` is the commit of the pages of the version and `template` the commit of `master`.
    - Runs `BuildSiteRoot.ps1`, which generates the files shared by all versions at the root of the site: `versions.json`, `web.config` (with `%latest_version%` replaced by the latest version of `versions.json`) and `robots.txt` (with a `Disallow` for each version of `versions.json`, so that search engines only index `/latest/`). The deploy runs it again with `-UnversionedDirectory`, which also writes the Front Door rules, `frontdoor-rules.json` (see [Front Door rules](deployment-azure.md#front-door-rules)).
- **Build-AllLanguagesDocs**
  - Iterates over all selected languages and triggers the `Build-NonEnglishDoc` function for each.
- **Build-NonEnglishDoc**
  - Executes `docfx.exe` to compile non-English documentation, incorporating Stride API documentation if metadata is present.
- **PostProcessing-DocFxDocUrl**
  - Adjusts HTML tags and GitHub links, removing any `_tmp` suffixes. Also updates GitHub links to English if the translation is unavailable.

## Workflow Diagram


``` mermaid
%% Define styles

%% Main Graph
graph TB

%% Nodes
    Start[Start]
    A[Read-LanguageConfigurations]
    B{BuildAll}
    C[Get-UserInput]
    D[Generate-APIDoc]
    E{Ask-IncludeAPI}
    E1{Ask-UseExistingAPI}
    End[End]
    F[Start-LocalWebsite]
    G[Cancel]
    H[Remove-APIDoc]
    M{isEnLanguage or isAllLanguages}
    N[Build-EnglishDoc]
    N1[Build-UnversionedDoc]
    O2[PostProcessing links + Merge-SearchIndex]
    O[PostProcessing-FixingSitemap]
    O1[PostProcessing-Fixing404AbsolutePath]
    P[Copy-ExtraItems]
    R{isAllLanguages}
    S[Build-AllLanguagesDocs]
    T[Build-NonEnglishDoc]
    Y[PostProcessing-DocFxDocUrl]
    Z[End]

%% Edges
    Start --> A --> B
    B -->|Yes| D
    B -->|No| C
    subgraph User Interaction
    C --> E
    E -->|Yes| E1
    E -->|No| H
    C --> F --> F1{{docfx serve}}
    C --> G
    end
    F1 --> End
    G --> End
    E1 -->|No| D
    E1 -->|Yes| M
    subgraph Documentation Generation
    H --> M
    D --> D1{{docfx metadata}} --> M
    M -->|Yes| N
    M -->|No| R
    N --> DocFX{{docfx build}} --> N1 --> DocFX2{{docfx build}} --> O --> O1 --> O2 --> P
    P --> R
    R -->|Yes| S
    R -->|No| T
    S --> T
    T --> X{{docfx build}}
    X --> X1{{docfx pdf}}
    X1 --> Y
    Y --> Z
    end
```