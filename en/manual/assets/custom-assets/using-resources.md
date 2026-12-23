---
title: Custom assets — Using resources
---
# Using resources

Assets can reference data from external non-engine files (e.g. images, models) to include them with the game for use at runtime.

**For example:** a texture asset can reference an external `.png` file, so that materials can read it's pixels through that asset.

## Assets with source

`AssetWithSource` is a type of asset that holds a single reference to a resource. These can be integrated with the rest of the engine to, for example, show up when dragging a resource into the **Asset view**.

You can make convert your `Asset` to an `AssetWithResource` by changing your design-time definition:

```csharp
// Attributes
public class ExampleWithResourceAsset : AssetWithSource
{
    // Rest of the asset here
}
```

Your asset will now have an additional `Source` property, which you can link to a file in the **Property grid**.

TODO: IMAGE

## Serialization

There are two ways of going about serializing resource data:
* Embed it in the asset
* Save it in the content system separately

### Embedding data in the asset

This one is fairly straightforward. You can use data from the file in order to populate a field of the run-time asset during compilation.

First, make sure to add a field that will store it.

```csharp
// Attributes go here
public class RuntimeDefinition
{
    public string ResourceData { get; set; }
}
```

You can then modify your asset compilation command to yield the resource file path as a dependency and then use it's contents in the `DoCommandOverride` method.

```csharp
public class MyExampleAssetCommand(string url, ExampleAsset parameters, IAssetFinder assetFinder) : AssetCommand<ExampleAsset>(url, parameters, assetFinder)
{
    public override IEnumerable<ObjectUrl> GetInputFiles()
    {
        yield return new ObjectUrl(UrlType.File, Parameters.SourcePathFromDisk);
    }
    
    protected override async Task<ResultStatus> DoCommandOverride(ICommandContext commandContext)
    {
        var assetManager = new ContentManager(MicrothreadLocalDatabases.ProviderService);

        var assetPath = parameters.Source.GetParent();
        var resourcePath = UPath.Combine(assetPath, videoAsset.Source);

        // Create the run-time asset
        var runtimeAsset = new RuntimeDefinition
        {
            ResourceData = File.ReadAllText(resourcePath),
        }
        
        assetManager.Save(Url, runtimeAsset);
        commandContext.Logger.Info($"Saving {nameof(YOUR_CLASS)}");
        return ResultStatus.Successful;
    }
}
```

### Saving data separately

Alternatively, you can save the resource file in the content system as a separate item. It can then be read like a standard file at runtime.

> [!TIP]
> Consider adding a helper method to your runtime asset to make it easier to load resource data.

## Using more resources in a single asset

TODO: Finish

You don't have to use `AssetWithSource`, you can just make your own `UFile` properties/fields and assign them that way. Make sure to yield them in the asset compiler command.
