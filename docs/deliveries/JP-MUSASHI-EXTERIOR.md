# 武藏号 · 1944 年 10 月文莱湾代表外观

场景：`scenes/ships/jp_musashi_1944/musashi_visual.tscn`，已纳入全单位展厅。独立建模，未实例化大和号场景或借用其作战数据。

- [NHHC NH 63473](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-63000/NH-63473.html) 是主体轮廓来源。观察艏艉低长线条、中段舰桥与后倾单烟囱的相对高度。日期档案注明可能是 10 月 22 日；不当作该日的确定影像。
- [NHHC NH 73090](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-73000/NH-73090.html) 的左侧远景用于交叉确认身份和外形，不据远景补画看不见的细件。[美国海军国家博物馆武藏资料](https://www.history.navy.mil/content/history/museums/nmusn/explore/photography/wwii/wwii-japan/ships/musashi-battleship.html) 汇集本舰其他视角。
- 模型保留紧凑塔式舰桥、后倾烟囱、前高后低的艉部水上机作业区。中心线展品有 3 座三联主炮外壳、2 座三联副炮外壳；舷侧防空位为开放式和有罩外观的代表性简化，不是完整历史库存。只用独立的闭口几何做展厅摆姿，不加入发射、作战逻辑和实际性能。
- 原生 Godot 检查：艏斜、艉斜、侧、俯视及舰桥近景。检查了独立层次、支撑、尾部台阶和三联轮廓；局部和颜色按统一展厅风格简化。
- `tests/model_audit/test_jp_musashi_archive.gd`：72 项通过。共 39 舰、18 机，展厅风格回归无失败；通用摆姿回归覆盖 208 处独立艺术模型。

## 第二版：炮塔与舰桥的外观间隙

- 经同机位回看，原版前副炮外壳确实伸入舰桥下层，不只是镜头遮挡；第二座主炮部分展示角度也与近旁舰桥底座的包围盒重叠。
- 前两座主炮沿中心线向艏部调整，前副炮移到自己的低台，舰桥底座前缘收回。保持三座主炮、两座中线副炮，后部布局不变；窗带沿弧形正面显露。
- [NH 63473 文莱湾侧视](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-63000/NH-63473.html) 作为 1944 年总体轮廓；[1942 年舰艏视角](https://commons.wikimedia.org/wiki/File:Musashi_bow_view.png) 只辅助观察前排外壳的高低和舰桥轮廓，不作为 1944 年防空配置或颜色证据。原始照片有遮挡，未据之宣称精确间距。
- 原生 Godot 检视：正侧、正俯、左右艏斜、艉斜、前部近景和艏中线高位。相同机位比较旧新近景与俯视。
- 新增网格包围盒验收：中心线 5 个展示模型在现有展厅摆姿区间内的 100 个采样姿态，与固定上层建筑逐一比较，再检查 10 对模型的中立位。旧版同一测试 36 项失败，改后 182 项总计全部通过。此测试不代表连续扫掠或战斗碰撞系统；只改展厅资产。

## 第三版：全部 25 个炮位的展厅动作复查

- 上轮只覆盖了 5 个中线展品对固定建筑。本轮将 3 个主炮外观、2 个副炮外观、20 个舷侧展品全部逐项验证转动与抬升，确认抬升时转动架不动。加入独立姿态组合的炮位两两复查。
- 旧版在同一密度的模型包围盒测试中报 992 个固定遮挡姿态和 5,406 个双炮位重叠组合，主要集中在舷侧栏杆和相邻的中线外观。修正栏杆位置、前后副炮展台高度及部分展厅摆姿边界；只缩小局部展厅操作范围，不是历史舰炮性能调整。
- `tests/model_audit/test_jp_musashi_pose_matrix.gd`：每处 222 个样本（17×13，加显式中立位），5,550 次固定件姿态检查、14,785,200 个炮位配对姿态组合，结果均零重叠，25 处两种动作的检查通过。固定件包括舰桥、烟囱区、艉部建筑、栏杆及相邻炮架底座；自身合法的连接底座不计。只用展示网格的保守定向包围盒并允许微小接触；离散样本不是连续碰撞求解。未改变任何实战参数。
- 另复跑单舰 182 项和展厅 1,742 项。Godot 原生渲染核对整舰、前后近景、俯视和左右舷。

## 第四版：舰艏外形

- 原版从俯视是明显的折线尖头，艏柱正侧也偏像斜切平板。以 [武藏号 1942 年试航前甲板原照 L42-08.06.01](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/naval-subjects-collection/l42--foreign-ships/japanese/l42-08-06-01-musashi.html) 核艏端圆收、甲板边缘和锚链走向，以 [1942 年试航航拍](https://commons.wikimedia.org/wiki/File:Musashi-Trials.jpg) 辅助看前段平面过渡，并用 1944 年 NH 63473 核整舰侧面轮廓。试航照仅辅助水线上外形，不作为 1944 年小设备和颜色的确证。
- 舰艏甲板由直折线改为圆收曲线，增加外板层间采样，使艏柱与水线上部外张衔接更顺。两舷将锚孔表面浮雕贴回外板，前甲板补双线锚链、绞盘和旗杆支架。水下主体不重新做，舰桥、炮位和炮位展厅动作边界均不变。
- 同机位对照艏斜、侧视、俯视、由上层向艏和整舰；另外检查对舷艏斜。船体镜像、截面单调和双侧甲板细节检查加入单舰测试。187 项单舰检查和 25 个展品完整姿态回归通过，后者固定件、配对两类采样均零重叠。

## 第五版：武藏号 1944 年 10 月捷一号作战最终外观

依据 [Alexpl 十月侧俯复原图](https://commons.wikimedia.org/wiki/File:Musashi1944.png)
检查整舰比例和相对安装位置，用 [NH 63473 文莱湾照](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-63000/NH-63473.html)
与 [NH 63432 锡布延海照](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-63000/NH-63432.html)
核整体轮廓，不从烟雾和远景中推断小件。
[Fujimi FH47](https://www.fujimimokei.com/item/items/4968728451930/sp/) 与
[Fujimi WN4](https://www.fujimimokei.com/item/items/4968728461434/) 作为武藏专用外形参考：
原有高角炮与十月临时加装轻防空的平台分组表现，桥侧天线与后桅单独辨形。
[Pit-Road W282](https://pit-road.jp/w282/) 与 Fujimi 的深色木甲板为本轮炭灰色的依据；
照片无法支持精确色值。[Tamiya 78031](https://www.tamiya.com/english/products/78031/index.html)
明确为六月状态，不用来决定十月专属细节。

- 仅调整武藏展厅资产：舰艏收弧与细微起伏、主副炮沿船体的相对位置与底座、收窄舰桥底层、舰艉钢面和分开的水上机作业轨。保留共同舰级的总长、总宽和展厅统一材质。
- 前后副炮以及主炮的默认炮管与局部甲板基准保持水平。没有通过预先抬仰隐藏穿模，也未改战斗数据。防空罩与开放支架是独立展示几何；小型附件只按可读的分组造型简化，不声称逐座复刻全舰武装库存。
- 单舰 201 项验证通过。27 处展厅模型的 5,994 次固定件姿态检查及 17,298,684 组炮位配对样本均无重叠，旋转、抬升也保持独立。结论仅适用于展厅控制范围和离散样本，不代表连续扫掠、真实射界或实战能力。
- 使用 Godot 原生 Compatibility 渲染核对同机位正侧和正俯、艏艉斜视、两座副炮水平近照与中段平台。静态舰队 39 艘通过；模型目录明确标注 1944 年 10 月。

## 第六版：重做舷侧平台和防空展品的层次

第五版把外圈重件架在独立高柱上，又把十月临时轻型展品摆到内侧高处，侧面和俯视关系都不对。重新放大对照 [Alexpl 的十月侧俯复原图](https://commons.wikimedia.org/wiki/File:Musashi1944.png) 的中部，并用 [Fujimi FH47](https://www.fujimimokei.com/item/items/4968728451930/sp/) 的配置说明和 [武藏最终状态比例模型的艏斜近照](https://buton.sakura.ne.jp/musashi2.html) 判断体块。模型照片是辅助外观，不是实舰测绘。

- 两舷各做一段贴连中段外壁的连续低平台，四处外缘圆收，开放轻型展品和低矮沙袋贴平台布置。移除原来每座独立的高柱、撑杆及脱离甲板的台面。
- 每舷原有的三座有罩双联移回靠烟囱的内侧较高层，使用贴连上层建筑的圆沿座面；三处不做成等高梯架。另有几处轻型展品保留低甲板环座，不与连续平台混为一排。外观仍为可辨识的简化，不宣称全舰小型附件逐席复刻。
- 在图形展示范围内验证原 27 个独立炮位，不靠抬高静止姿态或缩小上一版的展示角度绕过重叠。未改变其他舰船、战场参数或逻辑。
- 本次武藏专项 226 项通过。对全部 27 个展示炮位，5,994 个固定件采样姿态和 17,298,684 个双炮位组合未发现包围盒重叠；这不等于连续运动的碰撞证明。另复跑 39 舰静态展厅和共用展厅动作测试。
