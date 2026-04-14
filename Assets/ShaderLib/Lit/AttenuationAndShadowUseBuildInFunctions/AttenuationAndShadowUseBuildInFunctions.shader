Shader "Custom/AttenuationAndShadowUseBuildInFunctions"
{
    Properties
    {
        _Color("Color", Color) = (1, 1, 1, 1)
        _Specular("Specular", Color) = (1, 1, 1, 1)
        _Gloss("Gloss", Range(8, 256)) = 20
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

            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS
            #pragma multi_compile _ _MAIN_LIGHT_SHADOWS_CASCADE
            #pragma multi_compile _ _SHADOWS_SOFT // 如果需要软阴影

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half4 _Color;
                half4 _Specular;
                half _Gloss;
            CBUFFER_END

            struct Attributes
            {
                float3 positionOS: POSITION;
                float3 normalOS: NORMAL;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float3 positionWS: TEXCOORD0;
                float3 normalWS: TEXCOORD1;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS);

                output.positionCS = vertexInputs.positionCS;
                output.positionWS = vertexInputs.positionWS;
                output.normalWS = normalInputs.normalWS;
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half3 albedo = _Color;
                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.rgb * albedo;

                float3 positionOS = TransformWorldToObject(input.positionWS);
                VertexPositionInputs vertexInputs = GetVertexPositionInputs(positionOS);
                float4 shadowCoord = GetShadowCoord(vertexInputs);
                Light mainLight = GetMainLight(shadowCoord);
                half3 diffuse = LightingLambert(mainLight.color, mainLight.direction, input.normalWS) * mainLight.shadowAttenuation;
                int additionalLightCount = GetAdditionalLightsCount();
                for (int i = 0; i < additionalLightCount; i++)
                {
                    Light light = GetAdditionalLight(i, input.positionWS, shadowCoord);
                    diffuse += LightingLambert(light.color * albedo, light.direction, input.normalWS) * light.shadowAttenuation;
                }

                half3 viewDirWS = GetCameraPositionWS() - input.positionWS;
                half3 specular = LightingSpecular(mainLight.color, mainLight.direction, input.normalWS, viewDirWS, _Specular, _Gloss);

                
                half3 finalColor = ambient + diffuse + specular;

                return half4(finalColor, 1);
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
