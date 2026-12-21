# Deployment

Our team has explored various deployment options, ultimately selecting the method detailed in this guide for its efficacy. Additionally, for demonstration purposes, you can refer to the [Deployment to GitHub Pages](deployment-azure.md#deployment-to-github-pages) section for alternative deployment strategies you can use to showcase your updates.

## Azure Storage behind Azure Front Door

`doc.stride3d.net` is a static website of Azure Storage, served by Azure Front Door. The files are uploaded as they are built: the site runs no code. Front Door adds what a static website can't do itself: the redirects, `/latest/`, and the response headers.

Deployments are done through GitHub Actions. Every deployment runs from `master`: the documentation of each version goes into its own folder of the site (i.e. `4.5/`), the older versions built from the pages of their branch (`master-4.4`, ...), and the files shared by all versions at the root of the site (`versions.json`, `robots.txt`, `404.html`) with the unversioned sections and the rules. See [GitHub Actions](github-actions.md) for details.

> [!NOTE]
> The deployment process outlined here is already established and running, hosted on Azure and sponsored by the .NET Foundation. This section serves primarily as a reference for maintainers who have access to the Azure subscription.

Everything is in the resource group `Stride3d`:

| | Production | Staging |
| --- | --- | --- |
| Storage account (StorageV2, Standard LRS, Hot, West US 2) | `stridedocs` | `stridedocsstaging` |
| Front Door endpoint (profile `stride-frontdoor`) | `stride-doc`, custom domain `doc.stride3d.net` | `stride-doc-staging`, [stride-doc-staging-fgg4e0a6h7c6hvcb.z01.azurefd.net](https://stride-doc-staging-fgg4e0a6h7c6hvcb.z01.azurefd.net/latest/en/index.html) |
| Origin group | `stride-doc-storage` | `stride-doc-staging-storage` |
| Rule set | `StrideDocRules` | `StrideDocStagingRules` |
| Caching of the route | On, purged by each deploy | Off: a deploy shows at once |
| Managed identity of the deploys | `stride-frontdoor-purge` | `stride-docs-staging-deploy` |

### Setting up a slot

With the Azure CLI, signed in with access to the subscription (here for staging; production is the same with its own names). In Git Bash, set `MSYS_NO_PATHCONV=1` first: it would turn the paths that start with `/` into Windows paths.

1. Create the storage account, without shared keys or public blobs (the static website is public anyway), and turn on the static website:

   ```bash
   az storage account create -g Stride3d -n stridedocsstaging -l westus2 --sku Standard_LRS --kind StorageV2 --access-tier Hot \
     --allow-shared-key-access false --allow-blob-public-access false --min-tls-version TLS1_2
   az storage blob service-properties update --account-name stridedocsstaging --auth-mode login \
     --static-website --index-document index.html --404-document 404.html
   az storage account show -g Stride3d -n stridedocsstaging --query primaryEndpoints.web -o tsv
   ```

   The last command gives the address of the static website, i.e. `https://stridedocsstaging.z5.web.core.windows.net/`: it's the origin of Front Door, and `ORIGIN_URL` in the workflow.
1. In Front Door, create an origin group with one origin, the host of that address (HTTPS only, no health probe, since there's one origin), an empty rule set, and a route `/*` of the endpoint to the origin group with the rule set. For production, the route is `stride-doc` of `doc.stride3d.net`, which only changes its origin group.
1. Create the managed identity, with a federated credential for each GitHub environment that deploys to the slot (`repo:stride3d/stride-docs:environment:Staging` and `...:Staging-branch`), and give it two roles:
   - **Storage Blob Data Contributor** on the `$web` container of the storage account
   - **CDN Profile Contributor** on the rule set (and, for production, on the endpoint, for the purges)
1. In the GitHub environments, set the variable `AZURE_CLIENT_ID` to the client ID of the identity. `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID` are repository variables, the same for every slot.
1. In the GitHub environments, set the secret `STRIDE_DOCS_DEPLOY_PRIVATE_KEY` to the private key of the [`stride-docs-deploy` app](#deploy-app).
1. Run **Deploy Stride Docs** from `master` with the slot, **Versions** `all` and **Unversioned**: it uploads every version, the unversioned sections, the root files, and fills the rule set.

### Deploy app

After a deploy, the workflow moves the tag of each folder, i.e. `deployed/production/4.4`, to the commit it was built from (see [What a run does](github-actions.md#what-a-run-does)). The token of the workflow, `GITHUB_TOKEN`, can't move a tag onto a commit that changes workflow files, which a commit of `master` or of a branch often does, so the workflow moves them with a token of a GitHub App of the organization, which has the **Workflows** permission:

1. In the settings of the `stride3d` organization, **Developer settings** > **GitHub Apps** > **New GitHub App**, named `stride-docs-deploy` like the other apps of the organization (`stride-bot2`, `stride-release`), with the repository as homepage, its webhook turned off, and these repository permissions: **Contents** and **Workflows**, **Read and write**. It can be installed only on this account.
1. On the page of the app, note its **Client ID**, and **Generate a private key**, which downloads a `.pem` file
1. **Install App** on `stride3d`, for the `stride-docs` repository only
1. Set the repository variable `STRIDE_DOCS_DEPLOY_CLIENT_ID` to the client ID, and the secret `STRIDE_DOCS_DEPLOY_PRIVATE_KEY` of each environment that deploys (Production, Staging and Staging-branch) to the content of the `.pem` file, then delete the file:

   ```powershell
   gh variable set STRIDE_DOCS_DEPLOY_CLIENT_ID -R stride3d/stride-docs --body <client ID>
   foreach ($environment in 'Production', 'Staging', 'Staging-branch') {
       Get-Content <file>.pem -Raw | gh secret set STRIDE_DOCS_DEPLOY_PRIVATE_KEY -R stride3d/stride-docs --env $environment
   }
   ```

The key is a secret of the environments rather than of the repository, so that only the deploy job can read it, after the approval of Production or Staging-branch. Each run turns it into a token limited to `stride-docs` that expires within an hour. Without `STRIDE_DOCS_DEPLOY_CLIENT_ID`, the workflow moves the tags with `GITHUB_TOKEN`, which fails on such a commit.

### Front Door rules

The rules are generated by `BuildSiteRoot.ps1` into `frontdoor-rules.json`, from `versions.json` and the top-level names of the built `en/`, and applied by `Update-FrontDoorRules.ps1`, which only writes the rules that changed. To change a rule, change `BuildSiteRoot.ps1`, and add the requests it changes to `site-tests.tsv`, which `Test-Site.ps1` checks after each deploy. To try the rules from your machine on staging:

```powershell
.\BuildSiteRoot.ps1 -OutputDirectory rules -Slot staging -UnversionedDirectory _site/en
.\Update-FrontDoorRules.ps1 -Path rules/frontdoor-rules.json -RuleSet StrideDocStagingRules
.\Test-Site.ps1 -BaseUrl https://stride-doc-staging-fgg4e0a6h7c6hvcb.z01.azurefd.net -Slot staging -RetryMinutes 45
```

Front Door only matches regular expressions: an action can't use what they capture, only the segments of the path (`{url_path:seg1:99}` is the path from its second segment). It joins them without the trailing slash of a folder, which the `FolderSlash` rule adds back. Matches ignore case, like IIS did, but file names on the storage account don't: the `ApiCase`, `ManualCase` and `TutorialsCase` rules send old links in the wrong case (`/4.0/en/API/`) to the lowercase folder. A change of the rules takes up to 45 minutes to reach every edge of Front Door.

### Azure Front Door Cache

Front Door caches the files of production. The rules send them with `Cache-Control: max-age=3600`, so browsers keep them an hour (staging sends `no-cache`).

The production deploys purge what they replaced (see [GitHub Actions](github-actions.md#azure-workflow)). To purge by hand, with the Azure CLI and access to the subscription (it takes a few minutes):

```bash
az afd endpoint purge -g Stride3d --profile-name stride-frontdoor --endpoint-name stride-doc --content-paths "/en/*" "/latest/*"
```

A purge doesn't reach the browsers, which keep their copy until it expires (or until a hard refresh, Ctrl+F5).

### Browsing the files

In the Azure Portal, the storage account has a **Storage browser**: the site is the `$web` container, with a folder per version and the files shared by all versions at its root. From the command line, `azcopy` and the Azure CLI work with your Azure sign-in (the accounts have no shared key, so add `--auth-mode login` to `az storage` commands):

```bash
az storage blob list --account-name stridedocsstaging --auth-mode login -c '$web' --prefix 4.5/en/manual/ -o table
```

Your account needs **Storage Blob Data Contributor** (or Reader) on the account for that.

### Old Versions

The versions below the one of `master` keep their pages on their branch (`master-4.0` ... `master-4.4`), and are built from `master`, with its template and scripts (see [GitHub Actions](github-actions.md#older-versions)). A fix of their pages is committed on their branch, then deployed from `master`.

The version selector of every version reads `versions.json` from the root of the site, including documentation deployed before these rebuilds, so its format can only gain fields (see the comment in the file).

### Request Logs

Some rules are only needed by old clients (e.g. the Stride Launcher 5.x and older), and say when they become obsolete. Front Door logs every request to the Log Analytics workspace `stride-logs`, table `AzureDiagnostics`, category `FrontDoorAccessLog`. For instance, to count the requests of launchers 5.x and older for release notes in the last 30 days, in **Logs** of the workspace:

```kusto
AzureDiagnostics
| where Category == "FrontDoorAccessLog" and TimeGenerated > ago(30d)
| where requestUri_s matches regex @"^https://doc\.stride3d\.net(:443)?/\d+\.\d+/(en/)?ReleaseNotes/ReleaseNotes\.md$"
| summarize count()
```

`referer_s`, `userAgent_s`, `clientIp_s` and `httpStatusCode_s` tell who asks.

### Going back

A version, the unversioned sections or the rules go back by deploying an earlier commit: revert the change on its branch and deploy again, or re-run the run of the workflow that deployed it. The tags `deployed/<slot>/<folder>` give the commit each folder was deployed from.

## Deployment to GitHub Pages

To showcase your updates, especially helpful for design changes pending review, you can deploy the docs website either to your infrastructure or to GitHub Pages, a free hosting service. Once deployed, share the link with us for review.

### Prerequisites

In your forked `stride-docs` repository:

1. Navigate to **Settings** → **Pages** → **Build and deployment**
   - Under **Source**, choose **GitHub Actions**

> [!NOTE]
> This workflow uses GitHub's native Pages deployment, which publishes the built site directly from the workflow run. It does **not** create a `gh-pages` branch, so do not select *Deploy from a branch*.

### Run GitHub Action

1. Go to **Actions**, select **Build Stride Docs for GitHub Staging**
   - Click **Run workflow**; you may optionally select a branch and adjust the build inputs
2. Monitor the build logs while the action is in progress
3. Upon a successful build, the `deploy` job publishes the site and the resulting URL is shown on the run page, next to the **github-pages** environment
4. The website will be accessible at `https://[your-username].github.io/stride-docs/4.4/en`
   - Change the version in the URL accordingly. You might see some JS errors, related to file expected in the root level.

### Add Custom Domain

Optionally, you can add also a custom domain. This should resolve JS url related errors.

1. Go to **Settings** → **Pages** → **Custom domain**
   - Enter your custom domain and follow the instructions for verification
1. Re-run the workflow so the site is republished under the new domain
1. Your website should now be fully operational on your custom domain, for example, `https://stride-docs.vaclavelias.com/4.4/en/` is hosted on GitHub Pages