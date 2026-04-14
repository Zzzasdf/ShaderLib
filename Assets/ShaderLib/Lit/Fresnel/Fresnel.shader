Shader "Custom/Fresnel"
{
    Properties
    {
        _Color ("Color", Color) = (1, 1, 1, 1)
        _FresnelScale ("_FresnelScale", Range(0, 1)) = 0.5
        _Cubemap ("_Reflection Cubmap", Cube) = "_Skybox" {}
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
                half _FresnelScale;
                float4 _Cubemap_ST;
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
                float3 reflectionDirWS: TEXCOORD3;
                float4 shadowCoord: TEXCOORD4;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS);

                output.positionCS = vertexInputs.positionCS;
                output.positionWS = vertexInputs.positionWS;
                output.normalWS = normalInputs.normalWS;
                output.viewDirWS = GetWorldSpaceViewDir(vertexInputs.positionWS);
                output.reflectionDirWS = reflect(-output.viewDirWS, normalInputs.normalWS);
                output.shadowCoord = GetShadowCoord(vertexInputs);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half3 normalDirWS = normalize(input.normalWS);
                Light mainLight = GetMainLight(input.shadowCoord);
                half3 lightDirWS = normalize(mainLight.direction);
                half3 viewDirWS = normalize(input.viewDirWS);

                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.rgb;

                half3 reflection = SAMPLE_TEXTURECUBE(_Cubemap, sampler_Cubemap, input.reflectionDirWS).rgb;
                half3 fresnel = _FresnelScale + (1 - _FresnelScale) * pow(1 - dot(viewDirWS, normalDirWS), 5);
                half3 diffuse = LightingLambert(mainLight.color, lightDirWS, normalDirWS).rgb * _Color.rgb;

                half3 finalColor = ambient + lerp(diffuse, reflection, saturate(fresnel)) * mainLight.shadowAttenuation;

                return half4(finalColor, 1);
            }
            
            ENDHLSL
        }
    }
}
