# Contributing to documentation

This documentation serves as a comprehensive guide to help you navigate and contribute to the **Stride Docs** website.

If you're looking to make minor changes, such as adding or updating a manual, tutorial or page, or fixing a typo, feel free to jump straight to the [Content Updates](content.md#content-updates) section.

For more extensive updates 🤯🤦‍♂️ or for a deeper understanding of the docs website project, we recommend exploring all the sections provided. Happy browsing and contributing!

Here are the technologies we use to build our website:

- [Docfx](https://dotnet.github.io/docfx/index.html) (static site generator)
  - A specific version of Docfx is utilized in GitHub Actions, one that has been thoroughly tested. Should you wish to upgrade this version, please ensure it is properly tested before implementation.
- Markdown
- [Mustache](https://mustache.github.io/) template engine (Docfx dropped Liquid template engine support)
- Bootstrap
- Emojis (because why not? 😎)
- HTML, JavaScript, CSS, JSON
- PowerShell scripts
- GitHub Actions (CI/CD)
  - Our [GitHub Actions](https://github.com/stride3d/stride-docs/tree/master/.github/workflows) are already configured for deploying to both staging and release environments. See [GitHub Actions](github-actions.md) for an explanation of what each workflow does and [who can run it](github-actions.md#who-can-run-these-workflows).
  - Only maintainers can trigger a deployment on the main repository. For personal testing or demonstration purposes, you can run the GitHub Pages workflow in your own fork instead, which is especially useful for showcasing proposed changes to maintainers for their approval. For guidance on this, refer to our [Deployment to GitHub Pages guide](deployment-azure.md#deployment-to-github-pages).

## Dependencies

Various Stride systems rely on content fetched and processed from either the Stride website or the Stride Docs website. It's crucial to ensure that the following links remain active and accessible. Please refrain from removing or altering these links unless the dependent systems have been updated accordingly to accommodate any changes.

1. https://doc.stride3d.net/latest/en/index.json
   - This JSON file is crucial for integrating the Stride Docs search functionality with the Stride Website. It ensures that search results are comprehensive, including relevant information from both the Stride website and Stride Docs.
   - It includes the unversioned sections (contributing, community resources, release notes): `BuildDocs.ps1` merges the search indexes of both builds.
1. https://doc.stride3d.net/en/release-notes/4.4.md (any version, betas included)
   - The **Stride Launcher** utilizes this file when you click a release notes button. The release notes of every version are built from `master`.
   - Launchers 5.x and older use https://doc.stride3d.net/4.4/ReleaseNotes/ReleaseNotes.md instead (and resolve its images from https://doc.stride3d.net/4.4/ReleaseNotes/), which the [Front Door rules](deployment-azure.md#front-door-rules) redirect there.
1. https://doc.stride3d.net/latest/en/diagnostics/index.html
   - Diagnostic warnings in the Stride IDE reference pages in the Stride Docs - Diagnostics section. This ensures that users can quickly find detailed explanations and potential solutions for any issues encountered.
1. https://doc.stride3d.net/latest/en/studio_getting_started_links.txt
   - The **Stride Launcher** is using this file in `Urls.Designer.cs`.