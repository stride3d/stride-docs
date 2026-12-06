# Create a package

<span class="badge text-bg-primary">Intermediate</span>

In this guide, we will dive into how to create custom project packages.

**For .NET developers:** a Stride project package is a standard C# project.

## Create a platform package

![](media/platform-packages.webp)

Platform packages are created when adding a platform to the project. Steps on how to do that are located in [Add or remove a platform](../../platforms/add-or-remove-a-platform.md).

## Create a standard package

### [Game Studio](#tab/game-studio)

To create a new platform package, in the **Solution explorer** panel right click on your solution and select **New project...**

![](media/game-studio-new-package.webp)

You will then be able to choose from one of the templates. For a basic code library, select **Code library**.

TODO: IMAGE

### [Command line](#tab/command-line)

You can also create a library by using [Stride CLI](../../get-started/stride-cli.md).

```bash
stride new library --version YourProjectVersionHere --name PackageNameHere --output . --force
dotnet add NameOfGame.Game reference PackageNameHere
```

> [!WARNING]
> Make sure that the package doesn't already exist, as this command will overwrite it.

---

## Using your new project package

By default, newly created project packages are added as a dependency of `NameOfGame.Game`. A package that isn't referenced by anything is ignored by compiler, making all code and assets in it inaccessible in the built game.

![](media/project-package-unreferenced.webp)

For more information about how to remove or add references to a package, see [Dependencies](dependencies.md).

## See also

* [Add or remove a platform](../../platforms/add-or-remove-a-platform.md)
* [Package properties](package-properties.md)
* [Dependencies](dependencies.md)
