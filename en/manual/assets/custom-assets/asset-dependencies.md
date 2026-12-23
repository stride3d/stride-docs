---
title: Custom assets — Asset dependencies
---
# Asset dependencies

Assets can reference other assets and resources in order to use their data.

## Referencing other assets

In the design-time definition, you can create fields and properties that use the run-time type of other assets.

```csharp
// Attributes go here
public class DesignTimeDefinition : Asset
{
    public Prefab TemplatePrefab { get; set; }
}
```

This is how it will show up in the **Property grid**:

For the run-time definition, you can use the run-time asset type directly, or a `UrlReference` to it, depending if you want your reference to be loaded automatically or manually. For more information, see [Use an asset in code](../use-an-asset-in-code.md).

```csharp
// Attributes go here
public class RunTimeDefinition
{
    public Prefab TemplatePrefab { get; set; }
}
```

## Compiling dependencies

You can copy references from the design-time to run-time type during compilation without any problems, but you have to make sure **they are compiled before your asset.**

To do that, you need to tell Stride what it needs to compile first before your asset. This can be done in two different ways:

* Tell Stride which individual files your asset depends on
* Tell Stride the type of assets that your asset depend on

### Declaring individual files

### Dedclaring types of assets

## Resources
