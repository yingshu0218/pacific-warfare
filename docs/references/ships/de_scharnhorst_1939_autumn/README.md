# 沙恩霍斯特号｜1939年秋静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_scharnhorst_1939_autumn)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了外飘艏、前置阶梯舰桥、单粗烟囱、后置高桅。桅端位置受照片轻微透视影响，不逐像素量高。

- 原始图：[馆藏或公开档案图注](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/sh-fornv/germany/gersh-s/scharn2a.htm)｜[图片](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/i01000/i01558.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：试航照外的背舷和小件位置。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：322 个有效网格，船壳包络 235.00 × 31.10 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 舰艏外装复校

并列查看同属 1939 年秋的 [NH 101558](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/i01000/i01558.jpg) 与 [NH 101559](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/i01000/i01559.jpg)。两图同侧、角度接近，支持右舷艏部高位深色舷锚的外观，不支持反推背舷。保留原完整船壳、上层建筑和舰艏上扬；用共用静态舷锚资源补右舷可见锚，按本舰船壳曲面贴合，不填未知的左舷锚位。舷栏沿甲板折点贴合，格奈森瑙不受改动。尺寸和位置是展示模型估计，不是实船测绘。

- [AI 舰艏局部三面示意](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_scharnhorst_1939_autumn/ai-bow-study.jpg)：由上述档案照片生成，不是旧模型渲染；示意图前视镜像添上的左舷锚不采纳，俯视未证细节不作历史依据。
- [Godot 实际画面](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_scharnhorst_1939_autumn/godot-bow-review.jpg)：艏斜、右艏特写、侧面、俯视。整舰装备及背舷仍未定稿。
- Godot 4.7.2：当前 392 个有效网格，包络仍为 235.00 × 31.10 m；锚贴合船壳实际三角面，500 个栏杆采样点无越界/飘离；静态展厅 60/60，1,845 项检查零失败。
- 回归：`godot --headless --script tools/scharnhorst_exterior/verify.gd` 和 `godot --headless --script tests/model_audit/test_static_fleet.gd`（先导入项目）。

## 整舰静态外观迭代

保留已验收的原船壳和舰艏；以 NH 101558、NH 101559 两张改装后的侧照校正中部建筑与后桅前后关系，以 [NH 97504](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h97000/h97504c.htm) 的低角度确认舰桥外挑平台的层次。NH 97504 为拼接半色调图，只用于看平台层次，不作为连续尺度基准。

- 修正舰桥、单烟囱和后桅的相对位置；增加两层外挑走道、烟囱斜帽及其后的低矮舱体；原照片没有覆盖的背面轮廓为美术估计。
- 甲板前后增加三个独立可复用的静态中线外观件；中间位置的台阶独立落在甲板上，未改战斗脚本。形状、尺寸为游戏展示近似值，不是武器图纸。侧舷小件的确切类型和位置仍有待核。
- [照片生成的整舰 AI 三面示意](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_scharnhorst_1939_autumn/ai-autumn-outline-study.jpg)只作辨形：俯面漏画后部外观件，背舷不可据此复原；实际建模保留档案侧照确认的轮廓。
- [本轮 Godot 四视图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_scharnhorst_1939_autumn/godot-autumn-full-review.jpg)；434 个网格，船体包络仍为 235.00 × 31.10 m。检查三个静态外观件彼此分离、贴在自身基座上、未与中央舱体相交；与格奈森瑙共享的基础代码只增加默认行为不变的外观扩展点。
- 结论：主要外形已复核的静态版本，不是整舰装备定稿。侧舷小件、后甲板遮挡区和背面细节未通过原图校对。
