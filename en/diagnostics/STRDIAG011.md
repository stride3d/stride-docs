# Diagnostics warning STRDIAG011

> Asset type ___ declares file extension ___, which is missing from `<StrideProjectAssetExtensions>`. Add `<StrideProjectAssetExtensions>$(StrideProjectAssetExtensions);{1}</StrideProjectAssetExtensions>` to `<PropertyGroup>` in the `.csproj` or `.targets` file, so the asset compiler captures it into the `.sdbuild` manifest.

## Explanation

Custom assets define their own file extension with the [`[AssetDescription]`](xref:Stride.Core.Assets.AssetDescriptionAttribute) attribute which also has to be added in the `.csproj` file that they belong to. This warning occurs when that second step was missed.

## Example

Here's a file that's placed in `MyGame.CustomAssets/Example.cs`.

```csharp
using Stride.Core.Assets;

[AssetDescription(".example", AllowArchetype = false)]
public sealed class Example : Asset
{
    
}
```

And here's the `.csproj` file located in `MyGame.CustomAssets/MyGame.CustomAssets.csproj`:

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <RootNamespace>MyGame.CustomAssets</RootNamespace>
  </PropertyGroup>

  ...

</Project>
```

The above project is missing the `<StrideProjectAssetExtensions>` property, which should contain the custom extension used by `Example.cs`. Adding it will fix the problem.

```xml
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <TargetFramework>net10.0</TargetFramework>
    <RootNamespace>MyGame.CustomAssets</RootNamespace>
    <StrideProjectAssetExtensions>.example</StrideProjectAssetExtensions>
  </PropertyGroup>

  ...

</Project>
```

> [!TIP]
> If your project package defines multiple assets with different extensions, you can add them to the `.csproj` by joining them together with `;`
> 
> ```xml
> <StrideProjectAssetExtensions>.example;.other;.etc</StrideProjectAssetExtensions>
> ```

## Solution

To resolve the warning, simply add the `<StrideProjectAssetExtensions>` property with the correct extension(s) to the `.csproj` file that your asset class belongs to. Make sure that the extension doesn't have a typo in both files.

## References

* [Custom assets](../manual/scripts/custom-assets.md)
