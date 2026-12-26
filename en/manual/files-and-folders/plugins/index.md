# Plugins

<span class="badge text-bg-primary">Intermediate</span>

Plugins in Stride are a way of extending the engine's functionality through external packages that integrate themselves with the **runtime**, the **asset compiler** and **Game Studio**.

**For .NET developers:** a Stride project package is a standard C# project.

Plugins can be created and shared by anyone.

## Official plugins

Stride comes bundled with a few plugins out of the box:

[!INCLUDE [official-plugins-list](../../../includes/files-and-folders/official-plugins-list.md)]

These can be added or removed on a per-project basis, letting you save space on features you don't use.

## How it works

A plugin is a collection of 3 types of packages:

* **Runtime package** - used by your game, the asset compiler and Game Studio
* **Asset package** - used by the asset compiler and Game Studio
* **Editor package** - only used by Game Studio

![](media/how-plugins-work.webp)

Plugins can choose not to use some of these types depending on what they provide (e.g. a runtime-only package won't include editor code).

### Example of a plugin

Let's use `Stride.UI` as an example:

* **Stride.UI** is the runtime package, providing code used by the game (`UIComponent`, `UILibrary`, rendering code, etc.).
* **Stride.UI.Assets** is the asset package containing definitions for design-time assets (e.g. `UILibraryAsset`), template files, asset compilers and asset files (e.g. the default `.sduilib` UI library).
* **Stride.UI.Editor** is the editor package containing custom editors, view models and other editor-only code.

Feel free to check out the [source code of official plugins](https://github.com/stride3d/stride/tree/master/sources/plugins) for more information.

### WPF and Avalonia plugins

Game Studio is currently in a **transitional phaze**, migrating from **WPF** to **Avalonia** for its UI framework.

Editor packages **can support both frameworks** by creating separate packages (e.g. `MyPlugin.Editor.Wpf` and `MyPlugin.Editor.Avalonia`) with the following `.csproj` properties:

* **`StrideEditorToolkit`** set to either `Wpf` or `Avalonia`
* **`UseWpf`** set to either `true` (for WPF) or `false` / not set (for Avalonia)

```xml
<!-- Example.Editor.Wpf.csproj -->
<Project>
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <StridePackageKind>Editor</StridePackageKind>
    <StrideEditorToolkit>Wpf</StrideEditorToolkit>
    <!-- Set true for the WPF package, false for Avalonia -->
    <UseWPF>true</UseWPF>
  </PropertyGroup>
  <ItemGroup>
    <ProjectReference Include="..\Example.Editor\Example.Editor.csproj" />
  </ItemGroup>
</Project>
```

For more information, see [Plugin package properties](plugin-package-properties.md).

## In this section

* [Add plugins to your project](add-plugins-to-your-project.md)
* [Create a plugin](create-a-plugin.md)
* [Plugin package properties](plugin-package-properties.md)
