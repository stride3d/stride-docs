# GitHub Actions

Stride Docs is built and published by [GitHub Actions](https://github.com/stride3d/stride-docs/tree/master/.github/workflows). Every workflow does the same fundamental thing, run [`BuildDocs.ps1`](documentation-generation-pipeline.md) to render the documentation into the `_site` folder, and they differ only in **what triggers them** and **where the output goes**.

You don't need to touch these workflows to contribute content. This page is here so that, when you open the **Actions** tab and see a run, you understand what it is doing and why.

| Workflow file | Name in the Actions tab | Trigger | Target |
| --- | --- | --- | --- |
| [stride-docs-deploy-azure.yml](https://github.com/stride3d/stride-docs/blob/master/.github/workflows/stride-docs-deploy-azure.yml) | Deploy Stride Docs 🚀 | A push to `master` or to the branch of an older version, or manual from `master` | Any of the version folders (`4.5/`, `4.4/`, ...), the unversioned sections (`en/`), the root files and the Front Door rules, on the **staging** or **production** site (Azure Storage behind Azure Front Door) |
| [stride-docs-github.yml](https://github.com/stride3d/stride-docs/blob/master/.github/workflows/stride-docs-github.yml) | Build Stride Docs for GitHub Staging | Manual only | GitHub Pages in your own fork |
| [stride-docs-test-build.yml](https://github.com/stride3d/stride-docs/blob/master/.github/workflows/stride-docs-test-build.yml) | Build Stride Docs - Test Build | Manual only | Nothing, build artifact only |

## The big picture

``` mermaid
flowchart LR
    PR[Pull request] --> master[master branch]
    master -->|push, or manual| WD[stride-docs-deploy-azure.yml]
    old[master-4.4, ... branches] -->|their pages, and a push starts a run| WD
    master -.->|manual dispatch only| WG[stride-docs-github.yml]
    master -.->|manual dispatch only| WT[stride-docs-test-build.yml]

    WD --> AV["Azure: the version folders (4.5/, 4.4/, ...),<br/>en/, versions.json, robots.txt, Front Door rules"]
    WG --> GH[GitHub Pages]
    WT --> AA[Artifact only, no deployment]
```

The site hosts the documentation of several versions, each in its own folder (`4.4/`, `4.3/`, ...), the sections that aren't versioned in `en/` (contributing, community resources and release notes, see `unversioned` in `versions.json`), and a few files at its root shared by all versions:

- `versions.json` lists the versions shown in the version selector and which one is the latest
- `robots.txt` keeps search engines on `/latest/`
- `404.html` is the page of every path that doesn't exist
- `favicon.ico` is the icon that browsers and crawlers ask at the root of the site

With them come the rules of Azure Front Door, which serves the site: they serve `/latest/` from the latest version folder, and hold the redirects, i.e. from the unversioned sections of every version to `en/`, and from a version that has no folder on the site (i.e. the version in development) to `/latest/`.

Every deploy runs from `master` and only replaces the folders it built. The version that `master` documents (the highest of `versions.json`) is built from `master`. The older versions keep their pages on their own branch (`master-4.4` for 4.4, ...), and are built with the template and scripts of `master` (see [Older versions](#older-versions)), so that every version looks the same. The root files and the rules are always deployed from `master`, with the unversioned sections, so deploying an older version never changes which version is the latest. Making a version the latest one is a change to `versions.json` followed by a deploy of that version and the unversioned sections.

`master` is the default branch and the target for pull requests. A push to `master`, such as a merged pull request, deploys to production what it changes, and a push to the branch of an older version deploys that version (see [Automatic deploys](#automatic-deploys)). A maintainer can also run the deployment from the **Actions** tab, choosing the slot (staging or production), the versions, and whether to deploy the unversioned sections.

## Who can run these workflows

On the [stride3d/stride-docs](https://github.com/stride3d/stride-docs) repository, running a workflow requires write access, which only the members of the teams `stride-contributors`, `stride-maintainers` and `stride-docs-maintainers` have, so in practice **only maintainers can trigger a deployment**. If you don't have write access you can watch the runs, read the logs and download the build artifacts, but the **Run workflow** button won't be available to you.

Opening a pull request doesn't deploy anything either. None of the workflows declare a `pull_request` trigger, so your PR is reviewed from the diff and from whatever preview you provide yourself. Once it's merged into `master`, it's deployed to production.

Because merging publishes, the `master` ruleset (which also covers the `master-*` branches) requires a pull request with an approval, given after its last push. The members of `stride-maintainers` and `stride-docs-maintainers` can merge without one, by ticking the bypass box under the merge button, and GitHub lists each such merge in **Settings** → **Rules** → **Insights**. Any other pull request, from a fork or from another member of `stride-contributors`, waits for an approval from someone with write access.

The Azure workflow guards its job with a repository check:

```yaml
if: github.repository == 'stride3d/stride-docs'
```

This means that in a fork it doesn't merely fail, its job is **skipped entirely** and the run finishes grey rather than red. Deploying to Azure from a fork would require your own storage account, Front Door and Azure identity, and removing that guard, see [Setting up a slot](deployment-azure.md#setting-up-a-slot).

The two workflows without that guard, `stride-docs-github.yml` and `stride-docs-test-build.yml`, are the ones intended for contributors:

| Workflow | In your fork | What it needs |
| --- | --- | --- |
| `stride-docs-github.yml` | ✅ Publishes to your GitHub Pages | Pages enabled with the **GitHub Actions** source |
| `stride-docs-test-build.yml` | ✅ Builds and gives you an artifact | Nothing |
| The Azure workflow | ⏭️ Its job is skipped | Your own Azure infrastructure |

> [!TIP]
> **Deploying to GitHub Pages is by far the easier route** and is what we recommend for showing off a change. It is free, needs no Azure account, and the setup is a one-time repository setting. Follow [Deployment to GitHub Pages](deployment-azure.md#deployment-to-github-pages) and share the resulting link in your pull request. Optionally, run it locally, using [Installation](installation.md) and share screenshots of the local preview.

Note that GitHub disables Actions on newly forked repositories by default. The first time you open the **Actions** tab in your fork you'll need to confirm that you want to enable them before any **Run workflow** button appears.

## The shared build

Every workflow builds the documentation through the same two composite actions, [`.github/actions/setup-stride`](https://github.com/stride3d/stride-docs/blob/master/.github/actions/setup-stride/action.yml) then [`.github/actions/build-docs`](https://github.com/stride3d/stride-docs/blob/master/.github/actions/build-docs/action.yml). Keeping the build in one place means these workflows stay in sync automatically; if you need to change how the documentation is built, these files are almost always the ones to edit. They're two steps so that the log of each is easy to read: GitHub shows a composite action as one step, and `BuildDocs.ps1` folds each of its phases (sources, English build, post-processing, each language) into a group of that log.

All builds run on a **Windows** runner (`windows-2025-vs2026`). Windows is required because the build compiles the Stride solution to extract the API documentation.

``` mermaid
flowchart TD
    A[Checkout stride-docs<br/>with Git LFS] --> B[setup-stride composite action]

    subgraph B[setup-stride]
      direction TB
      B1[Install .NET 10 SDK] --> B6[Install DocFX]
      B6 --> B2[Find the API metadata:<br/>release, cache, or none]
      B2 --> B3[Checkout stride3d/stride]
      B3 --> B4[Without an archive:<br/>docfx metadata, then cache it]
    end

    B --> D["build-docs: build-all.bat<br/>(runs BuildDocs.ps1)"]
    D --> C[_site folder]
```

Step by step:

1. **Checkout Stride Docs** into a `stride-docs` folder, with `lfs: true` so that images and other large assets are fetched rather than left as pointer files
1. **Set up Stride and its API metadata** (`setup-stride`):
   1. **Install the .NET 10 SDK**, and **DocFX** as a global tool, at a specific version (see [Upgrading Docfx](docfx.md#upgrading-docfx))
   1. **Find the API metadata** of the version, on the `api-metadata` release or in the cache (see [API metadata archive](#api-metadata-archive))
   1. **Checkout [stride3d/stride](https://github.com/stride3d/stride)** into a sibling folder: only its `docs` folder (the upgrade guide, the diagnostics and the engine architecture pages of the contributors section) and its tutorial samples when the API metadata was found, all of it with Git LFS otherwise
   1. Without an archive, **generate the API metadata** with `docfx metadata`, which compiles the Stride sources, and cache it
1. **Build the documentation** (`build-docs`) by running `build-all.bat`, which drives `BuildDocs.ps1` in non-interactive mode, with the API metadata of the previous step, and writes the result into `_site`

Every build is traceable back to its sources: `build.json` in the version folder (i.e. [/4.4/build.json](https://doc.stride3d.net/4.4/build.json)) and in `/en/` lists the stride-docs and stride commits it was built from, with their branches, the build date and the GitHub Actions run. The footer of each page links to it. The commits stay out of the pages, so that a page doesn't change while its sources don't, and the deploy only uploads the pages that changed. The deploy also writes one for the root files, `/build.json`, with the stride-docs commit only.

For what happens inside that last step, languages, versions, API metadata and the post-processing passes, see [Generation Pipeline](documentation-generation-pipeline.md).

> [!NOTE]
> Because the build compiles Stride and generates the full API reference, it is considerably heavier than a typical static-site build. This is why the PDF and API steps can be skipped, as described below.

### Manual run inputs

Every workflow that can be dispatched manually offers the same three inputs:

| Input | Default | Effect |
| --- | --- | --- |
| **Skip PDF building** | `true` | Passes `-SkipPdfBuilding`, omitting the PDF generation pass |
| **Skip API building** | `true` | Passes `-SkipApiBuilding`, omitting the Stride API reference |
| **Stride branch to checkout** | empty | Which branch or tag of `stride3d/stride` the API reference and the `docs/` pages (upgrade guide, diagnostics, architecture) come from. When empty, the branch matching the one the workflow runs from: `master-4.3` for `master-4.3` (or e.g. `master-4.3-fix`), `master` otherwise |

Both skip options default to `true` because they are the slowest parts of the build. Leave them on for a quick content preview; turn them off when you specifically need to check the API reference or the PDF output.

The deploy workflow is the exception: both options only apply to staging, a production deploy always builds the API reference and the PDF. A deploy replaces the whole version folder, so a version deployed without them would lose them. **Skip API building** also defaults to `false`, and only applies to the version of the branch: the older versions always have their API, usually from its [archive](#api-metadata-archive).

## Azure workflow

The Azure workflow, `stride-docs-deploy-azure.yml` (**Deploy Stride Docs**), uploads the documentation to the static website of an Azure Storage account, which Azure Front Door serves. The **slot** input chooses where:

| | Production | Staging |
| --- | --- | --- |
| Storage account | `stridedocs` | `stridedocsstaging` |
| Front Door endpoint and rule set | `stride-doc`, `StrideDocRules` | `stride-doc-staging`, `StrideDocStagingRules` |
| GitHub environment | `Production` | `Staging` from `master`, `Staging-branch` from other branches |
| Azure identity | `stride-docs-deploy` | `stride-docs-staging-deploy` |
| URL | [doc.stride3d.net](https://doc.stride3d.net/) | [staging.doc.stride3d.net](https://staging.doc.stride3d.net/latest/en/index.html) |

The deploy job signs in to Azure as the identity of its environment, with the variable `AZURE_CLIENT_ID` of that environment and the repository variables `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID`. The identity trusts the jobs of that environment only (a federated credential), so GitHub stores no secret. Only jobs running in the environment can deploy:

- `Production` and `Staging` only accept `master`, without approval, since what reached it went through a pull request or an admin. The branches of the older versions don't need them: their `stride-docs-deploy-version.yml` starts the run on `master`
- `Staging-branch` accepts any branch, to test a branch on staging, and has the teams `stride-docs-maintainers` and `stride-maintainers` as required reviewers: a branch can change the workflow it runs, so only an approval lets it reach the staging site. A deployment waits until a member of either team approves it (**Review deployments** on the run page), even when they started it themselves

For how the storage accounts, Front Door and the identities are set up, see [Deployment](deployment-azure.md).

### Inputs

| Input | Default | Effect |
| --- | --- | --- |
| **Versions** | empty | The versions to deploy, separated by spaces (i.e. `4.5 4.4`), or `all`. Empty: the highest of `versions.json`, which the branch documents |
| **Unversioned** | `true` | Also deploys the unversioned sections (release notes, contributing, community resources, upgrade guide), the root files and the Front Door rules. To production, only from `master` |
| **Skip PDF building**, **Skip API building** | | See [Manual run inputs](#manual-run-inputs) |
| **Stride branch** | empty | The Stride branch or tag of the version of the branch and of the unversioned sections. Empty: the Stride branch of the version for the version, Stride's `master` for the unversioned sections, see [API metadata archive](#api-metadata-archive) |

The root files deploy with the unversioned sections because they depend on each other: the rules redirect the unversioned sections of `versions.json`, and the search of `en/` holds the pages of the latest version of `versions.json`.

The links between the two builds don't depend on the other build (see [Generation Pipeline](documentation-generation-pipeline.md)), so a deploy of one of them links to the other like a full deploy does. A change that spans a version and the unversioned sections needs both, for example a manual page that links to a new release notes or upgrade guide page, or a page moved between them.

### Automatic deploys

A push to `master` deploys to production the folders whose files it changes. For each folder, the first job reads the `build.json` that production serves, and compares the commit it was built from with the pushed one. Comparing with what's deployed rather than with the previous push means that the changes of a run that failed, or that a newer push replaced, go with the next one. A folder deployed from a later commit stays as it is.

| Files changed | Deploys |
| --- | --- |
| The pages of `en/` (outside the unversioned sections and the files of the site) and `jp/` | The version of `master` |
| The unversioned sections, `robots.txt`, `BuildSiteRoot.ps1`, `Update-FrontDoorRules.ps1` | `en/`, the root files and the rules |
| `versions.json`: its versions or its unversioned sections, which every build reads | Everything |
| `versions.json`: `latest` | `en/`, the root files and the rules, and the new latest version |
| `versions.json`: the other fields | `en/`, the root files and the rules |
| The files of the site in `en/` (`template`, `docfx.json`, `toc.yml`, `media`..., see `Copy-VersionContent.ps1 -ListSiteFiles`), the build scripts, `.github/actions`, and any file not listed here | Everything: an older version compares them with the commit of `master` it was built with (`template` in its `build.json`) |
| The workflows, `README.md`, `LICENSE.md`, `Test-Site.ps1`, `site-tests.tsv`, and the local tools (`*.bat`, `OldDocsFix.ps1`, the `Stride.Docs` project) | Nothing |

A folder that production doesn't have, such as a version just added to `versions.json`, is deployed by the next push. A push that changes nothing deployed skips the build and deploy jobs.

The branch of an older version has a small workflow of its own, `stride-docs-deploy-version.yml`: a push that changes its `en/` or `jp/` starts the deploy workflow on `master`, with that version and without the unversioned sections, like a manual run. The version is therefore built with the template and scripts of `master`.

The API reference and the diagnostics of a version also change with its Stride branch, and the upgrade guide and the architecture pages with Stride's `master`. Stride doesn't push to this repository: a manual run brings them up to date.

### What a run does

1. A short first job lists the builds (for a push, the folders it changes), and writes the run summary (see [Changes of a run](#changes-of-a-run) below)
1. One build job per folder, in parallel on Windows runners: each version (`-Sections Versioned`), and `en/` (`-Sections Unversioned`). The version of the branch is built from the branch, the older versions from the pages of their branch (see [Older versions](#older-versions)). Each job writes the number of HTML files and the docfx warnings by kind in the summary, and uploads its folder as an artifact
1. One deploy job, on Linux, in the environment of the slot:
   1. With the unversioned sections, generates the root files and the rules with [`BuildSiteRoot.ps1`](documentation-generation-pipeline.md) (see [Root files](#root-files) below), and copies the 404 page of the latest version to `404.html`
   1. Merges the search indexes (see [Search index](#search-index) below)
   1. Uploads with `azcopy sync` each folder it built: only the files that changed are uploaded (it compares their MD5), and the files that the folder no longer has are deleted. The versions sync at once, then `en/`, whose search index has the pages of the latest version. Then it copies the other files alone: the search indexes of folders it didn't build, and the root files. The log has a group per folder and one for the other files, and the summary lists each folder with the time it took, usually seconds
   1. Checks that `build.json` of each folder on the storage account is the one just built
   1. With the unversioned sections, applies the rules to the rule set of the slot with `Update-FrontDoorRules.ps1`. It writes only the rules that changed, and waits until Front Door has them. They come last, so that their redirects only point to pages already deployed
   1. For production, purges the Front Door cache of what it deployed: the version folders (i.e. `/4.4/*`), or everything with the unversioned sections or the latest version, whose rules and 404 page reach every path
   1. Checks the site through Front Door with `Test-Site.ps1`, which makes the requests of `site-tests.tsv` (redirects, headers, pages). Front Door takes a few minutes to apply a purge, and up to 45 minutes to apply new rules, so the failed checks are made again every minute until then
   1. Moves the tag of each deployed folder to the commit of its pages: `deployed/production/4.4` (the head of `master-4.4` that it was built from), and `deployed/production/unversioned` for the unversioned sections and the root files, or `deployed/staging/...` for staging. `git log deployed/production/4.4..master-4.4` lists what the next deploy of 4.4 brings. A plain `git fetch` doesn't move a tag you already have: update them with `git fetch --tags --force`
   1. For production, uploads the API metadata that the release didn't have (see [API metadata archive](#api-metadata-archive) below). The tags and this upload are why this workflow requests `contents: write` permission

The whole deploy is one job, so no other run deploys to the slot between the documentation and the rules, and a run that needs an approval waits for one. If a build fails, nothing is deployed.

The workflow deploys to a slot one run at a time, and the others wait in line. Of the runs from the same branch with the same slot and inputs, which includes every push to `master`, only the newest waits: it replaces an older one that hasn't started. A run to production that started goes on, since cancelled during its deploy, it would leave the site half updated. To staging, a newer run also cancels the one in progress, so only the latest run can be approved. To go back to an earlier version, revert it on its branch and deploy again, or re-run the older run of the workflow.

#### Changes of a run

The summary of a run lists what it changes on the slot, on the run page, before the deploy job starts (and before **Review deployments**, for an approval). For each folder the run deploys, it reads the `build.json` that the storage account serves for it, and gives:

- The commit and run that deployed it, and the Stride commits since its Stride commit, which change the API and the diagnostics of a version, or the upgrade guide and the architecture pages of `en/`
- A link to the comparison of the two commits on GitHub
- The commits that change the folder's pages: `en/` without the unversioned sections for a version folder (on the branch of an older version), the unversioned sections for `en/`, and `versions.json`, `robots.txt` and `BuildSiteRoot.ps1` for the root files
- Their files, each linked to its diff in the comparison
- The other commits since, such as build scripts, workflows or other sections
- A warning when the deployed commit has commits that the run's commit doesn't, whose changes the run removes

The template of every folder is the one of the run's commit. The summary is informative only: when it fails, the deploy goes on.

#### Search index

The search index of a page has the pages of both builds: `<version>/en/index.json` has that version and the unversioned sections, `/en/index.json` has the latest version (`latest` of the `versions.json` deployed with it) and the unversioned sections, so that its results open in `/latest/`. Each build writes the index of its own pages, and the deploy job merges them with `Merge-SearchIndex.ps1`, taking the half it didn't build from the storage account of the slot:

- A version folder takes the unversioned pages from `/en/index.json`. When it's the latest version, `/en/index.json` is also deployed with its new versioned pages.
- The unversioned sections take the versioned pages from `/<latest>/en/index.json` (or from the latest version, when the run built it), and `/<latest>/en/index.json` is also deployed with the new unversioned pages.

The index of another version gets the current unversioned pages at its next deploy.

The documentation of a version not released yet (a beta) can be deployed to production as well: it's available in its own folder, without being the latest. Game Studio loads its getting started links from there, and the Stride Launcher its release notes from the unversioned sections, which have the release notes of every version.

#### Root files

With the unversioned sections, the deploy job runs [`BuildSiteRoot.ps1`](documentation-generation-pipeline.md) to generate from `master`, for the slot:

- `versions.json`, as is. The version selector of every version reads it, including old versions that can't be updated anymore, so its format can only gain fields
- `robots.txt`, with a `Disallow` for each version of `versions.json`
- `frontdoor-rules.json`, the rules of the Front Door rule set, from `versions.json` and the top-level names of the built `en/` (see [Front Door rules](deployment-azure.md#front-door-rules))

It uploads `versions.json`, `robots.txt`, `404.html`, `favicon.ico`, and `build.json` with the commit they come from, then applies the rules. Every check of `site-tests.tsv` then runs on the site.

#### API metadata archive

The API reference is the only part of a version that isn't in git: `docfx metadata` generates its metadata into `en/api` by compiling the Stride sources of the version, which takes minutes.

Each version documents one branch or tag of Stride, which also gives its diagnostics (in `docs/`) and the code samples of its tutorials:

- The version of the branch documents its Stride branch: `master-4.5` once Stride has it, `master` before. The documentation can therefore start its next version later than Stride: until then, its version follows the Stride branch of that version.
- An older version documents its latest stable release, the highest tag `releases/4.2.*` that isn't a prerelease (no `-`, as in `-beta`): what its users have. A fix on its Stride branch reaches the documentation with the next release. A version without a stable release documents its branch.

The unversioned sections have no API. Their upgrade guide and architecture pages come from the `docs/` folder of Stride's `master`, which has the upgrade guide of every version, including the one in development.

`setup-stride` first works out what the metadata would be generated from: the Stride commit, the docfx version, and a hash of the configuration (the `metadata` section of `en/docfx.json` and `filterConfig.yml` of the version's pages). The build then takes the first archive with the same three, and only checks out `docs/` and `samples/Tutorials` of Stride, which is much faster:

1. The archive of the version on the [`api-metadata`](https://github.com/stride3d/stride-docs/releases/tag/api-metadata) prerelease, i.e. `api-metadata-4.5.zip`, which only production deploys write
1. The one that an earlier build compiled, in the Actions cache. A cache belongs to the branch of its run, and a run also reads those of `master`: a production deploy from `master` uses what a staging deploy from `master` compiled, and a feature branch can't hand its archive to production. A cache that isn't used for 7 days is deleted

When there is none, the build compiles Stride, with the .NET SDK of Stride's `global.json` and the `en/docfx.json` of the version's pages (the projects of the API change from one version to the next). `Save-ApiMetadata.ps1` zips the metadata with `api-metadata.json` (the version, the stride-docs and Stride commits, the target framework, the docfx version and the configuration hash), and the build caches it. A production deploy then replaces the asset of the version on the release with any archive that the release didn't have.

A tag doesn't move, so an older version compiles Stride once per release; the version of the branch compiles it once each time its Stride branch moves. The GitHub Pages and test builds use the release and the cache the same way.

## Older versions

The versions below the one of `master` are built with the template, scripts and docfx of `master`, so that a change of the template reaches all of them. They're deployed from `master` (see [Automatic deploys](#automatic-deploys)):

- After a change of the template or of the build scripts, every version: by the push to `master`, or by a manual run with **Versions** `all`
- After a fix of the pages of an older version, committed on its branch (i.e. `master-4.4`), that version only: by the push to its branch, or by a manual run with **Versions** `4.4`

The build job of an older version:

1. Checks out `master`, and the branch of the version next to it
1. Runs `Copy-VersionContent.ps1`, which replaces the pages of `master` with those of the version: its `en/` except the files of the site (`template`, `docfx.json`, `languages.json`, `toc.yml`...) and the unversioned sections, the media it has that `master` doesn't, and its `jp/`. The top bar stays the one of `master`, without the items whose section the version doesn't have
1. Builds the version (`-Sections Versioned -Version 4.2`), with the API reference and the code samples of its tutorials from its latest Stride release (see [API metadata archive](#api-metadata-archive))

Its `build.json` has the commit of the pages as `docs`, the commit of `master` they were built with as `template`, and the Stride commit with its `tag`. The footer links it.

The Japanese translation follows the English pages of 4.0 and 4.1 only: the `LastVersion` of Japanese in `languages.json`, 4.1, stops its build after that version, and the Front Door rules redirect the `jp/` pages of the later versions to their English ones.

The branches of the older versions don't have the deploy workflow: a run started from a branch runs the workflow file of that branch, which would bring their old template and scripts back. The `stride-docs-deploy-version.yml` of a branch only starts the one of `master`.

## GitHub Pages workflow

``` mermaid
flowchart TD
    D[workflow_dispatch only] --> A[Checkout + setup-stride]
    A --> B["upload-pages-artifact<br/>path: stride-docs/_site"]
    B -->|needs: build| C[deploy job]
    C --> E[actions/deploy-pages]
    E --> F[GitHub Pages]
```

This workflow uses GitHub's **native Pages deployment**: `actions/upload-pages-artifact` packages `_site`, and `actions/deploy-pages` publishes it directly to the Pages service.

> [!IMPORTANT]
> There is **no `gh-pages` branch** involved. Nothing is committed to your repository, so don't go looking for a branch after the run, the site is served straight from the uploaded artifact. In your fork, set **Settings** → **Pages** → **Source** to **GitHub Actions** rather than *Deploy from a branch*.

Two details make this workflow distinctive:

- It declares `pages: write` and `id-token: write` permissions, which the Pages deployment requires in order to authenticate without any stored secret
- It sets `concurrency: group: pages` with `cancel-in-progress: true`, so starting a new run cancels any deployment still in flight and the last run always wins

Because documentation is published under a version and language folder, your site will be at `https://[your-username].github.io/stride-docs/4.4/en` rather than at the root. See [Deployment to GitHub Pages](deployment-azure.md#deployment-to-github-pages) for the full walkthrough.

## Test build workflow

`stride-docs-test-build.yml` is the simplest of the workflows building the documentation: a single `build` job that runs the shared setup and uploads the `DocFX-app` artifact. There is no deployment step at all.

Use it when you want to confirm that a change actually builds, particularly one touching `BuildDocs.ps1`, `docfx.json` or the table of contents, without publishing anything anywhere. Download the artifact from the run page to inspect the generated HTML.

## Running a workflow manually

1. Go to the repository **Actions** tab
1. Pick the workflow in the left sidebar
1. Click **Run workflow**, choose the branch, adjust the inputs if needed, and confirm

> [!CAUTION]
> Deploy from `master`: the `Production` environment only accepts `master`. To try another branch, deploy it to **staging**.

## Related pages

- [Deployment](deployment-azure.md) - the Azure setup, and deploying to GitHub Pages
- [Generation Pipeline](documentation-generation-pipeline.md) - what `BuildDocs.ps1` does during the build
- [Installation](installation.md) - running the same build on your machine
- [Major Release Workflow](major-release-workflow.md) - how documentation releases are coordinated
