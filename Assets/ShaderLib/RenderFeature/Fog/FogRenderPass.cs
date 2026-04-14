using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

public class FogRenderPass : ScriptableRenderPass // 真正执行绘制命令的自定义 Pass 脚本
{
    private const string ProfilerTag = "FogPostRenderPass"; // 定义一个名字标签
    private RTHandle _cameraColorTgt; // RTHandle 是 2021 之后封装的一个高级的 RenderTexture 管理类
    private int shaderID = Shader.PropertyToID("_TempRT"); // 定义用于申请临时 RT 的 ID
    public Material material;
    public FogRenderFeatureVolum volume;

    // Pass 开始执行前调用，提前设置当前 Pass 要用的信息
    public override void Configure(CommandBuffer cmd, RenderTextureDescriptor cameraTextureDescriptor)
    {
        ConfigureInput(ScriptableRenderPassInput.Depth);
    }

    // 每帧 渲染相机前调用
    public override void OnCameraSetup(CommandBuffer cmd, ref RenderingData renderingData)
    {
        if (material == null) return;
        material.SetColor("_FogColor", volume.FogColor.value);
        material.SetFloat("_FogDensity", volume.FogDemsity.value);
    }

    // 具体渲染逻辑代码
    public override void Execute(ScriptableRenderContext context, ref RenderingData renderingData)
    {
        if (material == null) return;

        CommandBuffer cmd = CommandBufferPool.Get(ProfilerTag); // 定义 pass 的名字，该名字会在 FrameDebug 的窗口显示相应的 pass
        
        // 用于临时申请 GPU 的渲染纹理（RenderTexture）的方法
        cmd.GetTemporaryRT(shaderID, Camera.main.pixelWidth, Camera.main.pixelHeight, 0, FilterMode.Bilinear, RenderTextureFormat.Default); // 后续可以根据 shaderID 获取此临时 RT 的引用

        _cameraColorTgt = renderingData.cameraData.renderer.cameraColorTargetHandle; // 获取相机当前的 RT
        
        cmd.Blit(_cameraColorTgt.nameID, shaderID, material); // 将相机获取到的 RT 图，通过 material 材质的计算，输出到临时 RT (Blit 方法里面通过 ID 获取 RT 的引用)
        cmd.Blit(shaderID, _cameraColorTgt.nameID); // 将上一步的 RT 重置写回相机
        
        context.ExecuteCommandBuffer(cmd); // 将 CommonBuffer 录制的所有渲染梦灵提交给 GPU 执行
        
    }
    
    // 释放资源
    public override void OnCameraCleanup(CommandBuffer cmd)
    {
        cmd.ReleaseTemporaryRT(shaderID);
        cmd.Clear();
    }
}
