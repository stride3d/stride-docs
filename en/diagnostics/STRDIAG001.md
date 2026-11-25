# Diagnostics warning STRDIAG001

> The [`[DataContract]`](xref:Stride.Core.DataContract) is not valid for the type ___. Expected is a `public`/`internal` Accessor.

## Explanation

The [`[DataContract]`](xref:Stride.Core.DataContractAttribute) can only be applied to `public`/`internal` type properties and fields. Lower access modifiers (such as `private`) will cause 

## Example

### Private inner class

The following example generates STRDIAG001:

```csharp
using Stride.Core;

public class STRDIAG001
{
    [DataContract]
    private class InnerClass { }
}
```

### File-scoped class

```csharp
using Stride.Core;

[DataContract]
file class STRDIAG001
{
}
```

## Solution

To resolve the warning, increase the accessibility of the type to `public`/`internal` or remove the [`[DataContract]`](xref:Stride.Core.DataContractAttribute).

## References

- [Serialisation](../manual/scripts/serialization.md)
