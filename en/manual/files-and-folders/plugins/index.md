# Plugins

<span class="badge text-bg-primary">Intermediate</span>

Plugins in Stride are a way to extend the engine's functionality through external packages that integrate themselves with the **runtime**, the **asset compiler** and **Game Studio**.

Plugins can be created and shared by anyone.

## Official plugins

Stride comes bundled with a few plugins out of the box, such as `Stride.UI` or `Stride.Physics`. These can be added or removed on a per-project basis, letting you save space for features you don't use.

## How it works

A plugin is a collection of 3 types of packages:

* **Runtime package** - used by your game, the asset compiler and Game Studio
* **Asset package** - used by the asset compiler and Game Studio
* **Editor package** - only used by Game Studio

Plugins can choose to not use some of these types depending on what they provide (e.g. a runtime-only package won't include editor code).

### Example of a plugin

Let's use `Stride.UI` as an example:

* `Stride.UI` is the runtime package, providing code used by the game (`UIComponent`, `UILibrary`, rendering code, etc.)
* `Stride.UI.Assets` is the asset package containing definitions for design-time assets (e.g. `UILibraryAsset`), template files, asset compilers and asset files (e.g. the default `.sduilib` UI library).
* `Stride.UI.Editor` is the editor package containing custom editors, view models and other editor-only code.

Feel free to check out the [source code of official plugins](https://github.com/stride3d/stride/tree/master/sources/plugins) for more information.

### WPF and Avalonia plugins

Stride is currently in a transitional phaze, migrating from WPF to Avalonia for its UI framework used in Game Studio.

Editor packages of those plugins can support both by creating separate packages (e.g. `MyPlugin.Editor.Wpf` and `MyPlugin.Editor.Avalonia`) with the following `.csproj` properties:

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

## In this section

* [Add plugins to your project](add-plugins-to-your-project.md)
* [Create a plugin](create-a-plugin.md)
* [Plugin package properties](plugin-package-properties.md)
