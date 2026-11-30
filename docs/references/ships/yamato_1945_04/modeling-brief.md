# 大和号 · 1945 年 4 月最终状态

状态：1945 整舰外观已建模。游戏是架空二战，配置日期用于身份标注，不限制场景编排。全单位展厅与静态舰队展示加载 1945 年版本；1944 战斗单位与可独立打开的旧展示场景保留原样。

## 锁定参考与制作边界

- [Modelkasten 印刷第 6 页图 5](https://gigaplus.makeshop.jp/modelkasten/book/234313-.pdf#page=7)：已查看天一号作战最终状态俯视复原图，同页图 4 不属于最终状态。外观复核优先识别桥楼与烟囱两侧平台轮廓、轻型炮罩与开放式构件的差别，以及图中可见的炮塔顶附件。资料是复原图，不作为原厂几何、绝对尺寸或实时武器参数来源。
- [Pit-Road W275](https://pit-road.jp/w275/)：制造商明确注明取 1945 年 4 月 6 日出港状态，与图 5 的目标相同。可用作三维外观辅助，不单独作为小附件历史认定。
- [美国海军档案 80-G-704702](https://commons.wikimedia.org/wiki/File:Yamatotrials.jpg)：已看试航侧面原图，只参考艏部起伏、船体剪影与共通结构，不从该图移植早期配置。
- 用当前展厅的共用舰体作为基线，保留长前甲板与甲板起伏；不重用被否决的 AI 图。舰艏和舷侧平台优先做同视角比对。看不到的表面细节待核，不把书页像素当测量值。
- 最终验收用同一个实际模型的正侧、俯视和上层近景。通过后一起更新展厅入口、配置日期和标签。

## 展厅外观交付

- 舰体以原展厅 263 米共同外形为基线，修顺舰艏上半部高光过渡；用低饱和木甲板、灰色钢艏和钢质后航空工作区区分表面。这里不是原厂横剖重建；旧展示不可靠的水下推进和操舵细部仍不作为验收内容。
- 依据 [1945.4 最终状态图 5](https://gigaplus.makeshop.jp/modelkasten/book/234313-.pdf#page=7) 与 [Alexpl 侧俯图](https://commons.wikimedia.org/wiki/File:Yamato1945.png) 重做舷缘层次、两处主炮塔顶的附属平台及天线外轮廓。以同日期参照的 [MFH MK005 模型](https://www.modelfactoryhiro.com/SHOP/MK005.html) 区分视觉层次。未宣称轻型附件数量和点位逐件复刻；它们为视觉模块，不是战斗武器定义。
- 老版表面存在的艉部悬空展台已在新场景随同新甲板修正。展台放在其甲板座面，炮塔顶附属件挂在旋转外壳而非炮管；展示保留原有主要炮塔和两层舷侧外形。没有增加战斗数值、瞄准、弹道或玩法。
- 验证：独立 Godot 展厅场景使用侧面、俯面、舰艏斜视、舰艏近正面、上层建筑近景。运行 `godot --headless --script res://tests/model_audit/test_yamato_1945_visual.gd` 复核标签与资源、旧场景隔离、舷缘几何安装和炮塔附属件随动。

## 副炮与防空炮外观复修

- 以 Modelkasten 图 5 看全舰分组，以 [MFH 1945 模型的舷侧近照](https://image1.shopserve.jp/modelfactoryhiro.com/pic-labo/700_Yamato_FH_06.jpg)、[舰桥与前副炮近照](https://image1.shopserve.jp/modelfactoryhiro.com/pic-labo/700_Yamato_FH_07.jpg)、[后部侧照](https://image1.shopserve.jp/modelfactoryhiro.com/pic-labo/700_Yamato_FH_10.jpg) 看可辨识的体块。拍摄角度、模型厂商差异及小配置争议不作为精确测绘数据。
- 区分中线前后两处三联副炮折面炮室、带罩和开敞两种双联高角炮层级，以及三联轻防空炮的圆罩和开放式炮架。专用的轻防空模型仍为简化的视觉部件；不声称轻防空全舰数量、每个点位或操作机构按实舰复刻。
- 改动隔离在 1945 展厅外观，不新增或更改战斗数值或行为。使用副炮、舷侧高角炮和整段上层建筑近景分别复核，不能用平台数量替代造型验收。

## 单炮资料审校与展厅网格避让

- 三联副炮采用 [Takom 成品的前斜视（Michael Wittmann）](https://www.modellversium.de/galerie/5-schiffe-ww2/16672-turm-155-cm-60-der-yamato-.html) 检查低平折面、测距仪侧罩、后部窄沿与外部细节；不据模型说明书推定真实机构或能力。
- 带罩双联高角炮对照 [Pit-Road GF92](https://pit-road.jp/201811_onsale/) 的较高中央罩和两侧独立曲面；开敞双联对照 [MFH 舷侧近照](https://image1.shopserve.jp/modelfactoryhiro.com/pic-labo/700_Yamato_FH_06.jpg) 的低沿和开放体量。
- 带罩三联轻防空对照 MFH 舷侧近照及 [Pit-Road GF91 型号台账](https://pit-road.jp/productlist-gf-sgf/)；开敞三联对照 [Pit-Road G47 产品封绘](https://pit-road.jp/?p=3867)。分辨炮罩、平台围缘和三根外部炮管。仅外观近似、非实舰点位总表。
## 水平姿态与炮塔间距复核

- Godot 中强制平放后确认：旧版前、后副炮的炮管分别穿进邻近主炮塔后壁，不是取景错觉。上版默认抬高仅避开交叠，不能算模型修正。
- 以 [Alexpl 1945 年 4 月侧俯图](https://commons.wikimedia.org/wiki/File:Yamato1945.png) 核对纵向相对位置，并用 [MFH 最终状态模型](https://www.modelfactoryhiro.com/SHOP/MK005.html) 辅助判断外观。1945 展厅前两座主炮向舰艏复位，后副炮向后舰楼方向复位，底座与转轴一同移动。位置按外观比例估计，不是船厂测绘尺寸。1944 展厅和战斗场景不受影响。
- 前后副炮默认水平，不再自动抬头；若展示动作确实会插进周围模型，则保留上一帧姿态。验收覆盖默认水平、两侧水平和若干俯仰、转向姿态，不等于验证所有组合。
