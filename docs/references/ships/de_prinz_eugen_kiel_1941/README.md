# 欧根亲王号｜约1941年初静态外观

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了基尔原照可辨的高舰桥、桅架与近舷。整舰几何保留旧模，局部照不能验收其全舰历史外形。

- 原始图：[馆藏或公开档案图注](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h69000/h69735c.htm)｜[图片](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h69000/h69735.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：被裁掉的艏艉全形、独立烟囱轮廓、背舷。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：389 个有效网格，船壳包络 207.70 × 21.70 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 基尔档案局部复核

[NH 69735 原照](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-69000/NH-69735.html)的重点是靠近摄影机一段可见的支撑式桅架和踏步平台，不能用裁切照验收全舰。此次维持原舰姿态和船壳，补后部三脚式轮廓、两阶走台及可见斜撑的美术近似。[AI 局部三面示意](ai-kiel-mast-study.jpg)只辅助辨形，未采用隐藏面和额外横桁。

[Godot 四视图](godot-kiel-mast-review.jpg)：423 网格，原船壳包络不变；底座落在舱顶，两层平台和支腿通过静态装配复核。统一展厅 60 艘、1,871 项零失败。尚未覆盖的全舰头尾、舷侧和装备不作定稿。

## 后甲板静态武装外观补装

按 [NH 69735 的基尔后部近照](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-69000/NH-69735.html) 加入两座前高后低的静态炮塔外观，复用希佩尔的独立美术部件，但落座依据欧根亲王号自身甲板。照片未覆盖舰艏，这次没有据同级舰直接补装前部，也未接入战斗逻辑。

[共用外观示意](../de_hipper_norway_archive/ai-cruiser-deck-prop-study.jpg)不是档案证据；[Godot 四视](godot-aft-static-fit.jpg)。两座逐件检查未与上层建筑、既有部件或彼此相交。
