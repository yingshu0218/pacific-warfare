# 欧根亲王号｜约1941年初静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_prinz_eugen_kiel_1941)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了基尔原照可辨的高舰桥、桅架与近舷。整舰几何保留旧模，局部照不能验收其全舰历史外形。

- 原始图：[馆藏或公开档案图注](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h69000/h69735c.htm)｜[图片](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h69000/h69735.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：被裁掉的艏艉全形、独立烟囱轮廓、背舷。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：389 个有效网格，船壳包络 207.70 × 21.70 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 基尔档案局部复核

[NH 69735 原照](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-69000/NH-69735.html)的重点是靠近摄影机一段可见的支撑式桅架和踏步平台，不能用裁切照验收全舰。此次维持原舰姿态和船壳，补后部三脚式轮廓、两阶走台及可见斜撑的美术近似。[AI 局部三面示意](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_prinz_eugen_kiel_1941/ai-kiel-mast-study.jpg)只辅助辨形，未采用隐藏面和额外横桁。

[Godot 四视图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_prinz_eugen_kiel_1941/godot-kiel-mast-review.jpg)：423 网格，原船壳包络不变；底座落在舱顶，两层平台和支腿通过静态装配复核。统一展厅 60 艘、1,871 项零失败。尚未覆盖的全舰头尾、舷侧和装备不作定稿。

## 后甲板静态武装外观补装

按 [NH 69735 的基尔后部近照](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-69000/NH-69735.html) 加入两座前高后低的静态炮塔外观，复用希佩尔的独立美术部件，但落座依据欧根亲王号自身甲板。照片未覆盖舰艏，这次没有据同级舰直接补装前部，也未接入战斗逻辑。

[共用外观示意](../de_hipper_norway_archive/ai-cruiser-deck-prop-study.jpg)不是档案证据；[Godot 四视](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_prinz_eugen_kiel_1941/godot-aft-static-fit.jpg)。两座逐件检查未与上层建筑、既有部件或彼此相交。

## 前甲板静态外观补装

- [1941 年春波罗的海艏斜照，公开演示文档第 4 页](https://ipesp.org/wp-content/uploads/2023/06/D1_01_Sholes.pdf#page=4) 清晰显示舰艏两座前低后高的外部轮廓。作为同舰邻近阶段证据，仅用于前甲板大形；不把照片涂装、炮身姿态或侧舷小件移植到本场景。原基尔艉照仍是本版本的主要参考。
- 延续艉部所用的独立静态资产，另以本舰前甲板确定两个美术落点。两座以静态外壳表达，不含功能或内部结构，也不以图像测算真实安装尺寸。两艘同级舰不是同一舰体；未替换欧根亲王号船体。
- [Godot 截图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_prinz_eugen_kiel_1941/godot-forward-static-fit.jpg)。前甲板两处落座、邻件和前后组间隙共 5,616 项局部检查通过。侧舷及其他小件仍待同阶段资料，不作已齐结论。

## 基尔照所见左舷外装

- [NH 69735](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-69000/NH-69735.html) 左舷后斜视可分辨甲板边缘低矮双杆护罩及靠近后桅的圆罩。本轮补两件轮廓和可见托台；圆罩不计作武器。双杆的内部结构和历史型号不由照片推定；几何和落点只用于本游戏展厅。
- 低护罩做成独立可复用的实心美术件，整舰仅在证据涵盖的一侧装配，不镜像补另一侧；春季艏斜照的近舷局部有遮挡，不能作为完整装备表。副炮与防空炮的余件、鱼雷装置、背舷仍待核。这不是整舰定稿，也不含功能或战斗数据。
- [Godot 整舰与左舷截图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_prinz_eugen_kiel_1941/godot-kiel-port-fittings.jpg)。检查外装与托台接合、与周围立体件间隙；3,176 项局部检查、前甲板回归和统一展厅 60 艘共 1,940 项检查均通过。
