# Deployment

Our team has explored various deployment options, ultimately selecting the method detailed in this guide for its efficacy. Additionally, for demonstration purposes, you can refer to the [Deployment to GitHub Pages](deployment-azure.md#deployment-to-github-pages) section for alternative deployment strategies you can use to showcase your updates.

## Azure Storage behind Azure Front Door

`www.stride3d.net` is a static website of Azure Storage, served by Azure Front Door, like [the documentation](../documentation/deployment-azure.md). The files are uploaded as Eleventy builds them: the site runs no code. Front Door adds what a static website can't do itself: the response headers and the redirects.

Deployments are done through GitHub Actions: a push to `master` deploys to production, and a manual run deploys any branch to staging. See [GitHub Actions](github-actions.md) for details.

> [!NOTE]
> The deployment process outlined here is already established and running, hosted on Azure and sponsored by the .NET Foundation. This section serves primarily as a reference for maintainers who have access to the Azure subscription.

Everything is in the resource group `Stride3d`:

| | Production | Staging |
| --- | --- | --- |
| Storage account (StorageV2, Standard LRS, Hot, West US 2) | `stridewebsiteprod` | `stridewebsitestaging` |
| Front Door endpoint (profile `stride-frontdoor`) | `stride-website`, custom domain [www.stride3d.net](https://www.stride3d.net/) | `stride-website-staging`, custom domain [staging.stride3d.net](https://staging.stride3d.net/) |
| Origin group | `stride-website-storage` | `stride-website-staging-storage` |
| Rule set | `StrideWebsiteRules` | `StrideWebsiteStagingRules` |
| Caching of the route | On, purged by each deploy | Off: a deploy shows at once |
| Managed identity of the deploys | `stride-website-deploy` | `stride-website-staging-deploy` |

### Setting up a slot

The storage account, the Front Door endpoint and the managed identity are created like those of the documentation, with the names above: follow [Setting up a slot](../documentation/deployment-azure.md#setting-up-a-slot) of the documentation, up to the roles of the identity. Then, for the website:

1. Give the identity a federated credential for the GitHub environment of the slot: `repo:stride3d/stride-website:environment:Production` or `repo:stride3d/stride-website:environment:Staging`
1. In that GitHub environment, set the variable `AZURE_CLIENT_ID` to the client ID of the identity. `AZURE_TENANT_ID` and `AZURE_SUBSCRIPTION_ID` are repository variables, the same for both slots
1. Run **Deploy Stride Website** with the slot: it uploads the site and fills the rule set

### Front Door rules

The rules are in [`frontdoor-rules.json`](https://github.com/stride3d/stride-website/blob/master/frontdoor-rules.json), the same for both slots:

- The security headers of every response
- `Cache-Control`: a week for `css/`, `images/`, `scripts/` and `webfonts/`, `no-cache` for everything else
- The redirects of the old domains, and of a page without its final slash (`/download` to `/download/`)
- `X-Robots-Tag: noindex` on any other domain than `www.stride3d.net`, which keeps staging out of search engines

Each deploy applies them with `Update-FrontDoorRules.ps1`, which only writes the rules that changed. A change takes up to 45 minutes to reach every edge of Front Door.

To change a rule, edit `frontdoor-rules.json`, add the requests it changes to [`site-tests.tsv`](https://github.com/stride3d/stride-website/blob/master/site-tests.tsv), and deploy your branch to staging first. `Test-Site.ps1` makes these requests after each deploy. To make them from your machine, with `stride-docs` cloned next to `stride-website`:

```powershell
..\stride-docs\Test-Site.ps1 -BaseUrl https://staging.stride3d.net -Slot staging -Tests site-tests.tsv
```

> [!IMPORTANT]
> `Update-FrontDoorRules.ps1`, `Test-Site.ps1` and the content types of the files (`azcopy-content-types.json`) are in the [stride-docs](https://github.com/stride3d/stride-docs) repository, and both sites use them from its `master` branch. A change to one of them also changes the deploys of the website.

### Redirecting a page that moved

Add its old and new paths to [`_data/redirects.json`](https://github.com/stride3d/stride-website/blob/master/_data/redirects.json). The build writes a small page at the old path, which sends the browser to the new one. It doesn't need a Front Door rule.

### Azure Front Door cache

Front Door caches the files of production, and each production deploy purges them all. To purge by hand, with the Azure CLI and access to the subscription (it takes a few minutes):

```bash
az afd endpoint purge -g Stride3d --profile-name stride-frontdoor --endpoint-name stride-website --content-paths "/*"
```

A purge doesn't reach the browsers, which keep CSS, scripts, images and fonts for up to a week. The URLs of the CSS and scripts have a hash of their content, so a change to them shows at once. To replace an image at once, give it a new name.

### Going back

Revert the change on `master`: the push deploys the site without it. To go back faster, re-run an earlier run of the workflow, which builds and deploys its own commit again.

## Deployment to GitHub Pages

To showcase your updates, especially helpful for design changes pending review, you can deploy the website either to your infrastructure or to GitHub Pages, a free hosting service. Once deployed, share the link with us for review.

### Run GitHub Action

1. Go to **Actions**, select **Build Stride Web for GitHub Staging**
   - Click **Run workflow**; you may optionally select a branch
2. Monitor the build logs while the action is in progress
3. Upon successful build, a `gh-pages` branch will be created
4. Navigate to **Settings** → **Pages**
   - Choose the `gh-pages` branch with the root option and click **Save**
5. After saving, an internal GitHub Action **pages build and deployment** is automatically created and triggered, deploying the content to the GitHub Pages website
6. Initially, the website will be accessible at `https://[your-username].github.io/stride-website` but with broken styling

### Add Custom Domain

1. To resolve styling issues, deploy the site to a custom domain. This is necessary because the site isn't deployed at the root directory on GitHub Pages
2. Go to **Settings** → **Pages** → **Custom domain**
   - Enter your custom domain and follow the instructions for verification
3. Upon saving, the **pages build and deployment** action is triggered again, adding a `CNAME` file containing your custom domain name to the `gh-pages` branch
4. Your website should now be fully operational on your custom domain, for example, `https://stride-website.vaclavelias.com/` is hosted on GitHub Pages