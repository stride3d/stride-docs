# Animation retargeting

<span class="badge text-bg-primary">Intermediate</span>
<span class="badge text-bg-success">Designer</span>
<span class="badge text-bg-success">Artist</span>

> [!NOTE]
> This page was written by AI from the source code of Stride, so that this feature of Stride 4.5 has documentation from its release. If something here doesn't match what Game Studio does, please [open an issue](https://github.com/stride3d/stride-docs/issues).

**Retargeting** plays an animation made for one humanoid skeleton on another one, such as a Mixamo clip or a motion capture on your own character. The two skeletons can name their bones differently, stand in a different rest pose (a T-pose or an A-pose), point their bones along other axes, be Z-up or Y-up, and have legs of other lengths.

Without retargeting, an animation drives the nodes of the skeleton that have the same names as the nodes of its file, so it only plays on the skeleton it was made for.

Retargeting happens when the asset compiler builds the animation. The result is an ordinary animation clip of your skeleton, so nothing changes at runtime, and you play it like any other clip.

## How it works

Each skeleton maps its nodes to a standard list of **humanoid bones**: hips, spine, head, arms, legs, and optionally the chest, neck, shoulders, toes, eyes, jaw and fingers. These are the humanoid bones of VRM 1.0.

To retarget an animation, you need two Skeleton assets, each with its humanoid bones:

* the **source skeleton**, the rig the animation was made for;
* the **target skeleton**, the one of your model.

The asset compiler then moves each humanoid bone of the target the way the matching bone of the source moves:

* **Rotations** are measured from a common pose (arms out sideways, legs down, spine up), so a T-pose rig and an A-pose rig give the same motion.
* **The hips** are the only bone that changes position. Their movement is scaled by the ratio of the leg lengths of the two skeletons, so a character with shorter legs takes shorter steps and its hips stay at the height of its legs.
* **Feet** are measured from their rest pose as it is, whatever the angle from the ankle to the toes, since a rest pose stands on flat feet. A foot flat on the ground in the animation is flat on your character too.
* **Other nodes** of the target, which no humanoid bone maps (a tail, a prop, twist bones), play the node of the same name in the animation file, if it has one. Otherwise they keep their rest pose.
* **Root motion** works as for any other animation. See [Root motion](animation-properties.md#root-motion).

## Map the humanoid bones of a skeleton

1. Import the model or the rig, so that its **Skeleton** asset is in your project. See [Import animations](import-animations.md).
2. In the **Asset view**, select the Skeleton asset.
3. In the **Property grid**, next to **Humanoid Bones**, click **Auto-map**.

<img src="media/animation-retargeting-humanoid-bones.webp" width="520" alt="The Property grid of the mannequin skeleton: the Humanoid Bones list with its Auto-map and Clear buttons, where each row shows a humanoid bone and the node it maps, such as Head and CATRigHead.">

**Auto-map** recognizes the bone names of these tools:

* Mixamo
* 3ds Max, with a CAT or Biped rig
* Unreal Engine
* SMPL
* VRM

Auto-map keeps the bones you already mapped, and only adds the ones it finds. It also sets the mapped nodes as preserved: a node that isn't preserved is merged into its parent when the skeleton is built, so it can't be animated. **Clear**, next to **Auto-map**, removes all the humanoid bones of the list, for example to map them again from the start.

Each row of the list shows a humanoid bone, and on its right the node that it maps. Under the list, **Unmapped required bones** lists the bones that the skeleton must map and doesn't, or says **None**. The required bones are the hips, spine and head, and the upper arm, lower arm, hand, upper leg, lower leg and foot of each side.

If your rig uses other names, or Auto-map misses a bone, add the bone to the list yourself: click **+** next to **Humanoid Bones**, expand the new row and choose its humanoid bone in **Bone**, then choose its node in the box on the right of the row, which suggests the nodes of the skeleton. Left and right are the sides of the character, not of the screen. Then make sure the node is checked in the **Nodes** list of the skeleton, so that it's preserved.

> [!TIP]
> The skeleton of the mannequin of the **Animated models** asset pack (`mannequinModel Skeleton`) already maps its humanoid bones, so a Mixamo animation plays on the mannequin without other setup.

## Retarget an animation

1. Map the humanoid bones of both skeletons, as above.
2. Import the animation file. See [Import animations](import-animations.md).
3. In the **Asset view**, select the Animation asset.
4. In the **Property grid**, set **Skeleton** to the skeleton of your model, the one you want to animate.
5. Set **Source Skeleton** to the skeleton the animation was made for.

The **Asset preview** plays the retargeted animation on the **Preview Model**.

<img src="media/animation-retargeting-preview.webp" width="520" alt="The Property grid of a walk animation of the Quaternius Universal Animation Library, with Skeleton set to the mannequin skeleton and Source Skeleton to the skeleton of the Quaternius rig, above the Asset preview, where the mannequin plays the walk.">

The **Pivot Position** and **Scale Import** of the source skeleton apply to the animation file.

To stop retargeting an animation, clear its **Source Skeleton**: the animation then drives the nodes of **Skeleton** by name, as before.

A difference clip, used for [additive animation](additive-animation.md), can't be retargeted: leave its **Source Skeleton** empty.

When either skeleton changes, such as when you map another bone, its animations are built again.

## See also

* [Animation properties](animation-properties.md)
* [Import animations](import-animations.md)
* [Set up animations](set-up-animations.md)
* [Preview animations](preview-animations.md)
