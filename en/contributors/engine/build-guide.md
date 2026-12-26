# Building Stride from source — beginner guide

This guide will walk you through how to build Stride from its source code.

## Prerequsities

<!-- Copy these steps from the main repo's README.md -->

1. **Latest [Git](https://git-scm.com/downloads) with LFS** - the Windows installer includes LFS by default. For convenience, you can also use a UI client like [GitExtensions](https://gitextensions.github.io/).
2. **[Visual Studio 2026](https://visualstudio.microsoft.com/downloads/)** (Community edition is free), with these two workloads:
   - **.NET desktop development** (bundles the .NET 10 SDK)
   - **Desktop development with C++**

> [!NOTE]
> For a more detailed list of dependencies, check out [the detailed build guide](architecture/build/index.md#detailed-prerequisites).

## Download the source code

You can clone the source code using a GUI git client or from the command line:

1. (Recommended) **Fork the engine's [source code](https://github.com/stride3d/stride)** in order to be able to contribute back in the future.

    ![The fork button is located at the top of the repository page, next to its name.](media/stride-fork.webp)

2. **Copy the Git URL** of the repository.

    ![The Git URL is located under the green "Code" dropdown on the right side at the top of the repository page.](media/stride-copy-url.webp)

    > [!WARNING]
    > **Do NOT use Code > Download ZIP** option, as this won't include the LFS files.

3. **Clone the repository** using a Git GUI client or through command line:

    ```bash
    git clone GitUrlHere
    ```

    This will create a new folder in your current directory containing the engine's source code.

    > [!NOTE]
    > If you notice that the samples folder **weighs less than 200MB,** it means that the **LFS files weren't pulled successfully.** To fix this, run the following command:
    >
    > ```bash
    > git lfs pull
    > ```

## Solution files

**The main `Stride.slnx` solution file** is located in the root of the source directory and contains every project used for building the engine and its tools.

Additionally, there are these `.slnx` files:

* `samples/StrideSamples.slnx` - contains all sample projects
  * Each sample also has it's own `.slnx` solution file
* `sources/launcher/Stride.Launcher.slnx` - contains projects for the launcher and [Stride CLI](../../manual/get-started/stride-cli.md)
* `sources/tools/Stride.VisualStudio.slnx` - contains projects for the Stride Visual Studio extension

There are also `.slnf` files in the `sources/` directory, which are used by the CI for running tests.

## Difference between Wpf and Avalonia editors

Currently Game Studio is in a transitional period. The new Avalonia editor is still experimental and doesn't have as many features as the old Wpf version.

> [!NOTE]
> Only the Avalonia editor works on Linux and macOS.

## Building

### Building with Visual Studio

You can build the entire engine by building either the Wpf or Avalonia editor project:

* **Wpf:** `Stride.GameStudio` located in the `60-Editor/Wpf` solution folder (selected by default)
* **Avalonia:** `Stride.GameStudio.Avalonia` located in the `60-Editor/Avalonia` solution folder

![The build and run button is located in the top toolbar (look for the green play icon).](media/vs-build-gamestudio.webp)

### Building with command line

In order to build the engine and the editor, run the following command:

```bash
dotnet build Stride.slnx
```

You can also build and run the editor directly using the following command:

```bash
# Build the Wpf editor
dotnet run --project sources/editor/Stride.GameStudio

# Build the Avalonia editor
dotnet run --project sources/editor/Stride.GameStudio.Avalonia
```

## Additional properties

While running the build command, you can set certain parameters in order to change how Stride gets compiled.

```bash
dotnet build Stride.slnx -p:MyProperty=MyValue
```

Here's a list of some of those parameters:

<!-- Taken from https://github.com/stride3d/stride/blob/master/sources/sdk/Stride.Build.Sdk/Sdk/Stride.Local.props.template -->

| Parameter | Description |
| :-- | :-- |
| `StridePlatforms` | Platforms the engine builds. |
| `StridePublicVersion` | Sets the version of Stride that the build will use (e.g. `4.4.1`). |
| `StrideRedirectPackages` | When true (default), Stride will skip NuGet packing and instead use redirect packages that point to the binaries on-disk, saving time. |
| `StridePackContentTemplates` | When true, samples get packed with the build. |
| `StrideGraphicsApis` | Specifies which Graphics APIs should be built, each value is separated by `;`. To build all APIs (excluding `Null`), set the value to `All`. |
| `StrideTestDefaultGraphicsApi` | Changes the default Graphics API. |

> [!TIP]
> These properties can also be configured by modifying the `/build/Stride.Local.props` file.

## Troubleshooting & further reading

For more information and troubleshooting tips, check out [the detailed build guide](architecture/build/index.md).
