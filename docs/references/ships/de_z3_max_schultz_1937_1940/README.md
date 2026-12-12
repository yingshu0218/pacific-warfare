# Z3 马克斯·舒尔茨号｜约1937–1940年静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_z3_max_schultz_1937_1940)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了右舷号 11、窄艏、双烟囱以及舰桥与桅杆关系。保留档案所见舷号，不把左右舷默认设为同样可核。

- 原始图：[馆藏或公开档案图注](https://www.bild.bundesarchiv.de/dba/de/search/?query=DVM+10+Bild-23-63-42)｜[图片](https://bild.bundesarchiv.de/device_barch/dev1/2019/10-17/2d/be/file77kdah77njq143zzak0k.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：档案范围内的改装差异及背舷细件。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：397 个有效网格，船壳包络 119.00 × 10.92 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## Z3 可见外部细节

以 [联邦档案 DVM 10 Bild-23-63-42](https://www.bild.bundesarchiv.de/dba/de/search/?query=DVM+10+Bild-23-63-42) 本舰侧照为准，保留双烟囱和侧面标号，按照片补高前桅的斜撑与横桁、后烟囱的略圆帽顶。初轮 AI 外形草案误画第三根烟囱，已剔除，未用于模型。不可从单张照片确定的另一舷装备、改装时间和小件不作历史定稿。

[Godot 四视图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_z3_max_schultz_1937_1940/godot-mast-review.jpg)：404 网格，119.00 × 10.92 m 的原模型包络保持；斜撑、后烟囱帽装配验证通过。整展厅 60 艘、1,871 项零失败。
\n[重做的 AI 剪影](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_z3_max_schultz_1937_1940/ai-mast-refit-study.jpg)保留双烟囱，仅作粗轮廓示意。

## 艏部静态外观装配

[联邦档案 DVM 10 Bild-23-63-42](https://www.bild.bundesarchiv.de/dba/de/search/?query=DVM+10+Bild-23-63-42) 的右舷照片可辨艏甲板上一门低位护盾炮的外轮廓。按照片做独立、封闭的静态形体，基座按模型甲板落座；档案不支持舰尾、背舷小件定稿，没有凭同级旗舰补满。无行为或战斗参数。

[Godot 四视](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_z3_max_schultz_1937_1940/godot-bow-shield-fit.jpg)；新增件落座，未与既有甲板外装相交。
[AI 局部护盾剪影](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_z3_max_schultz_1937_1940/ai-bow-shield-study.jpg)只作美术参考。
