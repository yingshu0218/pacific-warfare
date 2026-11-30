# 舰船共用外观资产：大和 1945／武藏 1944-10

状态：待验收。此阶段只供应游戏展示外观，不涉及战斗参数或实际装备工程。

- 舰级船壳用 `scenes/ships/yamato_class_archive/shared_outline.gd`：核心船壳、纵向剖面、首部钢面、艉部钢面生成方式共用。舰别保留原有轮廓微调、甲板分区与涂装。上层建筑和固定炮座归舰别配置。
- `assets/naval/weapons/shared_exterior/` 下六个 Godot 场景分别对应 46 厘米三联主炮、15.5 厘米三联副炮、12.7 厘米双联带罩／露天、25 毫米三联带罩／露天。它们是同一套可独立运行、可多次实例化的外观。原点在底座，朝局部 −Z，节点 `Traverse`／`Elevation` 控制展示动作；同资产的两个实例各自拥有动作状态。
- 其他舰只选型号、版本与安装位置，不复制网格脚本或整体缩放去补炮座。炮位底台、平台护栏、炮塔顶附加武装归舰别，仍应按本舰配置单独审核。旧游戏战斗场景、以前的 1944 大和展示和桥旁独立小机枪不在本次迁移范围，现有展示性质的炮位数量也不是完整史实清单。
- 以已检视的两舰美术为基础提炼公版，带罩与露天不是同一网格换大小。大和的主炮顶独立附加件随新共同主体落座。炮身比例属于游戏外观近似，不用于测绘；安装资料不齐的站位没有借另一舰补齐。

在 Godot 4.7.2 下从项目根目录执行 `godot --headless --script tests/model_audit/<name>.gd`：
`test_shared_mount_exteriors`、`test_yamato_1945_visual`、`test_jp_musashi_archive`、
`test_jp_musashi_pose_matrix`、`test_yamato_class_archive_outline`、
`test_archive_gun_rigs`、`test_static_fleet`。
