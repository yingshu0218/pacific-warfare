# 格奈森瑙号｜1939–1940年静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_gneisenau_1939_1940)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了长艏段、外飘艏、舰桥与烟囱间距，以及较贴近烟囱的高桅。没有套用沙恩霍斯特的后桅位置。

- 原始图：[馆藏或公开档案图注](https://www.bild.bundesarchiv.de/dba/de/search/?query=DVM+10+Bild-23-63-21)｜[图片](https://bild.bundesarchiv.de/device_barch/dev1/2024/04-23/c2/51/file7v4hoh81abd44hxmeim.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：档案所示时间区间内的细件变化。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：321 个有效网格，船壳包络 235.00 × 31.00 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 改装后全舰侧影复校

以本舰 DVM 10 Bild-23-63-21 左舷档案照片核对：保留长艏段及原船壳；舰桥、烟囱和主桅的前后关系按照片重排，主桅紧靠烟囱之后，不套用沙恩霍斯特的后甲板独立桅位。烟囱后下方补低舱与左舷斜吊臂轮廓。视角和档案分辨率不足以确认吊臂细节、精确装配点或对侧布置，模型不镜像复制。重新贴合中部舱体与甲板落差，栏杆分段随船壳折点走。

- 艏部两个阶梯状静态外观件，由档案侧影与 [NH 97538](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h97000/h97538c.htm) 的本舰近照交叉确认其外形关系，沿用独立固体美术资产，不加入战斗功能。未据此推断其他装备。
- [AI 三面参考](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_gneisenau_1939_1940/ai-refit-landmark-study.jpg)只用于统一轮廓审美；原照未覆盖的俯面、背舷及漏画的艏部外装均不能当作历史依据。
- [Godot 四视截图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_gneisenau_1939_1940/godot-refit-review.jpg)：侧面、俯面、舰桥、左舷后部。432 个网格，包络仍为 235.00 × 31.00 m；510 个栏杆点复验通过，左舷外装及两个前部造型的落座与可见间隙检查通过。运行 `godot --headless --script tools/gneisenau_exterior/verify.gd` 验证。
- 目前是主要轮廓与可证外装的复核版。舰尾及侧舷其余装备仍待核，未将本舰或整批标为定稿。

## 艉部静态外观续装

以 [DVM 10 Bild-23-63-21 左舷档案照](https://www.bild.bundesarchiv.de/dba/de/search/?query=DVM+10+Bild-23-63-21) 对照艉部低轮廓，补独立中线炮塔外观，复用同舰艏部美术件。原照只能辨认大形；位置按展厅模型估计，不等同实船测绘，未添加开火、瞄准或其他行为。[Godot 四视](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_gneisenau_1939_1940/godot-aft-display-fit.jpg)；底座落座及邻近件间隙检查通过。舷侧外装仍未定。
