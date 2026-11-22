# Diagnostics Warning STRDIAG015

> The ___ asset constants are untyped: this asset type moved out of the engine; reference the ___ package to get typed constants

## Explanation

The **STRDIAG015** warning is related to the [automatically generated `Assets` class](../manual/assets/use-an-asset-in-code.md) that contains references to all assets available in your project. It occurs whenever Stride detects assets with an **extension that was previously a part of the engine, but has been moved to a seaprate plugin**, which hasn't been added to your project.

## Example

If your project contains the [UI page asset](../manual/ui/ui-pages.md), but doesn't reference the `Stride.UI` package, the `Assets` class won't contain a reference to it, as it can't use an asset type which isn't a part of your game.

## Solution

Add the missing package dependency from the error message. For more information on how to do this, see [Dependencies](../manual/files-and-folders/project-packages/dependencies.md).

## References

* [Use an asset in code](../manual/assets/use-an-asset-in-code.md)
* [Dependencies](../manual/files-and-folders/project-packages/dependencies.md)
