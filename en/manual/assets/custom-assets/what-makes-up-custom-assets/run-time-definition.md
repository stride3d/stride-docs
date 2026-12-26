---
title: Custom assets — run-time definition
---
# Run-time definition

The run-time definition is a class containing your asset's data that's used in-game.

## What it holds

The run-time definition holds data that will be serialized to disk next to the build of your game. All asset-related properties are defined using attributes.

```csharp
[DataContract]
[ContentSerializer(typeof(DataContentSerializer<Example>))]
[ReferenceSerializer, DataSerializerGlobal(typeof(ReferenceSerializer<Example>), Profile = "Content")]
[DataSerializerGlobal(typeof(CloneSerializer<T>), Profile = "Clone")]
public class Example
{
    public int PublicField;
    public float PublicProperty { get; set; }

    // Methods won't be saved to disk
    public void Method()
    {
        // Your code here
    }
}
```

## Where it should go

The run-time definition can be in any package that will be used in builds. The rule of thumb is: **if you can reference it in your game's code, then it's in the right place.**

If you're making the plugin, the asset should be in the runtime package (the one that doesn't end with `.Assets` nor `.Editor`).

> [!NOTE]
> If you can't reference the run-time definition, it's likely that the package it belongs to isn't referenced by the `.Game` package. For more information about what this means and how to fix it, see [Dependencies](../../../files-and-folders/project-packages/index.md).

## Creating the run-time class

The run-time class doesn't have to inherit anything: everything is defined using attributes:

* [`DataContract`](xref:Stride.Core.DataContractAttribute) - Stride requires this attribute to make the class serializable.

* [`ContentSerializer`](xref:Stride.Core.Serialization.Contents.ContentSerializerAttribute) - specifies the serializer that should be used when loading/saving this type via `ContentManager`.

    You can use one of the following serializer types:
    * [`DataContentSerializer<NameOfClass>`]((xref:Stride.Core.Serialization.Contents.DataContentSerializer`1)) - a standard serializer for `NameOfClass`, every time the asset is loaded (e.g. using `Content.Load`) a new instance of it will be created
    * [`DataContentSerializerWithReuse<NameOfClass>`]((xref:Stride.Core.Serialization.Contents.DataContentSerializerWithReuse`1)) - serializer for `NameOfClass` which makes it that every call to `Content.Load` returns the same instance for the same asset

    TODO: VISUALIZATION

* [`ReferenceSerializer`](xref:Stride.Core.Serialization.Contents.ReferenceSerializerAttribute), [`DataSerializerGlobal(typeof(ReferenceSerializer<NameOfClass>) Profile = "Content")`](xref:Stride.Core.Serialization.DataSerializerGlobalAttribute) - these two attributes tell Stride to serialize instances of the class as references

    | Without `ReferenceSerializer` | With `ReferenceSerializer` |
    | :-: | :-: |
    | TODO: IMAGE | TODO: IMAGE |

* [`DataSerializerGlobal(typeof(CloneSerializer<NameOfClass>), Profile = "Clone")`](xref:Stride.Core.Serialization.DataSerializerGlobalAttribute) - tells stride which serializer to use when cloning the object. This is needed for some runtime and editor features.

## Serializing data

Runtime assets are serialized [similarly to scripts](../../../scripts/public-properties-and-fields.md), meaning that all `public` members are serialized by default and `internal`/`internal protected` require the [`[DataMember]`](xref:Stride.Core.DataMemberAttribute) attribute. To ignore a member, use the [`[DataMemberIgnore]`](xref:Stride.Core.DataMemberIgnoreAttribute) attribute.

```csharp
[DataContract]
[ContentSerializer(typeof(DataContentSerializer<Example>))]
[ReferenceSerializer, DataSerializerGlobal(typeof(ReferenceSerializer<Example>), Profile = "Content")]
[DataSerializerGlobal(typeof(CloneSerializer<T>), Profile = "Clone")]
public class Example
{
    // Serialized
    public int PublicProperty { get; set; }

    public int PublicField { get; set; }

    [DataMember]
    internal float InternalField;

    [DataMember]
    internal protected float InternalProtectedField;

    // Not serialized
    private int PrivateProperty { get; set; }

    internal string InternalFieldWithoutAnAttribute;
    
    [DataMemberIgnore]
    public int PublicIgnoredProperty;
}
```

> [!NOTE]
> Unlike components, rearranging members or putting them in categories **won't influence how they appear in the Property grid.**
