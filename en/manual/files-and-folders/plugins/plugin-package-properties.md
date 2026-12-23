# Plugin package properties

<span class="badge text-bg-primary">Advanced</span>
<span class="badge text-bg-success">Programmer</span>

There are many properties that can be adjusted in a `.csproj` file of a plugin package. This page is meant to document some of those.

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
    <!-- Link all other packages associated with the plugin -->
    <StrideCompanionProject Include="..\CustomPlugin.Assets\CustomPlugin.Assets.csproj" />
    <StrideCompanionProject Include="..\CustomPlugin.Editor\CustomPlugin.Editor.csproj" />
  </ItemGroup>
  
  ...
  
</Project>
```

## Package kind

The `<StridePackageKind>` property determines the type of the package (runtime, asset or editor). Possible values include: `Editor`, `Assets` and `Runtime`.

> [!NOTE]
> Not setting any value is the same as setting the property to `Runtime`.

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    
    ...
    
    <StridePackageKind>Assets</StridePackageKind>
  </PropertyGroup>
  
  ...
  
</Project>
```

## Stride editor toolkit

TODO

## Use WPF

TODO
