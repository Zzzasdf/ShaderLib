Shader "Custom/Reflection"
{
    Properties
    {
        _Color ("Color", Color) = (1, 1, 1, 1)
        _ReflectColor("Reflection", Color) = (1, 1, 1, 1)
        _ReflectAmount("Reflect Amount", Range(0, 1)) = 1
        _Cubemap ("Reflection Cubemap", Cube) = "_Skybox"{}
    }
    SubShader
    {
        Pass
        {
            Tags
            {
                "LightMode" = "UniversalForward"
                "Queue" = "Geomary"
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
                half4 _ReflectColor;
                half _ReflectAmount;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normalOS: NORMAL;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float3 positionWS: TEXCOORD0;
                float3 normalWS: TEXCOORD1;
                float3 viewDirWS: TEXCOORD2;
                float4 shadowCoord: TEXCOORD3;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS);

                output.positionCS = vertexInputs.positionCS;
                output.positionWS = vertexInputs.positionWS;
                output.normalWS = normalInputs.normalWS;
                output.viewDirWS = GetCameraPositionWS() - vertexInputs.positionWS;
                output.shadowCoord = GetShadowCoord(vertexInputs);

                return output;
            }

            half4 frag(Varyings input): SV_Target
            {
                Light light = GetMainLight(input.shadowCoord);
            
                half3 normalDirWS = normalize(input.normalWS);
                half3 lightDirWS = normalize(light.direction);
                half3 viewDirWS = normalize(input.viewDirWS);

                half3 ambint = UNITY_LIGHTMODEL_AMBIENT.rgb;

                half3 diffuse = LightingLambert(light.color, lightDirWS, normalDirWS) * _Color.rgb;

                float3 reflectDir = reflect(-viewDirWS, normalDirWS);
                half3 reflection = SAMPLE_TEXTURECUBE(_Cubemap, sampler_Cubemap, reflectDir).rgb * _ReflectColor.rgb;

                half3 finalColor = ambint + lerp(diffuse, reflection, _ReflectAmount) * light.shadowAttenuation;

                return half4(finalColor, 1.0);
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
