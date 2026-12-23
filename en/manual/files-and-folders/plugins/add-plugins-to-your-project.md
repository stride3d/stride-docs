# Add plugins to your project

<span class="badge text-bg-primary">Intermediate</span>

Plugins are added **just like any other [project](../project-packages/index.md) or [external package](../external-packages/index.md).**

The only thing to note is that **you only add the runtime package to your project.** Stride determines and fetches the asset and editor packages automatically, making it so that you don't bundle design-only code in builds of your game.

## How to add a plugin

* **External plugins** from [NuGet](../external-packages/what-is-nuget.md) can be added by following the [Using NuGet packages](../external-packages/using-nuget-packages.md) guide.
* **Project plugins** (present on your disk) can be added by following the [Dependencies](../project-packages/dependencies.md) guide.
