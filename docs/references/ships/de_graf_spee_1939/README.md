# 施佩伯爵海军上将号｜1939年12月中旬静态外观

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了在港左艏、塔式舰桥和舷侧浅深色块。保留原版涂装解释，不把黑白色阶当色号。

- 原始图：[馆藏或公开档案图注](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59658c.htm)｜[图片](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59658.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：精确颜色、另一舷涂装及小件。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：414 个有效网格，船壳包络 186.40 × 21.82 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 蒙得维的亚在港外形复核

同阶段 [NH 59658 左艏](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59658c.htm)、[NH 59659 舰桥](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59659.html)、[NH 83001 右艏](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-83000/NH-83001.html) 共同用于外观判断。补两侧舰艏锚、塔式舰桥外挑中层、支撑和一个可见的舰艏静态展示件；船壳和既有色块保留。安装点和缩放只为游戏美术近似，没有战斗功能。背舷涂装和未覆盖的甲板装备暂不定稿。

- [档案照片生成的三面示意](ai-montevideo-detail-study.jpg)不是精确工程图，背面和俯视只作美术参考；俯面多画的外装未采用。
- [Godot 实拍](godot-montevideo-fittings.jpg)：453 网格，船壳包络不变；两舷锚贴合实际船壳，舰桥平台有支撑，前部静态件不与中部舱体相交。全展厅 60 艘、1,871 项检查，零失败。

## 甲板静态外观续装

以 [NH 59656](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59656.jpg) 核对艉部大外形，复用同舰舰艏的独立美术件并重新落座。按 [NH 59661](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59661.html) 补两件可辨的左舷护盾炮外观；只确认可见侧，不镜像假设另一舷，也不把静态件认作完整武装表。没有改动战斗配置。

[Godot 四视](godot-fore-aft-port-fit.jpg)。前后静态炮塔与左舷新增外观的落座和邻近件间隙检查通过。累计展厅 60 艘，1,896 项检查零失败。
[AI 局部外形草案](ai-montevideo-deck-props.jpg)仅用于护盾轮廓，不用下半图推断艉部点位。
