# GEM

An artistic gemstone effect created with **UV distortion**.

Based on the gemstone effect from [The Unity Shaders Bible](https://jettelly.com/store/the-unity-shaders-bible), with an added **RGB Shift** effect.

![GEM](../../../Imgs/GEM/01.png)

### How It Works

The shader simulates a texture inside the gem by calculating view-dependent offsets in tangent space, producing a faux refraction effect.

```hlsl
// Vertex shader
// The TBN basis is orthonormal, so its transpose equals its inverse
float3 viewDirectionTS = mul(tangentToWorld, viewDirectionWS);
OUT.viewDirectionTS = viewDirectionTS;

// Fragment shader
float3 viewDirTS = normalize(IN.viewDirectionTS);
float2 viewDirOffset = _Offset * viewDirTS.xy;
```

The texture's `r` channel is used as a new UV value: black `0` maps to `(0, 0)`, white `1` maps to `(1, 1)`, and intermediate values lie along the diagonal.

```hlsl
float r1 = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, IN.uv - viewDirOffset).r;
// Adding viewDirOffset here counters the earlier subtraction and strengthens the displacement
float2 uv2 = float2(r1, r1) + viewDirOffset;
```

Using `uv2` as the center, the shader samples with positive, zero, and negative offsets along the view direction to create the RGB Shift effect.

```hlsl
float2 chromaticOffset = _ChromaticOffset * viewDirTS.xy;
half3 masks = half3(
    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2 + chromaticOffset).r,
    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2).r,
    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2 - chromaticOffset).r
);
```

Finally, each RGB channel uses its corresponding mask value to interpolate between `_ColorA` and `_ColorB`.

```hlsl
half3 color = lerp(_ColorA.rgb, _ColorB.rgb, masks);
```

### References
- [The Unity Shaders Bible](https://jettelly.com/store/the-unity-shaders-bible)
