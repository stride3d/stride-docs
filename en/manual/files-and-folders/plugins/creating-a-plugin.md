# Creating a plugin

Stride provides a template for creating new plugins in your projects.

The plugin template contains built-in scripts to quickly get you up-to-speed:

* Example custom asset, including templates and sprites
* Example custom editor gizmo
* Example editor plugin

## Create a new plugin project

In the project creation dialogue, you can select the **Plugin** template to create a new project that only contains plugin code.

TODO: IMAGE

For more information on how to do this, see [Create a project](../../get-started/create-a-project.md).

## Create a new plugin in your project

### [Game Studio](#tab/game-studio)

1. In the **Solution explorer** right click on your solution and select **New project...**

    ![](../project-packages/media/game-studio-new-package.webp)

2. Select **Plugin**.

    TODO: IMAGE

3. Give your plugin a unique name

    TODO: IMAGE

Now, you should see 3 new packages appear in your project.

### [Stride CLI](#tab/cli)

Run the following commands:

```bash
stride new plugin --name NameOfPlugin --version StrideVersionUsedByProject
dotnet solution add NameOfPlugin/NameOfPlugin.Editor
```

The first command will create 3 new packages for your plugin in the `NameOfPlugin` folder and the second one will add them to your solution.

> [!TIP]
> You can create plugin packages in the root folder by adding `--force --output .` flags to the first command.

---

## Cleaning up a new plugin

TODO: Finish this when the plugin template is finalized
