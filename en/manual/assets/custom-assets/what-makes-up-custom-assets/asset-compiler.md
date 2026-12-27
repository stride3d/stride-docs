---
title: Custom assets — asset compiler
---
# Custom asset compiler

The compiler is responsible for converting data from a design-time asset to a run-time as well as providing asset dependencies

TODO: VISUALIZATION

## How compilation works

Custom asset compilers provide a list of commands that should be executed step-by-step for a design-time asset when trying to save its data in the content system. This is also when the design-time to run-time conversion happens: a command works with a design-time asset, but has to save it as its run-time counterpart.

TODO: VISUALIZATION

## Creating the asset compiler

Here's an example of a typical asset compiler.

```csharp
[AssetCompiler(typeof(ExampleAsset), typeof(AssetCompilrationContext))]
public class ExampleAssetCompiler : AssetCompilerBase
{
    protected override void Prepare(AssetCompilerContext context, AssetItem assetItem, string targetUrlInStorage, AssetCompilerResult result)
    {
        result.buildSteps = new AssetBuildSteps(assetItem)
        {
            // Here's where we put our custom command
            new MyExampleAssetCommand(targetUrlInStorage, (ExampleAsset)assetItem.Asset, assetItem.Package)
        };
    }
}
```

It doesn't do much by itself — it only provides a list of steps to serialize the asset in the [`Prepare`](xref:Stride.Core.Assets.Compiler.AssetCompilerBase.Prepare(Stride.Core.Assets.Compiler.AssetCompilerContext,Stride.Core.Assets.AssetItem,System.String,Stride.Core.Assets.Compiler.AssetCompilerResult)) method. The actual conversion and serialization happens in the command itself.

```csharp
public class MyExampleAssetCommand(string url, ExampleAsset parameters, IAssetFinder assetFinder) : AssetCommand<ExampleAsset>(url, parameters, assetFinder)
{
    protected override async Task<ResultStatus> DoCommandOverride(ICommandContext commandContext)
    {
        var assetManager = new ContentManager(MicrothreadLocalDatabases.ProviderService);

        // Create the run-time asset
        var runtimeAsset = new Example
        {
            // Populate the class with data from the design-time asset
        }
        
        assetManager.Save(Url, runtimeAsset);
        commandContext.Logger.Info($"Saving {nameof(YOUR_CLASS)}");
        return ResultStatus.Successful;
    }
}
```

> [!TIP]
> We recommend putting the command class in the compiler class.
> 
> ```csharp
> [AssetCompiler(typeof(ExampleAsset), typeof(AssetCompilrationContext))]
> public class ExampleAssetCompiler : AssetCompilerBase
> {
>     ...
> 
>     public class MyExampleAssetCommand(string url, ExampleAsset parameters, IAssetFinder assetFinder) : AssetCommand<ExampleAsset>(url, parameters, assetFinder)
>     {
>         ...
>     }
> }
> ```

### Asset dependencies

As you might already be aware, Stride only bundles assets that it determines are used in the game based on their dependencies.

![](../../media/asset-reference-visualization.webp)

However, by default Stride doesn't know about dependencies of your custom asset. To fix that, you'll have to override the [`GetInputFiles`](xref:Stride.Core.Assets.Compiler.AssetCompilerBase.GetInputFiles*) method in the asset compiler.

Here's an example where a custom assets contains a list of prefabs in the `PrefabCollection` property:

```csharp
[AssetCompiler(typeof(ExampleAsset), typeof(AssetCompilrationContext))]
public class ExampleAssetCompiler : AssetCompilerBase
{
    public override IEnumerable<ObjectUrl> GetInputFiles(AssetItem assetItem)
    {
        // Get reference to the design-time asset
        var asset = (ExampleAsset)assetItem.Asset;

        foreach (var item in asset.PrefabCollection)
        {
            // Try getting the url of the asset
            // If it doesn't have one, skip it
            var url = AttachedReferenceManager.GetUrl(item);
            if (string.IsNullOrEmpty(url)) continue;

            // Yield a dependency
            yield return new ObjectUrl(UrlType.Content, url);
        }
    }
}
```

The method yields [`ObjectUrl`](xref:Stride.Core.Serialization.Contents.ObjectUrl) instances containing a url in the content system.
