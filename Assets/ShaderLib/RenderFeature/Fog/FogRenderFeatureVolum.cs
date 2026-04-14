using System;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

[Serializable, VolumeComponentMenu("CustomPostProcessing/Fog")]
public class FogRenderFeatureVolum : VolumeComponent, IPostProcessComponent
{
    public BoolParameter enable = new BoolParameter(false);
    public ColorParameter FogColor = new ColorParameter(Color.white, true);
    public ClampedFloatParameter FogDemsity = new ClampedFloatParameter(0.1f, 0.1f, 5.0f);
    
    public bool IsActive() // 处理 Volume 面板的后处理开关
    {
        return enable.value;
    }

    // 轻量级后处理返回 True，这个效果会被融合到 Lighting Pass 中，避免一次额外的 Render Pass
    // 如果你的效果需要访问：深度图 法线图 访问多级 Mip 贴图 依赖前后帧数据 或者你做了多次 Pass 的 Fullscreen Blit 返回 false
    public bool IsTileCompatible() // 是否做 Tile-based GPU 优化，Tile-base GPU 在 Forward Pass 内渲染是，深度图、前一帧缓冲、多级 Mip 等数量还没被玩真生成
    {
        return false;
    }
}
