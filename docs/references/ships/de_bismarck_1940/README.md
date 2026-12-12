# 俾斯麦号｜约 1940 年 8 月初成舰静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_bismarck_1940)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

从 118 艘原始外观归档找回初成舰场景，提取俾斯麦自身的船体和建筑代码，没有替换为通用模型或复制提尔皮茨。保留渐抬的舰艏、长前甲板、低顶的层叠舰桥、单烟囱及原桅杆组合。旧版曾把艉端两个截面的肩部略放圆；不改全长或中段宽度。舰桥基座和烟囱保持与原甲板建筑相接。

- [主证 NH 59671](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59671.jpg)：右舷偏斜视角，用于核对艏部上扬、前甲板和舰桥结构。按[档案编目](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/sh-fornv/germany/gersh-b/bismarck.htm)标注约 1940 年 8 月，不用照片识别签上的 1941 混作建模版本。
- 旧记录曾把 NH 59672 当作本舰舰艉补证。新版[美国海军历史与遗产司令部编目](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59672.html)标为提尔皮茨，旧归档条目则不同。撤销该图的俾斯麦专舰证据资格；本次不变更现有艉部网格，其细节仍待校。
- `bismarck-ai-three-view.jpg`：从 NH 59671 生成，不是原图也不是模型渲染。侧视用于轮廓和体量对比；俯视与艏视为推定。生成图舰桥层次及部分甲板装备、数量和位置跨视图不一致，不作为安装、定形或历史证据。
- `bismarck-godot-review.jpg`：实际 Godot 四视角截图。本次只交付旧版静态外形及展厅接入，非整舰外装定稿；甲板未安装独立装备，背舷小件、装饰涂装及精确截面待核。

上一轮复验：Godot 4.7.2，417 个有效网格，模型船壳包围尺寸 251.00 × 35.92 m（项目尺度，不是由照片测绘值）；检查连续甲板、主要建筑接合与前后位置。静态展厅 49 项装配成功，新增德国展区。

## 中线外观迭代：可复用的静态双联炮塔造型

- 档案：以 [NH 59671](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59671.html) 和档案半色调照片 [80-G-15722](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g10000/g15722c.htm) 的可见轮廓为准；成对和前后高低层级为展厅表现，模型尺寸和位置不是史料测量值。
- `bismarck-centerline-ai.jpg` 为原档案照片生成的概念参考，仅采用侧视所示大体轮廓；俯视把内侧两组错画成侧舷成对，艏视细节亦不可确认，均未用于放置。
- 一套共享场景，俾斯麦实例化四次；只绘制外壳与实心视觉轮廓，无动作、战斗数据、碰撞体或内部结构。两组高位底座由舰体场景控制，不给资产绑定舰位。船壳和上层建筑不变；仅挪开与甲板展示占位冲突的通用舱盖。
- `bismarck-centerline-godot.jpg` 为实际渲染。Godot 4.7.2 检查：4 个共享实例、2 个高位底座；对相邻实例、舰桥、甲板室、围栏及现有甲板小件的包围盒检查无交叠；439 个有效网格，展厅 60/60 加载，德国组 12 艘。
- 未完成：侧舷装备、其他版本位差、跨舰适配实测。本轮不是整舰外装定稿，也没有修改其他舰艇。

## 侧舷工作艇迭代

- [德国联邦档案 Bild 193-07-4-17](https://commons.wikimedia.org/wiki/File:Bundesarchiv_Bild_193-07-4-17,_Schlachtschiff_Bismarck.jpg) 右舷近照可辨识艇壳弧形、明暗分带和托架外形。档案网页列 1940 年，照片署名条为 1940/1941，只用于外观造型；不据此确认 1940 年 8 月的位置、艇种总数或左右布置。另查同阶段 [NH 85749](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-85000/NH-85749.html)，艏视无法确认艇位。
- `covered-launch-ai.jpg` 仅为 AI 概念参考，取艇底弧线、色带和倾斜托架；顶盖、材料颜色、车轮、舷窗都不是历史证据。未照搬轮式托架。AI 图参考：Bundesarchiv, Bild 193-07-4-17 / [CC BY-SA 3.0 DE](https://creativecommons.org/licenses/by-sa/3.0/de/deed.en)；此参考图以相同许可提供。
- 以可复用的独立工作艇场景替换四块旧方形占位，保留原有展厅安装位置和尺寸档位；实际颜色、左舷同型、细部和位置尚待同版本史料确认。不改舰体、舰桥或已做的炮塔；未补侧舷武装。
- `covered-launch-godot.jpg` 为两舷 Godot 实际截图。4 个共享场景均接触各自托板且实例之间不重叠；原中线外观检查通过，整舰 479 个有效网格，展厅 60/60 加载，德国组 12 艘。

## 舰艏外观迭代

- 对照约 1940 年 8 月的美国海军历史档案 [NH 85749 艏视](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h85000/h85749.jpg) 及 [NH 59671 斜侧视](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59671.jpg)，可识别靠近舰艏、贴外板收纳的左右两具锚。照片不用于测绘；不补舰艏中央和艉部未核准的构件。
- `stowed-anchor-ai.jpg` 是由档案照生成的外形概念图；其孔口细节、倒角、颜色不是史料。实际造型为游戏展厅静态版，孔口以暗色表现，不改船壳几何。
- 新增一个独立的共享锚具场景，按两侧局部船板方向贴合。工作艇、炮塔、上层建筑和船壳均保留。侧舷武装未变更。
- `stowed-anchor-godot.jpg` 为实际 Godot 艏视及两舷近照。两具锚使用同一资源，局部坐标与船壳验证通过；工作艇和中线展示回归通过。

## 右舷前段低护罩外观

- 同阶段主证 [NH 59671](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59671.html) 用于识别右舷前段的低矮外轮廓；[NH 85749](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-85000/NH-85749.html) 为同阶段艏部体量辅助。[德国联邦档案 DVM 10 Bild-23-63-41](https://commons.wikimedia.org/wiki/File:Bundesarchiv_DVM_10_Bild-23-63-41,_Schlachtschiff_%22Bismarck%22.jpg) 的试航照只辅助判断外形，不据此把试航配置移植到初成舰。
- 只补一个独立、封闭的静态外壳。外廓取照片能辨认的大形，落点为本模型里的美术位置；这不是按实船测量复原，也不计为已核实的某型装备或完整配置。不猜背舷、遮挡区、炮管及其他侧舷部件。
- [Godot 展厅实拍](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_bismarck_1940/starboard-housing-godot.jpg) 上为整舰、下为局部。护罩贴甲板、与邻近模型无穿插，1,248 项局部包围盒检查通过；舰壳和现有外装未动。中线部件、工作艇及艏锚回归检查通过。
