Shader "Custom/Refraction"
{
    Properties
    {
        _Color ("Color", Color) = (1, 1, 1, 1)
        _RefractColor ("Refraction Color", Color) = (1, 1, 1, 1)
        _RefractAmount ("RefractAmount", Range(0, 1)) = 1
        _RefractRatio ("Refraction Ratio", Range(0.1, 1)) = 0.5
        _Cubemap ("Refraction Cubemap", Cube) = "_Skybox" {}
    }
    SubShader
    {
        Pass
        {
            Name "Forward"
            Tags
            {
                "LightMode" = "UniversalForward"
            }
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            TEXTURECUBE(_Cubemap);
            SAMPLER(sampler_Cubemap);

            CBUFFER_START(UnityPerMaterial)
                half4 _Color;
                half4 _RefractColor;
                half _RefractAmount;
                half _RefractRatio;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS : POSITION;
                float3 normal: NORMAL;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float3 positionWS: TEXCOORD0;
                float3 normalWS: TEXCOORD1;
                float3 refractDirWS: TEXCOORD2;
                float4 shadowCoord: TEXCOORD3;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normal);
                
                output.positionCS = vertexInputs.positionCS;
                output.positionWS = vertexInputs.positionWS;
                output.normalWS = normalInputs.normalWS;
                float3 viewDirWS = GetWorldSpaceNormalizeViewDir(vertexInputs.positionWS);
                output.refractDirWS = refract(-normalize(viewDirWS), normalize(output.normalWS), _RefractRatio);
                output.shadowCoord = GetShadowCoord(vertexInputs);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half3 normalDirWS = normalize(input.normalWS);
                Light mainLight = GetMainLight(input.shadowCoord);
                half3 lightDirWS = normalize(mainLight.direction);

                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.rgb;

                half3 diffuse = LightingLambert(mainLight.color, lightDirWS, normalDirWS);

                half3 refraction = SAMPLE_TEXTURECUBE(_Cubemap, sampler_Cubemap, input.refractDirWS).rgb * _RefractColor.rgb;

                half3 finalColor = ambient + lerp(diffuse, refraction, _RefractAmount) * mainLight.shadowAttenuation;

                return half4(finalColor, 1);
            }
            ENDHLSL
        }
    }
    Fallback "Universal Render Pipeline/Lit"
}
