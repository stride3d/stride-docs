# Enable VR

<span class="badge text-bg-primary">Beginner</span>
<span class="badge text-bg-success">Programmer</span>

This page explains how to add support for VR headsets to your game, through OpenXR and OpenVR.

1. Add the `Stride.VirtualReality` package to your game project, with the version of its `Stride.Engine` reference. In Game Studio, use **Add dependency** on the project; in the project file, add:

    ```xml
    <PackageReference Include="Stride.VirtualReality" Version="..." />
    ```

    The package brings the native VR libraries (the OpenXR loader and OpenVR) into your game, so a game that doesn't use VR leaves it out.

2. In the **Asset view** (in the bottom pane by default), double-click the **Graphics Compositor** asset.

    ![Graphics compositor asset](../graphics/graphics-compositor/media/graphics-compositor-asset.png)

    The graphics compositor editor opens.

3. In the graphics compositor editor, select the **forward renderer** node.

    ![Select forward renderer](media/select-forward-renderer.png)

4. In the **Property grid** (on the right by default), set **Virtual Reality** to **VR headset**, and expand it.

    ![VR settings](media/vr-settings.png)

5. Next to **Required APIs**, click ![Green plus button](~/manual/game-studio/media/green-plus-icon.png) (**Add**).

    Game Studio adds a new API to the list.

    ![Add VR item](media/add-vr-api.png)

6. From the **Item** drop-down menu, select a VR API you want your game to support.

    ![Add API](media/select-vr-api.png)

    | API    | Description 
    |--------| --------
    | OpenXR | Supports the headsets whose runtime implements OpenXR, such as Meta's (Rift, and Quest through Link) and SteamVR's
    | OpenVR | Supports the SteamVR headsets, such as the Vive and the Index
    | Dummy  | Displays the game on the screen with two cameras (one per eye), instead of in the VR device. This is mainly useful for development. To display the dummy view in the Game Studio Scene editor, make sure the editor is connected to the forward renderer.

7. Repeat steps 5 and 6 to add as many APIs as you need.

8. Make sure the list order is correct. When your game runs, it attempts to use the devices in the list order. For example, if the first item is Dummy, the game uses no VR device. If the last item is Dummy, the game only uses it if there is no VR device available. An API whose native library the game doesn't have is skipped. OpenXR and OpenVR have native libraries for Windows x64 only, so on Windows on ARM64 the game always uses the dummy device.

    To change the order, change the selected VR device in each item.

    > [!TIP]
    > We recommend the following list order for most situations:
    >
    > * Item 0: OpenXR
    >
    > * Item 1: OpenVR
    >
    > This means your game uses OpenXR when the headset's runtime has it, and OpenVR otherwise.

9. Enable **Enabled**.

    ![VR renderer settings](media/vr-renderer-settings.png)

Your game is now ready to use VR.

> [!NOTE]
> After you change APIs, you need to reload the project (**File > Reload project**) for the change to take effect at runtime.

## VR properties

| Property                | Description      
|-------------------------|--------
| Ignore camera rotation  | Disable camera movement from inputs other than VR devices, helping to reduce [VR sickness](vr-sickness.md)
| Resolution scale        | The resolution of the image displayed in the VR device. Higher resolutions produce better images, but require more GPU.

## Multisample anti-aliasing 

As aliasing artifacts are more obvious in VR, we recommend you enable **MSAA** (multisample anti-aliasing) in the forward renderer properties (above **Virtual Reality**).

![MSAA](media/MSAA.png)

> [!NOTE]
> MSAA isn't supported for Direct3D 11 or lower.

## Disable screen synchronization

For best performance, VR games need to run at 90FPS. This means you have to turn off synchronization with your monitor. 

For now, this is done in a script. We recommend you use `IsDrawDesynchronized` in `IsFixedTimeStep`.

```cs
using System;
using Stride.Engine;

namespace VRSandbox
{
    class VRSandboxApp
    {
        static void Main(string[] args)
        {
            using (var game = new Game())
            {
                // VR needs to run at 90 fps, vsync must be disabled, draw must be not synchronized
                // You might want to set physics time step to 90 fps as well if you use character controller with unregular movements, but please avoid that! use Kinematic rigidbodies when possible.
                game.IsFixedTimeStep = true;
                game.IsDrawDesynchronized = true;
                game.GraphicsDeviceManager.SynchronizeWithVerticalRetrace = false;
                game.TargetElapsedTime = TimeSpan.FromSeconds(1 / 90.0f);
                game.Run();
            }
        }
    }
}
```

## See also

* [VR sickness](vr-sickness.md)
* [Graphics compositor](../graphics/graphics-compositor/index.md)
