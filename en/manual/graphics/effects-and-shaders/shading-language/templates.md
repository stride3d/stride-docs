# Templates

Shader templating is available in SDSL. Unlike many templating systems, sdsl requires strong typed templates. The available types are:

- value types from HLSL (float, int, float2, float3, float4)
- semantics (used to replace semantics on variables)
- link types (used to replace link annotations)

Textures and samplers can't be template parameters: the compiler reports error SDSL0118. Declare them as members of the shader instead. To choose the texture when the shader is used, take a link type parameter and inherit `DynamicTexture`, as `ComputeColorTextureSampler` does.

An instantiated shader behaves the same way as any other shader. The value template parameters are accessible like any other variable. However, it's impossible to modify their value; attempting to do so results in a compilation error. If a template variable is incorrectly used (eg using a value as a semantic), it should result in a compilation error. However, the behavior is officially unknown.

**Code:** Templating

```cs
shader TemplateShader<float speed, Semantic mySemantic, LinkType myLink> : Texturing
{
    [Color]
    [Link("myLink")]
    float4 myColor;
 
    stream float2 texcoord : mySemantic;
 
    float4 GetValue()
    {
        return speed * myColor * Texture0.Sample(Sampler0, streams.texcoord);
    }
};
 
// To instantiate the shader, use:
TemplateShader<1.0f, TEXCOORD0, MyColorLink>
```

## See also

* [Effect language](../effect-language.md)
* [Shading language index](index.md)
    - [Shader classes, mixins, and inheritance](shader-classes-mixins-and-inheritance.md)
    - [Composition](composition.md)
    - [Shader stage input/output automatic management](automatic-shader-stage-input-output.md)
