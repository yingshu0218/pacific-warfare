# T35 号｜1945年9月14日（移交后）静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_t35_boston_1945_09_14)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了美方接收后试航照的双烟囱、紧凑前桥、高桅和低后甲板。保留 1945 年 9 月移交后标签，不当作德军作战状态。

- 原始图：[馆藏或公开档案图注](https://www.navsource.net/archives/05/935.htm)｜[图片](https://www.navsource.net/archives/05/pix2/0593508.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：德军服役期配置、烟遮挡区域及背舷小件。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：364 个有效网格，船壳包络 102.50 × 10.24 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 移交后试航外形复核

按 [NavSource 收录的美国海军试航档案照](https://www.navsource.net/archives/05/935.htm) 校正前桅、双烟囱及后短桅的前后关系：前烟囱近高桅，后短桅紧靠后烟囱。补后桅落座和可辨前烟囱斜帽，在照片遮挡处保留原版本，不添加未证装备，也不将移交外观当成德军战时状态。

[AI 侧影示意](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_t35_boston_1945_09_14/ai-boston-trial-study.jpg)只辅助辨形；[Godot 四视](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_t35_boston_1945_09_14/godot-boston-trial-review.jpg)：368 个网格、船壳比例不变，烟囱斜帽和后桅落座检查通过。60 艘全展厅加载，1,871 项零失败。

## 移交后试航照的可见甲板外装

以 [NavSource 收录的美国海军试航原图](https://www.navsource.net/archives/05/pix2/0593508.jpg) 为准：补可确认的艏部低护盾炮外观；舰尾只加照片可见的护罩体块，不推断烟雾遮挡的详细配置。保持在美方接收后的试航版本，不由此推定德军服役期装备。

[Godot 四视](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_t35_boston_1945_09_14/godot-deck-display-fit.jpg)；两件静态美术体块均已落座并与邻近外装分离，无船体或战斗参数改动。
[AI 局部外形草案](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_t35_boston_1945_09_14/ai-trial-deck-shape-study.jpg)只作美术参考，艉件未辨出用途。
