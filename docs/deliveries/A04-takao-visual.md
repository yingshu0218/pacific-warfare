# A04 · 高雄号整舰外观

目标为 **1944-10-22、出文莱湾时段** 的独立游戏外观。整艘包括连续水上／水下船体、前高后低的甲板、高耸多层舰桥、前后形状不同的双烟囱、双桅、甲板主要外露体块、航空作业区和舰尾外形。仅展示用途，无内部构造、实物操作或战斗接口。晚期小件、颜色、甲板材质和水下细部是估形，不作同期实测复原。

- [NH 63435 档案说明](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h63000/h63435c.htm) 和[原始扫描](https://commons.wikimedia.org/wiki/File:Japanese_Center_Force_ships_leave_Brunei_Bay,_Borneo,_on_22_October_1944_(NH_63435).jpg)：用于锚定实际舰名与时段，远景不能核实小件。
- [1939-07-14 同舰改装后试航](https://commons.wikimedia.org/wiki/File:IJN_cruiser_Takao_on_trial_run_in_1939.jpg) 实看舷侧和斜艏，辨识高耸多层舰桥、大小烟囱、甲板线；[1942-11-14 同舰](https://commons.wikimedia.org/wiki/File:IJN_cruiser_Takao_at_Solomon_Islands_in_1942.jpg) 提供另一角度，均不当作 1944 同日照片。
- [NH 97770](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-97000/NH-97770.html) 是改装后共用类舰识别图，实际查看原扫描中的外形侧视/俯视，只参考相对布置，**不用其早期识别估计当作 1944 实测尺寸**。游戏外形采用约 203.76 m × 20.73 m 的长宽以及 6.32 m 的统一设计吃水作为比例约束，不指称当天装载下的水线。

Godot 4.7.2 运行 `res://scenes/ships/takao_1944/takao_viewer.tscn`。1 斜视、2 舷侧、3 俯视、4 去水面。实际三角面测得长 203.760 m、船体宽 20.730 m、设计水线至最低点 6.320 m，船壳闭合；四种视角测试舰首、舰尾和桅顶进入画面。复跑 `godot --headless --path . --script res://tests/model_audit/test_takao_visual.gd`。共用展示几何和观察器后克利夫兰网格导出逐字节不变。整舰图由真实 Godot 网格离线渲染，未测试实时画面或 Web 性能。未加入正式观战单位。

## 展厅甲板件贴合

原展品的航空区条带被后部甲板室遮没，小艇航形也不易辨读。取消埋进舱室的重复厚板，在原舱顶落一块薄台面；两组饰条在台面上完整可见，避开相邻了望室和后桅座。四条小艇以原位置附近的静态外观重画为收尖艏、内舷与座板，各放在两个低托架上。不新增水上机：现有展品没有可直接修正的停放机，且 [美国海军博物馆高雄号资料页](https://www.history.navy.mil/content/history/museums/nmusn/explore/photography/wwii/wwii-japan/ships/takao-heavy-cruiser.html)所列旧照片和 1938–39 改装识别图不能单独证明 1944 年展品所示时点的驻机。保留原舰体轮廓和现有展厅炮塔外观，不改战斗配置。

同机位从斜视、俯视、低角度复查；专项校验舱顶与航空板、装饰条与板面、四条艇与各自托架的接触及邻近轮廓。专项计数按实际复用的五个独立展厅炮塔登记，甲板和舰体保留原三角面预算上限。复拍：`godot --path . --script res://tools/capture_takao_deck.gd -- /现有输出目录`。

## 上层建筑复绘（已确认）

流程：先比对 [NHHC 现代化识别图 NH 97770](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-97000/NH-97770.html) 和 [美国海军博物馆高雄专题](https://www.history.navy.mil/content/history/museums/nmusn/explore/photography/wwii/wwii-japan/ships/takao-heavy-cruiser.html) 的资料范围，再用 AI 出舰桥、烟囱和桅杆的外观风格图，最后照核过的要点在 Godot 复绘。识别图确认改装后的大形；博物馆早期模型不当作 1944 年逐件依据。AI 图只借用斜收舰桥、折角窗带、深浅材质、平台分层与烟囱外形；生成图两视角朝向和深度不作尺寸基准。

舰桥由规则层块改成折面过渡、前后两层观察空间、转角分片窗带和外挑翼台；烟囱使用独立的扫掠外形和内凹纹理阴影，前后轮廓分开。后桅改成细三脚支撑、左右不等长的视觉横桁和小平台，后部观察室改成独立窗带和顶板。船壳、前次后甲板、现有炮塔模型与战斗数据均未改。这里是游戏化外观，不声明逐个小件的年代或位置已经确认。

同机位 Godot 截图复拍入口：`godot --path . --script res://tools/capture_takao_upper.gd -- /现有输出目录`。专项检查窗带贴墙、烟囱落座与分离、两座桅平台；保留五个独立展厅外观、闭合船壳和原有模型预算。
