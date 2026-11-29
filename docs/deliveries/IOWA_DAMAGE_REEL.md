# 衣阿华号 · 上层毁伤动画检视

这是由 Godot 渲染的预设演示，不是实战回放或真实军舰耐损模型。它不加载对战或弹道系统，不创建发射物，也不修改作战数值。全部效果来自预设的演出时间线。

镜头展示九个独立实例：一号主炮塔、左舷副炮、轻防空炮位、前舰桥、前雷达桅、前烟囱、后部上层塔楼、舰艉吊机、右舷飞机弹射架。它验证外观分件，不代表舰上每一座设备都已经接入战斗伤害。

无窗口校验（需先完成 Godot 项目导入）：

```sh
godot --headless --path . --audio-driver Dummy --script tools/iowa_damage_preview.gd -- check
```

录制原始帧（桌面 Godot，Compatibility 渲染器）：

```sh
godot --path . --resolution 1152x720 --rendering-method gl_compatibility --audio-driver Dummy --script tools/iowa_damage_preview.gd
```

帧和部件校验记录输出到 `.local/iowa-damage/`。校验检查九个部件均替换了自身的几何体，替换没有移动部件父节点，舰体及未编辑的相邻网格不变。影片配音、字幕与剪辑不属于该脚本。
