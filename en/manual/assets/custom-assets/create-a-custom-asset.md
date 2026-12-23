# Create a custom asset

This guide goes over what you need to do create a barebones custom asset.

## What you'll need

* A run-time asset definition
* A compile-time asset definition
* An asset compiler for your class

> [!NOTE]
> Certain types of assets may not require some of these, however explaining that is outside of the scope of this page.

## Creating a custom aseet

1. Create a new file for the run-time definition and paste the following code into it. Remember to change the name `Example` to something else.
    
    ```csharp
    [DataContract]
    [ContentSerializer(typeof(DataContentSerializer<Example>))]
    [ReferenceSerializer, DataSerializerGlobal(typeof(ReferenceSerializer<Example>), Profile = "Content")]
    [DataSerializerGlobal(typeof(CloneSerializer<T>), Profile = "Clone")]
    public class Example
    {
        
    }
    ```
    
    > [!TIP]
    > **When making a plugin:** make sure to put the run-time definition script in the runtime package.

2. Create a new file for the design-time definition and paste the following code. Remember to change the name `ExampleAsset`, the run-time type `Example` and file extension defined in `FileExtension`.
    
    ```csharp
    [AssetDescription(FileExtension, AllowArchetype = false)]
    [AssetContentType(typeof(Example))]
    [AssetFormatVersion(nameof(MyPlugin.Assets), CurrentVersion)]
    public sealed class ExampleAsset : Asset
    {
        private const string CurrentVersion = "1.0.0.0";
        public const string FileExtension = ".example";
    }
    ```

    > [!TIP]
    > **When making a plugin:** make sure to put the design-time definition script in the asset package.

3. Create a new file for the asset compiler and paste the following code. Make sure to change the name `ExampleAssetCompiler` and the design-time type `ExampleAsset`.
    
    ```csharp
    [AssetCompiler(typeof(ExampleAsset), typeof(AssetCompilrationContext))]
    public class ExampleAssetCompiler : AssetCompilerBase
    {
        protected override void Prepare(AssetCompilerContext context, AssetItem assetItem, string targetUrlInStorage, AssetCompilerResult result)
        {
            result.buildSteps = new AssetBuildSteps(assetItem)
            {
                new MyExampleAssetCommand(targetUrlInStorage, (ExampleAsset)assetItem.Asset, assetItem.Package)
            };
        }
    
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
    }
    ```

    > [!TIP]
    > **When making a plugin:** make sure to put the design-time definition script in the asset package.

4. You should now be ready to start creating your custom asset.

## Where to go from here

TODO: FINISH
Make a template file so you can actually add it.
