# Custom assets

Stride allows you to create **custom assets**. You can use them to compile your own data and make it available through the content system.

**For example:** instead of creating multiple prefabs of the same enemy with different parameters, you can instead create a custom asset that contains its metadata (like name, color, attack damage) and use it in the enemy script to change its behaviour.

TODO: VISUALIZATION

Custom assets can also be used to compile unsupported resources with the rest of the game (e.g. a file from a third-party dialogue library).

## How it works

Stride gives you **full control** over how assets are defined, saves and compiled. Thus, a custom asset typically requires **three scripts:**

* **Run-time definition** - a class containing asset data bundles with the game, available through `Content.Load`
* **Design-time definition** - a class containing asset data saved in project's [asset folder](../../files-and-folders/project-structure.md), used in Game Studio
* **Asset compiler** - a script that's used to convert the design-time asset to its run-time acquivalent
