# Install Stride

<span class="badge text-bg-primary">Beginner</span>

If you want to **create games using Stride**, this guide provides the installation steps you'll need to follow.

If you're interested in **building the Stride engine from source** or **contributing to its development**, please visit the [Stride GitHub repository](https://github.com/stride3d/stride) for instructions on how to build from source and contribute to the project.

The **Stride Launcher** installs and updates Stride versions and starts Game Studio. It runs on Windows, Linux and macOS. Game Studio, the editor, runs on Windows only for now: on Linux, see [Install the editor using Wine](../platforms/linux/install-the-editor-using-wine.md).

## Install on Windows

1. Download the Stride installer, **StrideSetup-win-x64.msi**, from the [Stride website](https://stride3d.net/download/). On a Windows on Arm machine, take **StrideSetup-win-arm64.msi**.

2. Run it and follow the on screen instructions. It installs the Stride Launcher for your account, without administrator rights, and adds it to the Start menu.

3. Open the Stride Launcher. On its first start, it installs what it needs, with a progress window:

    * the .NET SDK, if your machine doesn't have it. Windows asks for administrator rights for it.
    * the latest version of the launcher itself.

4. The Stride Launcher prompts you to install the latest version of Stride.

    ![No version installed](media/stride-launcher-install-latest-version-prompt.webp)

    Click **Yes** to install the latest version.

5. (Optional) The Stride Launcher asks if you want to install the Visual Studio integration. Installing it isn't mandatory and it can be done later with the launcher. For more information, visit [this section](#stride-extension).

    ![Install Visual Studio integration](media/install-VS-plug-in-prompt.webp)

    Click **Yes** to install the integration, or **No** to skip.

6. Stride is now installed and ready to use.

    ![Stride ready to use](media/stride-launcher.webp)

The launcher updates itself when it starts: you don't need to download the installer again.

## Install on Linux and macOS

The Stride Launcher is a [.NET tool](https://learn.microsoft.com/en-us/dotnet/core/tools/global-tools).

1. Install the [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0) or a newer one.

2. Install the launcher from a terminal:

    ```bash
    dotnet tool install -g Stride.Launcher
    ```

3. Start it:

    ```bash
    stride-launcher
    ```

    If the command isn't found, open a new terminal, or add the folder of .NET tools (`~/.dotnet/tools`) to your `PATH`.

On its first start, the launcher adds itself to your applications: to the applications menu on Linux, and to the `Applications` folder of your home folder on macOS. From then on, you can start it from there. It updates itself when it starts.

If you use the [Stride CLI](../get-started/stride-cli.md), `stride launcher` does steps 2 and 3 for you.

## Installation location

The engine and it's editor Game Studio are packaged using [NuGet](https://learn.microsoft.com/en-us/nuget/what-is-nuget), which is the packaging format used in C# projects. This means that **Stride's installation location is managed by the NuGet package manager** and **can't be easily changed by the user**.

Changing the installation location is possible, but explaining this is outside of the scope of this page.

## Stride Extension

Stride has an optional extension that's available for some IDEs.

* <span class="positive"/> **What it does:** provides shader syntax highlighting useful utilities related to the engine.
* <span class="negative"/> **What it doesn't do:** provide C# syntax highlighting for Stride (that works without the extension).

The extension can be installed for Visual Studio via the launcher, by navigating to the **Visual Studio extension** section. For other IDEs, visit the [Stride Extension page](../get-started/visual-studio-extension.md).

![](media/vs-extension.webp)

> [!NOTE]
> The "Visual Studio 2022: Install" button will also work for Visual Studio 2026.

## Troubleshooting

### `Could not find a compatible version of MSBuild.` or `Path to dotnet executable is not set.`

If you click **Start** and see one of the above error messages, close the Stride Launcher and restart it. This issue is caused by the Stride Launcher not detecting the .NET SDK installation. Restarting the Stride Launcher should resolve the issue. Alternatively, restart your computer.

Example error: ![First launch error](media/stride-launcher-first-time-after-installation-error.webp)

### The Stride Launcher can't install or start

If the first start of the launcher fails, its window says why, with the path of its log. Check your network connection, then click **Repair**.

### Stride still refuses to open

If you are still having issues with getting Stride to run, see [Troubleshooting — Stride doesn't run](../troubleshooting/stride-doesnt-run.md).
