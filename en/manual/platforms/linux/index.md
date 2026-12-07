# Linux

**Linux** is a suite of open source operating systems. It isn't a single product, but instead a base for creating custom OS's, called **distributions**. Recently, it has been growing in popularity among gamers due to devices such as the Steam Deck.

It is possible to run games built for Windows on Linux using **compatibility layers** such as Proton, which is built into Steam. This however can decrease performance, making native builds a more preferable option.

## Development support

Stride fully supports developing games on Linux, when using the new Avalonia editor. The old WPF editor is still Windows-exclusive.

## General support

Starting with 4.4, Linux is no longer in an experimental state. **All engine features are fully supported on it**.

**Aside from Windows, Linux is one of the most actively maintained platforms**, due to many contributors using it on a daily basis. Still, if you want to make sure that all engine features continue being supported on Linux, consider [becoming a contributor](../../../contributors/index.md).

## Wayland

Wayland is a communication protocol between a display server and it's applications, that has gained popularity among many Linux desktop environments. Many apps however are still yet to adopt it, relying on the outdated X Windowing System (X11). They can work on Wayland compositors thanks to a compatibility layer "Xwayland", but can't utilize modern features that aren't present on X11 (such as fractional scalling).

Currently, **games made with Stride can only run using the X windowing system**, which is a standard among many games.

## In this section

* [Setup and requirements](setup-and-requirements.md)
* [Install the editor using Wine](install-the-editor-using-wine.md)
