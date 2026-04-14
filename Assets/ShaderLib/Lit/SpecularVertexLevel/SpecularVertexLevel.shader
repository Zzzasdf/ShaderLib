Shader "Custom/SpecularVertexLevel"
{
    Properties
    {
        _Diffuse("Diffuse", Color) = (1.0, 1.0, 1.0, 1.0)
        _Specular("Specular", Color) = (1.0, 1.0, 1.0, 1.0)
        _Gloss("Gloss", Range(8.0, 256.0)) = 20
    }
    SubShader
    {
        Tags 
        { 
            "RenderType" = "UniversalForward" 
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
                float4 positionCS: POSITION;
                float3 color: TEXCOORD0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normal.xyz);
                
                output.positionCS = vertexInputs.positionCS;

                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.xyz;
                float3 normalWS = normalInputs.normalWS;
                Light mainLight = GetMainLight();
                half3 lightDirWS = mainLight.direction;
                half3 diffuse = mainLight.color.rgb * _Diffuse.rgb * saturate(dot(normalWS, lightDirWS));
                half3 reflectDir = normalize(reflect(-lightDirWS, normalWS));
                float3 viewDir = normalize(_WorldSpaceCameraPos.xyz -  vertexInputs.positionWS.xyz);
                half3 specular = mainLight.color.rgb * _Specular.rgb * pow(saturate(dot(reflectDir, viewDir)), _Gloss);
                
                output.color = ambient + diffuse + specular;
                
                return output;
            }

            half4 frag(Varyings input): SV_Target
            {
                return half4(input.color.xyz, 1);
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
