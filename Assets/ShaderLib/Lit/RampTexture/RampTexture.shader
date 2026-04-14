Shader "Custom/RampTexture"
{
    Properties
    {
        _Color("Color", Color) = (1,1,1,1)
        _RampTex("Ramp Tex", 2D) = "white"{}
        _Specular("Specualr", Color) = (1,1,1,1)
        _Gloss("Gloss", Range(8, 256)) = 20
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

            TEXTURE2D(_RampTex);
            SAMPLER(sampler_RampTex);
            
            CBUFFER_START(UnityPerMaterial)
                half4 _Color;
                float4 _RampTex_ST;
                half4 _Specular;
                half _Gloss;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normal: NORMAL;
                float4 texcoord: TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float3 positionWS: TEXCOORD0;
                float3 normalWS: TEXCOORD1;
                float2 uv: TEXCOORD2;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normal.xyz);

                output.positionCS = vertexInputs.positionCS;
                output.positionWS = vertexInputs.positionWS;
                output.normalWS = normalInputs.normalWS;
                output.uv = TRANSFORM_TEX(input.texcoord, _RampTex);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                Light mainLight = GetMainLight();
                
                half3 normalDirWS = normalize(input.normalWS);
                half3 lightDirWS = normalize(mainLight.direction);

                half3 ambient = UNITY_LIGHTMODEL_AMBIENT.xyz;

                half halfLambert = dot(normalDirWS, lightDirWS) * 0.5 + 0.5;
                half3 diffuseColor = SAMPLE_TEXTURE2D(_RampTex, sampler_RampTex, half2(halfLambert, halfLambert)).rgb * _Color.rgb;
                half3 diffuse = mainLight.color.rgb * diffuseColor.rgb;

                half3 viewDirWS = normalize(GetCameraPositionWS() - input.positionWS);
                half3 halfDirWS = normalize(lightDirWS + viewDirWS);
                half3 specular = mainLight.color.rgb * _Specular.rgb * pow(max(0, dot(input.normalWS, halfDirWS)), _Gloss);

                half3 finalColor = ambient + diffuse + specular;
                
                return half4(finalColor, 1);
            }
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
