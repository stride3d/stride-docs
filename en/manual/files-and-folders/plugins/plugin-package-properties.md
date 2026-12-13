# Plugin package properties

There are many properties that can be adjusted in a `.csproj` file of a plugin package. This page is meant to document some of those.

## Companion projects

Plugins get added to projects by adding their runtime packages as dependencies to a project package. The way Stride can determine which other packages are associated with the plugin (assets and editor packages) is by looking at `<StrideCompanionProject>` in the `.csproj` file of the runtime package.

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    
    ...
    
  </PropertyGroup>
  <ItemGroup>
    <!-- Link all other packages associated with the plugin -->
    <StrideCompanionProject Include="..\CustomPlugin.Assets\CustomPlugin.Assets.csproj" />
    <StrideCompanionProject Include="..\CustomPlugin.Editor\CustomPlugin.Editor.csproj" />
  </ItemGroup>
  
  ...
  
</Project>
```

> [!NOTE]
> When publishing the packages to NuGet, paths to `.csproj` files get converted to NuGet package IDs.

## Package kind

The `<StridePackageKind>` property determines the type of the package (runtime, asset or editor). Possible values include: `Editor`, `Assets` and `Runtime`.

> [!NOTE]
> Unknown values (or no value) are same as setting `Runtime`.

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    
    ...
    
    <StridePackageKind>Assets</StridePackageKind>
  </PropertyGroup>
  
  ...
  
</Project>
```
