# GEM

藝術化的 UV distortion 實現的寶石。

參考 [The Unity Shaders Bible](https://jettelly.com/store/the-unity-shaders-bible) 實現的寶石效果。加入了 **RGB Shift** 效果。

### 說明

```hlsl
// 模擬貼圖在 GEM 的內部:
//  在 Tangent Space 下計算偏移量，得到仿折射的效果
float3 viewDirectionTS = mul(tangentToWorld, viewDirectionWS);  // 因為tangentToWorld 是正交矩陣，轉置 = 逆矩陣
float2 viewDirOffset = _Offset * viewDirectionTS.xy;
```

貼圖的 `r` 作為新的 `uv` 值: 偏白和偏黑在兩端，可以得到錯位效果
```cpp
float r1 = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, IN.uv - viewDirOffset).r;
```

以 `chromaticOffset` 值偏移，分別獲取 `uv2` 位置下的取樣灰諧值，形成 RGB Shift 效果。
```cpp
// + viewDirOffset 可以與 - viewDirOffset 相呼應，使錯位效果更強
float2 uv2 = float2(r1, r1) + viewDirOffset;
half3 masks = half3 (
    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2 + chromaticOffset).r,
    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2).r,
    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2 - chromaticOffset).r
);
```

最後獲取線性插值的最終顏色
```cpp
half3 color = lerp(_ColorA.rgb, _ColorB.rgb, masks);
```

### References
- [The Unity Shaders Bible](https://jettelly.com/store/the-unity-shaders-bible)