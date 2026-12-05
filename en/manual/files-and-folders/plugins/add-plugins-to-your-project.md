# Add plugins to your project

Plugins are just a collection of related [project packages](../project-packages/index.md). The only thing that's different about them is that **asset and editor packages are automatically loaded by Stride without a direct reference.**

Your project **only references the runtime package.** Asset and editor packages are then determined based on the runtime package's metadata.

* If you want to add a plugin which is hosted externally on [NuGet](../external-packages/what-is-nuget.md), see [Using NuGet packages](../external-packages/using-nuget-packages.md).
* If you want to add a plugin which is on your disk (separate folder with scripts and `.csproj` file), see [Dependencies](../project-packages/dependencies.md).
