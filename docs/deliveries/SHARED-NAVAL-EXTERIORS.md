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

## 补充武装与史料边界

补充场景：九六式 25 毫米露天单装、九三式 13.2 毫米露天双联、九六式 25 毫米三联增设棱角罩。现有三联带罩场景改为独立圆罩造型。另含九六式 25 毫米露天双联的**研究候选**，不计入两舰确定装舰配置。总计十个独立外观场景，其中九种来自本轮两舰已识别的炮件类型/罩型，另一个为候选。

| 已识别外观 | 来源及使用限制 |
| --- | --- |
| 46 厘米三联主炮、15.5 厘米三联副炮 | [NHHC NH 63433](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-63000/NH-63433.html)，两座轴向炮塔轮廓对照；[Fujimi 装备品5](https://www.fujimimokei.com/item/items/4968728020419/sp/) 为副炮外壳和台阶参考，不视为测绘。 |
| 12.7 厘米双联高角炮，有罩／露天 | [NHHC NH 73091](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-73000/NH-73091.html) 武藏早期实舰局部，[大和 1945 中部照片](https://commons.wikimedia.org/wiki/File:Yamato1944.jpg) 与 Fujimi 前后期配件对照；前者不能证实武藏 1944 年 10 月所有小炮位。 |
| 九六式三联露天／圆罩／增设棱角罩 | [Pit-Road G47](https://pit-road.jp/?p=3867) 作露天辨型；Fujimi 装备品5 明确区分两种保护罩；[产品照片](https://www.zipang-hobby.com/ship700/fuj20419.html) 及[影视布景复原](https://commons.wikimedia.org/wiki/File:Type96_25mm-anti-air-gan.jpg) 只看可见壳体，不反推具体点位。 |
| 九六式 25 毫米露天单装 | [Fine Molds WZ5](https://www.finemolds.co.jp/WA/WZ5-7.html) 展示单管、锥形支座与开放后段，[Black Cat Models](https://blackcatmodels.eu/en/weapons/590-ijn-25mm-type-96-single-mount-aa-gun-x24.html) 真正单装模型照片交叉核对。两舰均有资料支持此类型，但终战单装数量、甲板具体点位及来源有冲突。完成独立组件，**不**照抄早期场景点位或复制到另一舰。 |
| 九三式 13.2 毫米双联 | [Black Cat Models](https://blackcatmodels.eu/en/weapons/195-ijn-132mm-type-93-twin-mount-aa-mg-x6.html) 观察实际比例模型，忽略高黑色展座；大和沿用舰桥既有双联位，武藏在一对现有桥侧平台装入同型实例。武藏具体坐标为表现比例，不是船厂测绘。 |
| 九六式 25 毫米露天双联（候选） | [Belau National Museum 实物侧照](https://commons.wikimedia.org/wiki/File:Imperial_Japanese_Navy_Type_96_25mm_Anti-Aircraft_Gun_at_Belau_National_Museum_-_Side.jpg)（Doricono，CC BY-SA）与 [Fine Molds WZ6](https://www.finemolds.co.jp/WA/WZ5-7.html)。武藏模型套件有附此零件，但[服役年表](https://www.combinedfleet.com/Musashi.htm) 的最终清单为三联和单装；套件含件不是安装证据。 |
| 非炮组件与争议事项 | 同一武藏年表记有舰艉深弹滑轨，但现有图源未核定该舰具体轨道与投放装置外形；火箭架来自个别回忆，与同时期资料无法互证。两项列为待核，未表现成已装舰。 |

现状：本轮做的是武器类型/罩型资产，不是最终清点所有装舰实例。大和晚期三联甲板罩按既有展示分组使用棱角资产，单件具体位置仍待一张可逐位辨读的最终配备图复核。武藏两处新增桥侧外观不改游戏武装数据。老版游戏模型、炮弹及玩法不改。

本轮回归：十个独立场景、两舰共用性及实例隔离（158 项）；大和 153 项、武藏 230 项和舰级船壳 34 项；武藏 29 个展示炮件采样（固定环境 6,438；两两姿态 20,009,304；采样重叠 0，不是连续全域证明）；展示炮件回归 1,942 项与 39 艘舰队外观检查通过。
