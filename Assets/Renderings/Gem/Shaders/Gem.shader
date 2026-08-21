Shader "zero/Gem"
{
    Properties
    {
        [MainTexture] _BaseMap("Base Map", 2D) = "white" {}
        
        _Offset("Offset", Range(0, 1)) = 0.5
        _ColorA("Color A", Color) = (0, 0, 0, 1)
        _ColorB("Color B", Color) = (1, 1, 1, 1)
        _ChromaticOffset("Chromatic Offset", Range(0, 0.2)) = 0.02
    }

    SubShader
    {
        Tags { 
            "RenderType" = "Opaque" 
            "RenderPipeline" = "UniversalPipeline"
            "Queue" = "Geometry"
        }

        Pass
        {
            Tags {
                "LightMode" = "UniversalForward"
            }
            
            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
                float3 normalOS : NORMAL;
                float4 tangentOS : TANGENT;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float2 uv : TEXCOORD0;
                float3 viewDirectionTS : TEXCOORD1;
            };

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            CBUFFER_START(UnityPerMaterial)
                float4 _BaseMap_ST;
                float _Offset;
                float4 _ColorA;
                float4 _ColorB;
                float _ChromaticOffset;
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                // float3 normalWS = TransformObjectToWorldNormal(IN.normalOS);
                // float3 tangentWS = TransformObjectToWorldDir(IN.tangentOS.xyz);
                // float3 bitangentWS = cross(normalWS, tangentWS) * IN.tangentOS.w;

                // Using Unity built-in function to get TBN
                VertexNormalInputs normalInputs = GetVertexNormalInputs(IN.normalOS, IN.tangentOS);

                float3 positionWS = TransformObjectToWorld(IN.positionOS.xyz);
                float3 viewDirectionWS = GetWorldSpaceViewDir(positionWS);
                // [T.x T.y T.z]
                // [B.x B.y B.z]
                // [N.x N.y N.z]
                float3x3 tangentToWorld = float3x3(normalInputs.tangentWS, normalInputs.bitangentWS, normalInputs.normalWS);
                float3 viewDirectionTS = mul(tangentToWorld, viewDirectionWS);     // Transform view direction from world space to tangent space

                Varyings OUT;
                OUT.positionHCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.uv = TRANSFORM_TEX(IN.uv, _BaseMap);
                OUT.viewDirectionTS = viewDirectionTS;
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                float3 viewDirTS = normalize(IN.viewDirectionTS);
                float2 chromaticOffset = _ChromaticOffset * viewDirTS.xy;
                float2 viewDirOffset = _Offset * viewDirTS.xy;
                float r1 = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, IN.uv - viewDirOffset).r;
                float2 uv2 = float2(r1, r1) + viewDirOffset;
                
                // RGB shift effect
                half3 masks = half3(
                    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2 + chromaticOffset).r,
                    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2).r,
                    SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, uv2 - chromaticOffset).r
                );
                half3 color = lerp(_ColorA.rgb, _ColorB.rgb, masks);

                return half4(color, 1);
            }
            ENDHLSL
        }
    }
}
