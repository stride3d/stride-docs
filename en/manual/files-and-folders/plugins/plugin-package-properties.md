# Plugin package properties

<span class="badge text-bg-primary">Advanced</span>
<span class="badge text-bg-success">Programmer</span>

There are many properties that can be adjusted in a `.csproj` file of a plugin package. This page is meant to document some of those.

## Properties

| Property | Description |
| :-- | :-- |
| `<StridePackageKind>` | Determines the type of the package (runtime, asset or editor). Possible values include: `Editor`, `Assets` and `Runtime`. |
| `<StrideEditorToolkit>` | Packages with this property will be ignored by versions of Game Studio using a different UI toolkit. Possible values include: `Wpf` (for the old editor) and `Avalonia` (for the new cross-platform editor). |
| `<UseWpf>` | Whenever the package contains WPF code. Set this to `true` for Wpf editor packages. |

## Companion projects

Packages present in your game **can't reference asset or editor packages.** Doing this would result in their contents ending up in the built game.

The only way of letting Stride know what it should load for its tools is to add references with `<StrideCompanionProject>` in the `.csproj` file of your plugin's runtime package.

```xml
<!-- Contents of CustomPlugin.csproj -->
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    
    ...
    
  </PropertyGroup>
  <ItemGroup>
    <!-- Link all other packages that are part of the plugin -->
    <StrideCompanionProject Include="..\CustomPlugin.Assets\CustomPlugin.Assets.csproj" />
    <StrideCompanionProject Include="..\CustomPlugin.Editor\CustomPlugin.Editor.csproj" />
  </ItemGroup>
  
  ...
  
</Project>
```

## See also

* [Package properties](../project-packages/package-properties.md)
