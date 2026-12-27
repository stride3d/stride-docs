---
title: Custom assets — design-time definition
---
# Design-time definition

When saving the asset in the `Assets/` folder and in the editor, Stride uses the **design-time definition**.

## What it holds

The design-time definition typically holds all serializable members of the [run-time definition](run-time-definition.md) along with additional code used during asset compilation (e.g. properties related to how it should be serialized or utility methods).

```csharp
namespace MyPlugin.Assets;

[AssetDescription(FileExtension, AllowArchetype = false)]
[AssetContentType(typeof(Example))]
[AssetFormatVersion(nameof(MyPlugin.Assets), CurrentVersion)]
public sealed class ExampleAsset : Asset
{
    private const string CurrentVersion = "1.0.0.0";
    public const string FileExtension = ".example";

    // Serializable members from the run-time definition
    public int PublicField;
    public float PublicProperty { get; set; }

    // Additional members
    public bool ClampPublicProperty;

    public float GetFinaPublicProperty() =>
        ClampPublicProperty ? float.Clamp(PublicProperty, 0f, 1f) : PublicProperty;
}
```

## Where it should go

**We recommend keeping the design-time definition class in an assets package,** however nothing bad will happen if you put it next to the run-time class.

## Creating the design-time class

Design-time definitions are created by inheriting from one of the following classes:

* [`Asset`](xref:Stride.Core.Assets.Asset) - the standard asset class, only containing values editable in Game Studio
* [`AssetWithSource`](xref:Stride.Core.Assets.AssetWithSource) - an asset that holds a resource (e.g. [Texture](xref:Stride.Graphics.Texture))
* [`AssetComposite`](xref:Stride.Core.Assets.AssetComposite) - an asset whose parts can be individually referenced
* [`AssetCompositeHierarchy`](xref:Stride.Core.Assets.AssetCompositeHierarchy`2) - just like the above, except that it's parts use a hierarchy structure (e.g. entities in a scene)

Design-time definitions additionally need these attributes:

* [`[AssetDescription]`](xref:Stride.Core.Assets.AssetDescriptionAttribute) - describes common asset metadata (including extension)
* [`[AssetContentType]`](xref:Stride.Core.Assets.AssetContentTypeAttribute) - tells Stride which class is the run-time representation
* [`[AssetFormatVersion]`](xref:Stride.Core.Assets.AssetFormatVersionAttribute) - describes the version of the asset
* [`[DataContract(name)]`](xref:Stride.Core.DataContractAttribute) (optional) - override the existing data contract attribute with a different name (instead of just the class name)
