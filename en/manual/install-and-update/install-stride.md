# Install Stride

<span class="badge text-bg-primary">Beginner</span>

If you want to **create games using Stride**, this guide provides the installation steps you'll need to follow.

If you're interested in **building the Stride engine from source** or **contributing to its development**, please visit the [Stride GitHub repository](https://github.com/stride3d/stride) for instructions on how to build from source and contribute to the project.

## Installation steps

### [Installer (Windows-only)](#tab/installer)

1. Download the Stride Installer from the [Stride website](http://stride3d.net/download/).
 
2. Run the installer by double-clicking the **StrideSetup.exe** file and follow the on screen instructions until the **Stride Launcher** is installed. Make sure to accept the privacy policy.

    > [!WARNING]
    > If the .NET SDK has never been installed on your machine, the .NET SDK installation window **might appear behind** the Stride installation window.
    > 
    > ![Image of the .NET installation window](media/install-dotnet-SDK.webp)

3. Open the launcher.

4. The Stride Launcher prompts you to install the latest version of Stride.

    ![No version installed](media/stride-launcher-install-latest-version-prompt.webp)

    Click **Yes** to install the latest version.

5. (Optional) The Stride Launcher asks if you want to install the Visual Studio integration. Installing it isn't mandatory and it can be done later with the launcher. For more information, visit [this section](#stride-extension).

    ![Install Visual Studio integration](media/install-VS-plug-in-prompt.webp)

    Click **Yes** to install the integration, or **No** to skip.

6. Stride is now installed and ready to use.

    ![Stride ready to use](media/stride-launcher.webp)

### [Command line](#tab/cli)

1. Make sure you have the **.NET SDK** installed on your machine.

2. Run the following command to download the launcher:

    ```bash
    dotnet tool install -g stride.launcher
    ```

> [!NOTE]
> If you want to manage versions of Stride through the command line instead of the launcher, check out [Stride CLI](../get-started/stride-cli.md).

---

## Installation location

The engine and it's editor Game Studio are packaged using [NuGet](https://learn.microsoft.com/en-us/nuget/what-is-nuget), which is the packaging format used in C# projects. This means that **Stride's installation location is managed by the NuGet package manager** and **can't be easily changed by the user**.

Changing the installation location is possible, but explaining this is outside of the scope of this page.

## Stride Extension

Stride has an optional extension that's available for some IDEs.

* <span class="positive"/> **What it does:** provides shader syntax highlighting useful utilities related to the engine.
* <span class="negative"/> **What it doesn't do:** provide C# syntax highlighting for Stride (that works without the extension).

The extension can be installed for Visual Studio via the launcher, by navigating to the **Visual Studio extension** section. For other IDEs, visit the [Stride Extension page](../get-started/visual-studio-extension.md).

![](media/vs-extension.webp)

## Troubleshooting

### `Could not find a compatible version of MSBuild.` or `Path to dotnet executable is not set.`

If you click **Start** and see one of the above error messages, close the Stride Launcher and restart it. This issue is caused by the Stride Launcher not detecting the .NET SDK installation. Restarting the Stride Launcher should resolve the issue. Alternatively, restart your computer.

Example error: ![First launch error](media/stride-launcher-first-time-after-installation-error.webp)

### Stride still refuses to open

If you are still having issues with getting Stride to run, see [Troubleshooting — Stride doesn't run](../troubleshooting/stride-doesnt-run.md).
