Shader "Custom/DiffuseVertexLevel"
{
    Properties
    {
        _Diffuse ("Diffuse", color) = (1.0, 1.0, 1.0, 1.0)
    }
    SubShader
    {
        Pass
        {
            Tags
            {
                "LightMode" = "UniversalForward"
            }
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"

            CBUFFER_START(UnityPerMaterial)
                half4 _Diffuse;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normal: NORMAL;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                half3 color: COLOR;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normal);
                output.positionCS = vertexInputs.positionCS;
                
                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.xyz;
                float3 normalWS = normalInputs.normalWS;
                Light mainLight = GetMainLight();
                half3 lightWSDir = mainLight.direction;
                half3 diffuse = mainLight.color.rgb * _Diffuse.rgb * saturate(dot(normalWS, lightWSDir));

                output.color = ambient + diffuse;
                
                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                return half4(input.color, 1.0);
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
