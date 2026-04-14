Shader "Custom/GrassRefraction"
{
    Properties
    {
        _MainTex ("Main Tex", 2D) = "white" {}
        _BumpMap ("Normal Map", 2D) = "bump" {}
        _Cubemap ("Environment Cubemap", Cube) = "_Skybox"{}
        _Distortion ("Distortion", Range(0, 100)) = 10
        _RefractAmount ("Refract Amount", Range(0, 1)) = 1.0
    }
    SubShader
    {
        Tags
        {
            "Queue" = "Transparent"
            "RenderType" = "Opaque"
        }
        GrabPass
        {
            "_RefractionTex"
        }
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"
            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Lighting.hlsl"
            
            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_BumpMap);
            SAMPLER(sampler_BumpMap);
            TEXTURECUBE(_Cubemap);
            SAMPLER(sampler_Cubemap);

            TEXTURE2D(_RefractionTex);
            SAMPLER(sampler_RefractionTex);
            
            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _BumpMap_ST;
                half _Distortion;
                half _RefractAmount;
                float4 _RefractionTex_TexelSize;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normalOS: NORMAL;
                float4 tangentOS: TANGENT;
                float4 texcoord: TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float4 positionScreen: TEXCOORD0;
                float4 uv: TEXCOORD1;
                float4 TtoW0: TEXCOORD2;
                float4 TtoW1: TEXCOORD3;
                float4 TtoW2: TEXCOORD4;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                VertexNormalInputs normalInputs = GetVertexNormalInputs(input.normalOS, input.tangentOS);

                output.positionCS = vertexInputs.positionCS;
                output.positionScreen = ComputeScreenPos(output.positionCS);

                output.uv.xy = TRANSFORM_TEX(input.texcoord, _MainTex);
                output.uv.zw = TRANSFORM_TEX(input.texcoord, _BumpMap);

                output.TtoW0 = float4(normalInputs.tangentWS.x, normalInputs.bitangentWS.x, normalInputs.normalWS.x, vertexInputs.positionWS.x);
                output.TtoW1 = float4(normalInputs.tangentWS.y, normalInputs.bitangentWS.y, normalInputs.normalWS.y, vertexInputs.positionWS.y);
                output.TtoW2 = float4(normalInputs.tangentWS.z, normalInputs.bitangentWS.z, normalInputs.normalWS.z, vertexInputs.positionWS.z);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                float3 positionWS = float3(input.TtoW0.w, input.TtoW1.w, input.TtoW2.w);
                half3 viewDirWS = normalize(GetCameraPositionWS() - positionWS);

                half3 bump = UnpackNormal(SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, input.uv.zw));

                float2 offset = bump.xy * _Distortion + _RefractionTex_TexelSize.xy;
                input.positionScreen.xy = offset + input.positionScreen.xy;
                half3 refrCol = SAMPLE_TEXTURE2D(_RefractionTex, sampler_RefractionTex, input.positionScreen.xy/input.positionScreen.w).rgb;

                bump = normalize(half3(dot(input.TtoW0.xyz, bump), dot(input.TtoW1.xyz, bump), dot(input.TtoW2.xyz, bump)));
                half3 refliDir = reflect(-viewDirWS, bump);
                half4 texColor = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv.xy);
                half3 refCol = SAMPLE_TEXTURECUBE(_Cubemap, sampler_Cubemap, refliDir).rgb * texColor.rgb;

                half3 finalColor = refCol * (1 - _RefractAmount) + refrCol * _RefractAmount;

                return half4(finalColor, 1);
            }
            
            ENDHLSL
        }
    }
    FallBack "Universal Render Pipeline/Lit"
}
