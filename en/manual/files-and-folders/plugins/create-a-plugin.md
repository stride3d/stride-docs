# Create a plugin

<span class="badge text-bg-primary">Advanced</span>
<span class="badge text-bg-success">Programmer</span>

Anyone can create their own custom plugin either specifically for their game, or as a package to publish on [NuGet](../external-packages/what-is-nuget.md).

## Create a new plugin project

In the project creation dialogue, you can select either the **Empty plugin** or **Plugin example** templates to create a new project that only contains a setup for a plugin.

TODO: IMAGE

For more information on how to do this, see [Create a project](../../get-started/create-a-project.md).

## Create a new plugin in an existing project

### [Game Studio](#tab/game-studio)

1. In the **Solution explorer** right click on your solution and select **New project...**

    ![](../project-packages/media/game-studio-new-package.webp)

2. Select one of the following options:

    * **Empty plugin** - an empty plugin that contains only the bare necessities
    * **Plugin example** - a plugin with a custom asset, an editor gizmo and a component with a custom icon

3. Give them a unique name.

Now, you should see 3 new packages appear in your project.

### [Stride CLI](#tab/cli)

Plugins can be created with the `stride new` command. You can use one of the following templates:

* plugin - an empty plugin that only contains the bare necessities
* plugin-example - a plugin containing a custom asset, editor gizmo and a component with a custom icon

```bash
stride new plugin-example --name NameOfPlugin --version StrideVersionUsedByProject
dotnet solution add NameOfPlugin/NameOfPlugin.Editor
```

> [!TIP]
> You can create plugin packages in the same directory as other packages in your project by adding `--force --output .` flags to the first command.

---
