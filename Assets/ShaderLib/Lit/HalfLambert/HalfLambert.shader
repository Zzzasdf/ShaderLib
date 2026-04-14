Shader "Custom/HalfLambert"
{
    Properties
    {
        _Diffuse("Diffuse", Color) = (1.0, 1.0, 1.0, 1.0)
    }
    SubShader
    {
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half3 _Diffuse;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normal: NORMAL;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float3 normalWS: TEXCOORD0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normal);
                
                output.positionCS = vertexInputs.positionCS;
                output.normalWS = normalInputs.normalWS;
                
                return output;
            }

            half4 frag(Varyings input): SV_Target
            {
                float3 ambient = UNITY_LIGHTMODEL_AMBIENT.xyz;

                float3 normalWS = normalize(input.normalWS);
                Light mainLigt = GetMainLight();
                half3 lightDirWS = mainLigt.direction;
                half3 halfLambert = dot(normalWS, lightDirWS) * 0.5 + 0.5;
                half3 diffuse = mainLigt.color.xyz * _Diffuse * halfLambert;

                float3 finalColor = diffuse + ambient;
                
                return half4(finalColor, 1);
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
