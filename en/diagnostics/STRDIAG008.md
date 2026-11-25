# Diagnostics warning STRDIAG008

> Struct members with the 'fixed' nodifier are not supported as a serialization target on member ___.

## Explanation

The Stride serializers can't handle `fixed` members in structs. The [`[DataMember]`](xref:Stride.Core.DataMemberAttribute) is always invalid on such a member.

## Example: Invalid Cases

The following example generates STRDIAG008:

```csharp
using Stride.Core;

public unsafe struct STRDIAG008
{
    [DataMember]
    public fixed byte Value[10];
}
```

## Solution

To resolve the warning, remove the [`[DataMember]`](xref:Stride.Core.DataMemberAttribute).

## References

- [Serialisation](../manual/scripts/serialization.md)
