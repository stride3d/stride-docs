---
title: Custom Assets — Templates
---
# Templates

> [!NOTE]
> This page only talks about creating templates for assets.

In order for your asset to become available in the **➕ Add asset** menu, you will have to create a **template** for it.

Templates are special files written in yaml containing metadata for an item in the **➕ Add asset** menu. A single asset type can have multiple templates (e.g. **Color texture** and **Normal map texture**).

## Create a template

1. Create an empty text file with the `.sdtpl` extension. We recommend placing it in the `Templates/` directory of your package.

    TODO: Visualization

3. Paste the following contents into the `.sdtpl` file.

    ```yaml
    !TemplateAssetFactory
    Id: # Your GUID here
    AssetTypeName: # Name of the design-time definition class
    Name: # Name of the template in the Add asset menu
    Scope: Asset # Do not change
    Description: # A short description that will show up under the template name
    Group: # A group/category under which the asset should show up in the Add asset menu
    DefaultOutputName: # Default name of the asset file
    ```

    For more information about what each property means, see [Template properties](#template-properties).

4. Generate a new GUID and paste it in the `Id` property.

    TODO: ADD A JAVASCRIPT GENERATOR HERE

5. Populate other properties with your own data.

## Template properties

| Property | Description |
| :-- | :-- |
| `Id` | A unique GUID identifier for the template. |
| `AssetType` | Class of the design-time definition which this template should create. |
| `Name` | Name of the asset template that will show up in Game Studio (see graphic below). |
| `Scope` | Determines where the asset should show up. For custom assets, that would be `Asset`. |
| `Description` | Small description of the item displayed under its name (see graphic below). |
| `Group` | The group to which this item belongs (see graphic below). |
| `Order` | Used for ordering items. Templates with higher value will show up sooner in the **Add asset** menu. |
| `Icon` | Path to the icon graphic. It's recommended to keep it relative |
| `DefaultOutputName` | The default name of an asset file. |
| `FactoryTypeName` | An optional name of a custom factory class the template should use for creating the asset (see [Custom factories](#custom-factories)). |
| `DerivedFrom` | An optional URL of an asset that the newly created one will derive from (will be its [archetype](../archetypes.md)). |
| `Prompts` | A list of prompts that should be displayed to the user before creating the asset (e.g. select a different asset that will be used). |

## Adding an icon

If your want your asset template to not use the default icon template, you can add it to your template:

1. Create a new folder in `Templates/.sdtpl` in your package. This is where you can put resources used by templates, such as images.

    TODO: VISUALIZATION

2. Add your icon to the `.sdtpl` folder. We recommend using `.png` images with a `96x96` resolution.

3. Modify your `.sdtpl` template and add an `Icon` property with a relative path to your icon.

    ```yaml
    !TemplateAssetFactory
    Id: C8F3326C-F322-435E-935D-7072CD67E38F
    AssetTypeName: ExampleAsset
    Name: Example
    Scope: Asset
    Description: An example
    Group: Examples
    DefaultOutputName: NewExampleAsset
    # The icon property:
    Icon: ./.sdtpl/MyIcon.png
    ```

After reloading Game Studio, you should be able to see your template with the icon:

TODO: IMAGE

## Custom factories

Templates can specify an optional asset factory, which will be used to create a new instance of your class. This can be used to have multiple templates for the same asset, with each creating a new instance with different default parameters.

An example of this would be the `Texture` asset, which has multiple templates that each set it up differently.

TODO: IMAGE

You can create your own factory by creating a new class that inherits from `AssetFactory<T>` and overrides the `New` method:

```csharp
public class CommonEnemyFactory : AssetFactory<EnemyAsset>
{
    public override EnemyAsset New()
    {
        new EnemyAsset()
        {
            Health = 10
            AttackSpeed = 10
        };
    }
}

public class BossEnemyFactory : AssetFactory<EnemyAsset>
{
    public override EnemyAsset New()
    {
        new EnemyAsset()
        {
            Health = 100
            AttackSpeed = 20
            HasPhases = true,
            DisplayHealthOnScreenTop = true,
        };
    }
}
```
