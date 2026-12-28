# Heightfields

<span class="badge text-bg-primary">Beginner</span>
<span class="badge text-bg-success">Designer</span>
<span class="badge text-bg-secondary">WIP</span>

> [!TEMP]
> This page is a temporary placeholder and will be expanded into more detailed sub-pages in the near future. For updates, see [#615](https://github.com/stride3d/stride-docs/issues/615).

**Heightfields** are a way of creating 3D geometry from an image that defines the height of each segment.

Heightfields are often used for **large-scale natural terrain** (fields, mountains, etc).

![](media/heightfield-in-game.webp)

[!INCLUDE [heightfields-bepu-notice](../../includes/heightfields/bepu-notice.md)]

## Setup

Heightfields are included with **Bepu physics**, but you can also add them separately if you don't need them to have a collision.

For instructions on how to add the heightfields or Bepu packages, see [Dependencies](../files-and-folders/project-packages/dependencies.md).

## Create a heightfield

To create a heightfield, you will need the following assets:

* A heightfield
* A normal map
* A material containing heightfield data
* (Optional) A height texture if you don't want to use procedural noise

Here's a step-by-step instructions on how to create them:

1. Create a new heightfield asset. Change the **Layer** property to assign your texture.

    > [!TIP]
    > We recommend changing the **Type** property of textures used in heightfields to **Grayscale**

2. Create a new **Normal from height** asset and assign your heightfield to it.

3. Create a new material and modify the following geometry attributes:

    * Set **Tesselation** to **Flat Tesseltation**
    * Set **Displacement** to **Heightfield Displacement Feature** and assign your heightfield to it
    * Set **Surface** to **Normal map** and assign your **Normal from height** asset

### Runevision terrain

Runevision terrain allows you to create a realistic terrain by blending multiple materials (e.g. dirt and grass).

It tries to imitate real-life terrain by mimicking how erosion typically behaves (steeper parts of terrain have less grass than gradual fields).

The runevision terrain asset acts like a mask. You can use it along with [material layers](../graphics/materials/material-layers.md) to combine multiple materials into the one used by the [`HeightfieldModelComponent`](xref:Stride.Heightfield.HeightfieldModelComponent).

![](media/property-grid-terrain-material-with-layers-using-runevision.webp)

> [!NOTE]
> When using runevision terrain, you'll have to assign it in the heightfield asset as well.

## Using a heightfield

Heightfields are rendered using [`HeightfieldModelComponent`](xref:Stride.Heightfield.HeightfieldModelComponent). You can assign the material of your heightfield to it in order to display terrain in-game.

## Adding collision to a heightfield

Bepu has built-in support for heightfields. Adding collisions to them takes only a few clicks.

1. Add [`StaticComponent`](xref:Stride.BepuPhysics.StaticComponent) to the [`HeightfieldModelComponent`](xref:Stride.Heightfield.HeightfieldModelComponent) entity.

2. Click the expand arrow on the right side of the **Collider** property and select **HeightfieldCollider**.

3. Assign your heightfield in the **Source** property.

## Limitations

* **You can't edit heightfields with brushes** - unlike other engines, the terrain is formed from premade textures and cannot be edited by drawing on the viewport. You can however use external drawing software to edit textures used by heightfields.
* **Culling is too aggressive** - you might sometimes see missing vertices at the edge of the screen when viewing heightfields at certain angles. For more information see [#3936](https://github.com/stride3d/stride/issues/3936).
