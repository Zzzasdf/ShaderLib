Shader "Custom/ScrollingBackground"
{
    Properties
    {
        _MainTex ("Main Tex", 2D) = "white" {}
        _DetailTex ("2nd Layer", 2D) = "white" {}
        _ScrollX ("Base layer Scroll Speed", Float) = 1.0
        _Scroll2X ("2nd Layer Scroll Speed", Float) = 1.0
        _Multiplier ("Layer Multiplier", Float) = 1
    }
    SubShader
    {
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);
            TEXTURE2D(_DetailTex);
            SAMPLER(sampler_DetailTex);

            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                float4 _DetailTex_ST;
                float _ScrollX;
                float _Scroll2X;
                float _Multiplier;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float4 texcoord: TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float4 uv: TEXCOORD0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);

                output.positionCS = vertexInputs.positionCS;
                output.uv.xy = TRANSFORM_TEX(input.texcoord, _MainTex) + frac(float2(_ScrollX, 0.0) * _Time.x);
                output.uv.zw = TRANSFORM_TEX(input.texcoord, _DetailTex) + frac(float2(_Scroll2X, 0.0) * _Time.x);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half4 firstLayer = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv.xy);
                half4 secondLayer = SAMPLE_TEXTURE2D(_DetailTex, sampler_DetailTex, input.uv.zw);

                half4 c = lerp(firstLayer, secondLayer, secondLayer.a);
                c.rgb *= _Multiplier;
                return c;
            }

            
            ENDHLSL
        }
    }
    FallBack "Diffuse"
}
