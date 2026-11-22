# Diagnostics Warning STRDIAG014

> Asset type ___ compiles files to ___, which no referenced assembly declares. Add `[assembly: Stride.Core.Serialization.AssetFileExtension(...)]` to a runtime assembly that games reference and this assembly references: your own runtime project, or ___ if you can change it, so the asset URL constants of games are typed.

## Explanation

When creating a custom asset, when the design-time representation is placed in a different assembly (which is typically the case for plugins), Stride requires you to register the asset type under a given extension using the `[AssetFileExtension]` attribute.

## Example

Let's say we have a class `EnemyData`, which is meant to represent the run-time version of our custom asset. This class belongs in the `MyGame.EnemyBehaviours` project package.

We then have `EnemyDataAsset` (the design-time representation of the asset) and `EnemyDataAssetCompiler` (the compiler for the asset) in a different project package called `MyGame.EnemyBehaviours.Assets`, which is only used during asset compilation and in the editor. This is also where we define and register our `.gmendat` extension.

We now have a problem: Stride can't tell at runtime which class it should use for deserializing a `.gmendat` asset, because the information about what it represents is in a project package that isn't available in the compiled project.

The solution to this, is to simply tell Stride this information by creating a file under `MyGame.EnemyBehaviours/Properties/AssetFileExtension.cs` with the following code:

```csharp
using Stride.Core.Serialization;

[assembly: Stride.Core.Serialization.AssetFileExtension(".gmendat", typeof(EnemyData))]
```

## Solution

Create a new file `Properties/AssetFileExtension.cs` in the project package holding your runtime custom asset definition and add the following code to it:

```csharp
using Stride.Core.Serialization;

// Create an entry like this for every custom asset defined in your assembly
[assembly: Stride.Core.Serialization.AssetFileExtension(".myExtension" typeof(AssetType))]
```

## References

* [Create a custom asset](../manual/scripts/custom-assets.md)
