# GitHub Actions

The Stride website is built and published by [GitHub Actions](https://github.com/stride3d/stride-website/tree/master/.github/workflows). Every workflow does the same fundamental thing, build the [Eleventy](https://www.11ty.dev/) site into the `_site` folder, and they differ only in **what triggers them** and **where the output goes**.

You don't need to touch these workflows to contribute content. This page is here so that, when you open the **Actions** tab and see a run, you understand what it is doing and why.

| Workflow file | Name in the Actions tab | Trigger | Target |
| --- | --- | --- | --- |
| [stride-website-release-azure.yml](https://github.com/stride3d/stride-website/blob/master/.github/workflows/stride-website-release-azure.yml) | Deploy Stride Website 🚀 | Push to `master`, or manual | The **production** site, [www.stride3d.net](https://www.stride3d.net/), or the **staging** site, [staging.stride3d.net](https://staging.stride3d.net/) (Azure Storage behind Azure Front Door) |
| [stride-website-github.yml](https://github.com/stride3d/stride-website/blob/master/.github/workflows/stride-website-github.yml) | Build Stride Web for GitHub Staging | Manual only | The `gh-pages` branch of your fork (GitHub Pages) |

## The big picture

``` mermaid
flowchart LR
    PR[Pull request] --> master[master branch]
    master -->|push| WD[stride-website-release-azure.yml]
    any[Any branch] -.->|manual, after an approval| WD
    fork[Your fork] -.->|manual| WG[stride-website-github.yml]

    WD -->|from master| URLP[www.stride3d.net]
    WD -->|manual run| URLS[staging.stride3d.net]
    WG --> URLG[GitHub Pages site]
```

`master` is the default branch and the target for pull requests. **A push to `master`, such as a merged pull request, goes live on [www.stride3d.net](https://www.stride3d.net/).** Nothing deploys to staging by itself: a maintainer runs the workflow from the **Actions** tab to try a branch there.

## Who can run these workflows

On the [stride3d/stride-website](https://github.com/stride3d/stride-website) repository, running a workflow requires write access, which only the members of the teams `stride-contributors`, `stride-maintainers` and `stride-website-maintainers` have, so in practice **only maintainers can trigger a deployment**. If you don't have write access you can watch the runs, read the logs and download the build artifacts, but the **Run workflow** button won't be available to you.

Opening a pull request doesn't deploy anything either. None of the workflows declare a `pull_request` trigger, so your PR is reviewed from the diff and from whatever preview you provide yourself. Once it's merged into `master`, it's deployed to production.

Because merging publishes, the `master` ruleset requires a pull request with an approval, given after its last push. The members of `stride-maintainers` and `stride-website-maintainers` can merge without one, by ticking the bypass box under the merge button, and GitHub lists each such merge in **Settings** → **Rules** → **Insights**. Any other pull request, from a fork or from another member of `stride-contributors`, waits for an approval from someone with write access.

That is where your own fork comes in. Both workflow files are copied along with the fork, but only one is meant for it:

| Workflow | In your fork | What it needs |
| --- | --- | --- |
| `stride-website-github.yml` | ✅ Works | One repository setting, then **Run workflow** |
| `stride-website-release-azure.yml` | ⏭️ Its jobs are skipped | Your own Azure infrastructure |

The Azure workflow only runs in `stride3d/stride-website`: in a fork, its jobs are skipped. Deploying to Azure from a fork would require your own storage account, Front Door and Azure identity, and changing the workflow, see [Setting up a slot](deployment-azure.md#setting-up-a-slot).

> [!TIP]
> **Deploying to GitHub Pages is by far the easier route** and is what we recommend for showing off a change. It is free and needs no Azure account. Follow [Deployment to GitHub Pages](deployment-azure.md#deployment-to-github-pages) and share the resulting link in your pull request. Optionally, run it locally, using [Installation](installation.md) and share screenshots of the local preview.

Note that GitHub disables Actions on newly forked repositories by default. The first time you open the **Actions** tab in your fork you'll need to confirm that you want to enable them before any **Run workflow** button appears.

## Azure workflow

The Azure workflow, `stride-website-release-azure.yml` (**Deploy Stride Website**), uploads the site to the static website of an Azure Storage account, which Azure Front Door serves. A push always deploys to production. For a manual run, the **slot** input chooses where:

| | Production | Staging |
| --- | --- | --- |
| Branch | `master` only | Any |
| Approval | None | A member of `stride-website-maintainers` |
| GitHub environment | `Production` | `Staging` |
| Storage account | `stridewebsiteprod` | `stridewebsitestaging` |
| Front Door endpoint and rule set | `stride-website`, `StrideWebsiteRules` | `stride-website-staging`, `StrideWebsiteStagingRules` |
| Azure identity | `stride-website-deploy` | `stride-website-staging-deploy` |
| URL | [www.stride3d.net](https://www.stride3d.net/) | [staging.stride3d.net](https://staging.stride3d.net/) |

The two environments decide what can deploy:

- `Production` only accepts `master`, without approval, since what reached it went through a pull request or a maintainer
- `Staging` accepts any branch. A branch can change the workflow it runs, so a deployment waits until a member of `stride-website-maintainers` approves it (**Review deployments** on the run page), even when they started it themselves

The deploy job signs in to Azure as the identity of its environment, with the variable `AZURE_CLIENT_ID` of that environment. The identity trusts the jobs of that environment only (a federated credential), so the deploy needs no secret in GitHub.

For how the storage accounts, Front Door and the identities are set up, see [Deployment](deployment-azure.md).

### What a run does

``` mermaid
flowchart TD
    subgraph "job: build (ubuntu-latest)"
      J1[checkout] --> J2[setup-node 24.x]
      J2 --> J3["npm ci<br/>npm run build"]
      J3 --> J4["upload-artifact 'site' from ./_site"]
    end

    J4 -->|needs: build| J5

    subgraph "job: deploy (ubuntu-latest)"
      J5["download-artifact 'site'"] --> J6["Upload with azcopy sync"]
      J6 --> J7[Apply the Front Door rules]
      J7 -->|production| J8[Purge the Front Door cache]
      J7 -->|staging| J9[Check the site]
      J8 --> J9
    end
```

1. The `build` job renders the site into `_site` with `npm run build`, the same command you run locally (see [Local installation](installation.md)). It keeps the result as the artifact `site` on the run page, so you can inspect exactly what is published
1. The `deploy` job, in the environment of the slot:
   1. Uploads the site with `azcopy sync`: only the files whose content changed are uploaded, and the files that the site no longer has are deleted
   1. Applies the [Front Door rules](deployment-azure.md#front-door-rules) that changed
   1. For production, purges the Front Door cache
   1. Checks the site with the requests of `site-tests.tsv`. Front Door takes a few minutes to apply a purge, and up to 45 minutes to apply new rules, so the failed checks are made again every minute until then

> [!NOTE]
> When the checks fail, the site is already deployed: the run goes red to say that something needs a look, and nothing is rolled back. See [Going back](deployment-azure.md#going-back).

The workflow deploys to a slot one run at a time. To production, a run that started goes on, and of the runs that wait, only the newest is kept. To staging, a newer run cancels the one in progress, including one that waits for its approval.

### Which pushes are ignored

A push to `master` doesn't deploy when it only touches these files:

```yaml
paths-ignore:
  - 'README.md'
  - 'LICENSE.md'
  - 'Stride.Web.slnx'
  - '_drafts/**'
  - '.gitignore'
  - '.github/**'
```

So editing a draft post or a workflow file will **not** redeploy the site. If you need a run anyway, start one manually.

## GitHub Pages workflow

``` mermaid
flowchart TD
    D[workflow_dispatch only] --> A[checkout]
    A --> B["setup-node<br/>matrix: 24.x"]
    B --> C["npm install<br/>npm run build"]
    C --> E["peaceiris/actions-gh-pages<br/>publish_dir: ./_site"]
    E --> F[gh-pages branch]
```

This workflow is a single job with no artifact hand-off, it builds and publishes in place using [peaceiris/actions-gh-pages](https://github.com/peaceiris/actions-gh-pages), pushing `_site` to the `gh-pages` branch with the automatic `GITHUB_TOKEN`, which the workflow gives the `contents: write` permission it needs. It never runs on push; someone has to start it from the Actions tab.

It exists as a free preview target that is independent of Azure, which makes it the recommended way to show maintainers a design change before it is merged. See [Deployment to GitHub Pages](deployment-azure.md#deployment-to-github-pages) for the full walkthrough.

> [!TIP]
> The `strategy.matrix.node-version: [24.x]` in this workflow is a single-entry matrix, so it produces exactly one job. It gives no parallelism, it only names a variable.

## Running a workflow manually

1. Go to the repository **Actions** tab
1. Pick the workflow in the left sidebar
1. Click **Run workflow** and choose the branch
1. For **Deploy Stride Website**, choose the slot. `staging` is the default, and `production` only works from `master`
1. Confirm. A run to staging then waits for its approval, on the run page

## Related pages

- [Deployment](deployment-azure.md), the Azure setup, the Front Door rules and deploying to GitHub Pages
- [Local installation](installation.md), running the same build on your machine
- [Major Release Workflow](major-release-workflow.md), how website releases are coordinated
