# Major Release Workflow

1. **Create a Release Blog Post**
   - Place the post inside the `_drafts` folder, which is not deployed, or in the `posts` folder of a branch, to test it on staging. Keep it out of the `posts` folder of `master` until the release: each push to `master` goes live.
1. **Update `_data\site.json` with the following settings**, which are used in multiple places on the website:
   - `version`: Increase the version number
     - Shown in the footer
   - `download-version`: Update the version number for downloads
     - Used on the home page
   - `csharp-version`: Update to the current C# version being used
     - Used on the home page and features page
   - `dotnet-version`: Update to the current .NET version being used
     - Used on the home page and features page
1. Run **Deploy Stride Website** on your branch with the `staging` slot, and check the result on [staging.stride3d.net](https://staging.stride3d.net/) (see [Running a workflow manually](github-actions.md#running-a-workflow-manually))
1. ⚠️ Merge your branch into `master`: this deploys it to [www.stride3d.net](https://www.stride3d.net/)