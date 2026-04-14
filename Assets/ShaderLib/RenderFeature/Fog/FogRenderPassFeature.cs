using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

public class FogRenderPassFeature : ScriptableRendererFeature // 告诉渲染管线，我要加一个新的 Pass，这个 Pass 在渲染流程的哪一步执行？用什么配置参数去执行？
{
    public RenderPassEvent renderPassEvent = RenderPassEvent.AfterRenderingPostProcessing; // 定义要执行的时机
    public Material featureMaterial; // 定义使用的 Pass 的材质

    private FogRenderPass m_ScriptablePass; // 自定义绘制命令的 Pass 脚本，绘制命令的执行者
    private FogRenderFeatureVolum volume; // 自定义适配 URP 内置的 Volume 组件的脚本
    
    // 在初始化的时候调用
    public override void Create()
    {
        // 创建一个 ScriptableRenderPass
        m_ScriptablePass = new FogRenderPass();
        // 将 ScriptableRenderFeature 中的值传递给执行者
        m_ScriptablePass.material = featureMaterial;
        var strack = VolumeManager.instance.stack;
        volume = strack.GetComponent<FogRenderFeatureVolum>();
        m_ScriptablePass.volume = volume;
        m_ScriptablePass.renderPassEvent = renderPassEvent;
    }

    // 每帧调用，用于判断是否将 Pass 添加进流程
    public override void AddRenderPasses(ScriptableRenderer renderer, ref RenderingData renderingData)
    {
        if (volume != null && volume.IsActive()) // 启用判断
        {
            renderer.EnqueuePass(m_ScriptablePass); // 将绘制命令每帧添加进渲染队列
        }
    }

    // 2021 之后新增功能，每帧调用，早于 AddRenderPasses() 一般用不上，给一些特殊的需求提供更早的调用时机
    public override void SetupRenderPasses(ScriptableRenderer renderer, in RenderingData renderingData)
    {
        base.SetupRenderPasses(renderer, renderingData);
    }

    // 2021 之后新增功能当渲染管线销毁这个 Feature 时调用
    protected override void Dispose(bool disposing)
    {
        base.Dispose(disposing);
    }
}
