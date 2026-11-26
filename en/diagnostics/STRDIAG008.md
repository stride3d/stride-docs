# Diagnostics warning STRDIAG008

> Using [`[DataMember]`](xref:Stride.Core.DataMemberAttribute) on a struct members with the `fixed` modifier is not allowed.

## Explanation

**Stride doesn't support serializing members using the `fixed` modifier.** Adding the [`[DataMember]`](xref:Stride.Core.DataMemberAttribute) attribute to them resulsts in this warning.

## Example

```csharp
using Stride.Core;

public unsafe struct Example
{
    [DataMember]
    public fixed byte Value[10];
}
```

## Solution

To resolve the warning, remove the [`[DataMember]`](xref:Stride.Core.DataMemberAttribute) attribute from the offending member.

## References

- [Serialization](../manual/scripts/serialization.md)
