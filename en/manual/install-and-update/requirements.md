# Requirements

## General requirements 

To develop projects with Stride, you need:

| Requirement | Specifications |
| :-- | :-- |
| Hard drive space | 5GB |
| Operating system | Windows 10/11, Linux or macOS |
| CPU | x64 |
| GPU | Direct3D 10+ compatible GPU |
| RAM | 4GB (minimum), 8GB (recommended)<sup>1</sup> |
| .NET SDK | 8+<sup>2</sup> |

<sup>1</sup> RAM requirements vary depending on your project:
* Developing simple 2D applications doesn't require much RAM.
* Developing 3D games with lots of assets requires larger amounts of RAM.
 
<sup>2</sup> .NET SDK is automatically downloaded with the Stride installer.

## Mobile development requirements 

To develop for mobile platforms, you also need:

| Platform | Requirements |
| :-- | :-- |
| Android | Xamarin<sup>3</sup> |
| iOS | Mac computer, Xamarin<sup>3</sup> |

<sup>3</sup> Xamarin is included with Visual Studio installations. For instructions on installing Xamarin with Visual Studio, see [this MSDN page](https://docs.microsoft.com/en-us/visualstudio/cross-platform/setup-and-install).

## Running Stride games

To run games made with Stride, you need:

- .NET 10 if your application is not [self-contained](../files-and-folders/building-the-game/setup.md#self-contained)
- DirectX11 (included with Windows 10 and later) or Vulkan depending on the platform, and the graphics API override set in your `.csproj`
- Visual C++ 2015 runtimes (x86 and/or x64, depending on what you set in your project properties in Visual Studio)

## Supported platforms

For information about platforms Stride supports, see [Platforms](../platforms/index.md).
