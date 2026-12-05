# 俾斯麦号｜约 1940 年 8 月初成舰静态外观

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
