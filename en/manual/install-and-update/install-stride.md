# Install Stride

<span class="badge text-bg-primary">Beginner</span>

If you want to **create games using Stride**, this guide provides the installation steps you'll need to follow.

If you're interested in **building the Stride engine from source** or **contributing to its development**, please visit the [Stride GitHub repository](https://github.com/stride3d/stride).

## Installation steps

### [Installer (Windows-only)](#tab/installer)

1. Download the **Stride Installer** from the [official website](http://stride3d.net/download/).
 
2. Run the installer by double-clicking the **StrideSetup.exe** file and follow the on-screen instructions until the **Stride Launcher** is installed. Make sure to accept the privacy policy.

3. Open the Stride Launcher.

4. The Stride Launcher prompts you to install the latest version of Stride.

    ![](media/stride-launcher-install-latest-version-prompt.webp)

    Click **Yes** to install the latest version.

5. (Optional) The Stride Launcher asks if you want to install the Visual Studio extension. Installing it isn't mandatory and it can be done later from the launcher. For more information, visit [this section](#stride-extension).

    ![](media/install-VS-plug-in-prompt.webp)

    Click **Yes** to install the integration, or **No** to skip.

6. Stride is now installed and ready to use.

    ![](media/stride-launcher.webp)

### [Command line (Windows, Linux, macOS)](#tab/cli)

1. Install the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) or a newer one.

2. Run the following command to download the launcher:

    ```bash
    dotnet tool install -g stride.launcher
    ```

3. Open the Stride Launcher from the terminal:

    ```bash
    stride-launcher
    ```

    ![](media/stride-launcher.webp)

    > [!WARNING]
    > If the command isn't found, it means you're gonna have to add the dotnet tools path (`~/.dotnet/tools` by default) to the `PATH` environment variable. On unix-based platforms, this is typically done in the `~/.bashrc` file:
    >
    > ```bash
    > # Somewhere in the .bashrc file...
    > export PATH=$PATH;~/.dotnet/tools
    > ```

On first start, the launcher will add itself to your list of applications, making it possible launch it outside of the terminal by simply searching for it.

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

### The Stride Launcher can't install or start

If the first start of the launcher fails, its window says why, with the path of its log. Check your network connection, then click **Repair**.

### Stride still refuses to open

If you are still having issues with getting Stride to run, see [Troubleshooting — Stride doesn't run](../troubleshooting/stride-doesnt-run.md).
