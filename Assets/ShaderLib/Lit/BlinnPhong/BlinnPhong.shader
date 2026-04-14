Shader "Custom/BlinnPhong"
{
    Properties
    {
        _Diffuse("Diffuse", Color) = (1.0, 1.0, 1.0, 1.0)
        _Specular("Specular", Color) = (1.0, 1.0, 1.0, 1.0)
        _Gloss("Gloss", Range(8, 256)) = 20
    }
    SubShader
    {
        Tags
        {
            "LightMode" = "UniversalForward"
        }
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            CBUFFER_START(UnityPerMaterial)
                half4 _Diffuse;
                half4 _Specular;
                half _Gloss;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normal: NORMAL;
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

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normal.xyz);

                output.positionCS = vertexInputs.positionCS;
                output.positionWS = vertexInputs.positionWS;
                output.normalWS = normalInputs.normalWS;

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                // 环境光
                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.xyz;
                // 漫反射
                Light mainLight = GetMainLight();
                float3 normalDirWS = normalize(input.normalWS);
                float3 lightDirWS = normalize(mainLight.direction);
                half3 diffuse = mainLight.color.rgb * _Diffuse.rgb * dot(normalDirWS, lightDirWS);
                // 镜面反射
                half3 viewDir = normalize(_WorldSpaceCameraPos.xyz - input.positionWS.xyz);
                half3 halfDir = normalize(lightDirWS + viewDir);
                half3 specular = mainLight.color.rgb * _Specular.rgb * pow(max(0, dot(normalDirWS, halfDir)), _Gloss);
                
                half3 finalColor = ambient + diffuse + specular;

                return half4(finalColor, 1);
                
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
