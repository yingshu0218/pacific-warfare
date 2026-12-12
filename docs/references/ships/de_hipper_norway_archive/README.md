# 希佩尔海军上将号｜二战期间静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_hipper_norway_archive)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了挪威水域远照的长舰体、前桥、单烟囱和后桅。保留原版静态色带作示意，未认定为照片的精确边界。

- 原始图：[馆藏或公开档案图注](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h71000/h71399c.htm)｜[图片](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h71000/h71399.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：确切日期、迷彩边界和细件。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：384 个有效网格，船壳包络 205.00 × 21.80 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 挪威水域档案外形复核

按 [NH 71399 档案照](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-71000/NH-71399.html) 的左舷远照，保留前桥、单烟囱和独立后桅的轮廓。补烟囱外挑斜帽、后桅周围高低错落的舱体和舰桥翼下支撑。支撑与舱面细部为美术推断；保留原涂装，不把照片灰度当色号，也不把约 1941 年的另一张照片当作同一阶段。

- [AI 三面图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_hipper_norway_archive/ai-norway-profile-study.jpg)基于单张历史照片；俯面与隐蔽部位只能辅助辨形，不作点位证据。
- [Godot 四视图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_hipper_norway_archive/godot-norway-fittings.jpg)：396 网格、船壳 205.00 × 21.80 m，帽沿落座、后舱与桥翼支撑通过检查。60 艘全展厅加载，1,871 项零失败。
- 年份、背舷及甲板装备未证，未作整舰定稿。

## 中线静态武装外观补装

按 [NH 71399 侧影](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-71000/NH-71399.html) 补前后两对中线炮塔外观，靠中部的两座各自抬高。装配件为独立的封闭美术网格，旧模型中与静态基座重叠的通用舱盖移除。小型舷侧外装未定，不按 AI 图猜补；未加入开火、瞄准、碰撞体或战斗配置。

[AI 造型示意](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_hipper_norway_archive/ai-cruiser-deck-prop-study.jpg)只用于外形辨识。[Godot 实机安装图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_hipper_norway_archive/godot-centerline-fit.jpg)；四座落座及逐件间隙检查通过。运行 `godot --headless --script tools/hipper_exterior/verify_static_fit.gd` 复查。
