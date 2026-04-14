Shader "Custom/FalseColor"
{
    SubShader
    {
        Pass
        {
            HLSLPROGRAM
            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS: POSITION;
                float3 normal: NORMAL;
                float4 tangent: TANGENT;
                float4 uv0: TEXCOORD0;
                float4 uv1: TEXCOORD1;
            };

            struct Varyings
            {
                float4 positionCS: SV_POSITION;
                half4 color: COLOR0;
            };

            Varyings vert(Attributes input)
            {
                Varyings output;

                VertexPositionInputs vertexInputs = GetVertexPositionInputs(input.positionOS.xyz);
                output.positionCS = vertexInputs.positionCS;

                // 可视化法线方向
                output.color = half4(input.normal * 0.5 + half3(0.5, 0.5, 0.5), 1.0);

                // 可视化切线方向
                output.color = half4(input.tangent.xyz * 0.5 + half3(0.5, 0.5, 0.5f), 1.0);

                // 可视化副切线
                float3 binormal = cross(input.normal, input.tangent.xyz) * input.tangent.w;
                output.color = half4(binormal * 0.5 + half3(0.5, 0.5, 0.5), 1.0);

                // 可视化第一组纹理坐标
                output.color = half4(input.uv0.xy, 0.0, 1.0);

                // 可视化第一组纹理坐标
                output.color = half4(input.uv1.xy, 0.0, 1.0);

                // 可视化第一组纹理坐标的小数部分
                output.color = frac(input.uv0);
                if(any(saturate(input.uv0) - input.uv0))
                {
                    output.color.b = 0.5;
                }
                output.color.a = 1.0;

                // 可视化第二组纹理坐标的小数部分
                output.color = frac(input.uv1);
                if(any(saturate(input.uv1) - input.uv1))
                {
                    output.color.b = 0.5;
                }
                output.color.a = 1.0;

                // 可视化顶点颜色
                // output.color = input.color;
                
                return output;
            }

            half4 frag(Varyings input): SV_Target
            {
                return input.color;
            }
            
            ENDHLSL
        }
    }
}
