Shader "Custom/Water"
{
    Properties
    {
        _MainTex ("Main Tex", 2D) = "white" {}
        _Color ("Color", Color) = (1, 1, 1, 1)
        _Magnitude ("Magnitude", Float) = 1.0
        _Frequency ("Frequency", Float) = 1.0
        _InvWaveLength ("InvWaveLength", Float) = 10
        _Speed ("Speed", Float) = 0.5
    }
    SubShader
    {
        Pass
        {
            Tags
            {
                "LightMode" = "UniversalForward"
                "Queue" = "Transparent"
                "IgnorProjector" = "True"
                "RenderType" = "Transparent"
                "DisableBatching" = "True"
            }
            ZWrite Off
            Blend SrcAlpha OneMinusSrcAlpha
            Cull Off
            
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            TEXTURE2D(_MainTex);
            SAMPLER(sampler_MainTex);

            CBUFFER_START(UnityPerMaterial)
                float4 _MainTex_ST;
                half4 _Color;
                float _Magnitude;
                float _Frequency;
                float _InvWaveLength;
                float _Speed;
            CBUFFER_END

            struct Attributes
            {
                float4 positionOS: POSITION;
                float4 texcoord: TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                float2 uv: TEXCOORD0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                float4 offset;
				offset.yzw = float3(0.0, 0.0, 0.0);
				offset.x = sin(_Frequency * _Time.y + input.positionOS.x * _InvWaveLength + input.positionOS.y * _InvWaveLength + input.positionOS.z * _InvWaveLength) * _Magnitude;
				output.positionCS = TransformObjectToHClip(input.positionOS + offset);

                output.uv = TRANSFORM_TEX(input.texcoord, _MainTex);
                output.uv += float2(0, _Time.y * _Speed);

                return output;
            }

            half4 frag(Varyings input) : SV_Target
            {
                half4 c = SAMPLE_TEXTURE2D(_MainTex, sampler_MainTex, input.uv);
                c.rgb *= _Color.rgb;

                return c;
            }
            ENDHLSL
        }
    }
    Fallback "Hidden/TerrainEngine/Details/UniversalPipeline/Vertexlit"
}
