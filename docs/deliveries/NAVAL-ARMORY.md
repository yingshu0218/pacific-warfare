# 海军武装独立资产库

状态：正式换装未开始。旧展件裁切只作参考，不算重建或验收完成。目录范围是项目内现有美日舰种，不把同口径不同炮架混为一件，也不把仅一艘舰使用的炮排除。

## 使用

- 打开 `res://showcase/naval_armory/armory.tscn`，默认只展示已经独立重建的外观候选；打开「切到旧件参考档」才显示裁切件和研究件。这是两个互斥的视图。检索型号、类别、舰名均遵守当前分类。回转和俯仰仅为外观预览。
- `data/naval/armory_catalog.json` 记录 ID、外观场景、来源、虚拟展示炮口数及状态。旧件和研究件虽然可独立加载，只允许作对照，禁止正式换装。根节点在可见安装面，局部 -Z 向前，`Traverse` 为回转。若该资产有俯仰，则相应节点在其下；独立管组的源组件保留多个节点。
- 炮塔几何、跟随运动的附件从舰壳分离。舰别保留固定安装座、装舰坐标与本舰外部涂装。独立道具不含旧舰体依赖、物理体或作战逻辑。压缩的 `.scn` 与 `.tscn` 均为 Godot PackedScene。
- 本轮共 43 项：大和型先前十个、从其余舰船的现有美术另存 31 个、依据选图新建两个。目录区分「可摆放外观」「现有展示美术提取，继续按史料校形」「研究件，不代表装舰」。老的简化外观不是新完成的精确考据。

## 本轮辨型与边界

- 秋月级九八式 10 厘米 A 型封闭双联新造型参考[春月四号炮塔近侧照](https://commons.wikimedia.org/wiki/File:Sideview_of_No4_turret_of_japanese_destroyer_Harutsuki_at_Maizuru_in_1945.jpg)和[秋月公试照片](https://commons.wikimedia.org/wiki/File:IJN_Akizuki_1942.jpg)。实舰两图分别用于验证外壳和艇上视觉比例，均不是装配或测绘依据。
- 博福斯 Mk 1 双联新造型参考 [Black Cat Models 模型](https://blackcatmodels.eu/en/1400/230-40mm-bofors-twin-gun-mk1-x4.html)前斜视与后斜视：低圆基座、后部护栏、两条外露轮廓，与现有四联不混用。
- 珍稀舰专用件不因不可共用而漏掉，例如阿拉斯加 12 英寸三联、高雄 20.3 厘米双联、阿贺野 15.2 厘米双联、加贺舷侧单装、长门舷侧单装。加贺/长门舷炮是插入固定上层建筑的项目外观，不含舰壁。克利夫兰与阿拉斯加的源外观可继续用 [NH 55173](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-55000/NH-55173.html) 和 [NH 97126](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-97000/NH-97126.html) 复核。
- 对项目 39 艘现有展示舰做了可动炮位快速盘点。11 艘尚无可动绑定，静态几何**不能**当作没有搭载过武器。一些旧检视脚本会把同一根炮管的根部和长段各标成一个显示点，不能当作两根炮管。对西姆斯、萨姆纳、长门、利根，先看现有网格并核对同一条炮管，再在新资产里每管只留一个显示点。西姆斯为单装、萨姆纳为双联，见 [NHHC 西姆斯记录](https://www.history.navy.mil/about-us/leadership/director/directors-corner/h-grams/h-gram-071/h-071-3.html) 和 [萨姆纳舰史](https://www.history.navy.mil/research/histories/ship-histories/danfs/a/allen-m-sumner.html)。秋月也采用独立新作的双联资产，不把旧脚本的多段计数继承到资产库。
- 后续资产缺口：需要逐舰确认老航母的独有舷炮/高角炮、各舰的罩形差异、部分更早的轻炮和小口径机枪底座。武藏舰艉件仍按上一轮史料边界，不能拿弗莱彻的深弹架外观当武藏本舰件。

## 复验

`godot --headless --script tools/bake_naval_armory.gd` 重烘焙提取类资产（可在 `--` 后指定 ID）。不改源舰。一艘旧舰重做后不自动改变已交付资产。

`godot --headless --script tests/model_audit/test_naval_armory.gd` 覆盖全部 43 个实例：实际能打开，ID 唯一、可放，炮口数正确，动作对同资产的第二个实例隔离，提取资源不依赖舰体；检索与试玩入口通过。

## 第二轮：先补单件，再决定换装

新增 23 项，当前 66 项：新造型 5 项，从旧展示模型拆出 18 项。当时记录为 26 项可摆放外观、39 项既有简模、1 项研究候选；下文的重建门槛已修正这组状态。「既有简模」通过独立导入与预览检查，不等同于史料外形已验收。换装、战斗数据和舰体文件均未改变。

- 赤城：同一套十年式双联外观分露天与隔烟罩两件；舷炮采用带帆布套的独立插入件。对照 [Fujimi 赤城产品资料](https://www.fujimimokei.com/item/items/4968728461335/sp/) 与其成品模型的[露天](https://schizophonic9.com/re4/next_akagi029.jpg)、[隔烟罩](https://schizophonic9.com/re4/next_akagi041.jpg)、[帆布套](https://schizophonic9.com/re4/next_akagi037.jpg)近照。只采可见大形，隔烟罩不是换皮，平台与舰壁不进资产。单件不绑定赤城展示舰。
- 美军早期航母：约克城 CV-5 的 5 英寸/38 露天基座对照[船厂 19-N-17439 原照](https://www.navsource.net/archives/02/020542.jpg)；列克星敦 CV-2 的 5 英寸/25 早期露天基座对照[海军档案 80-G-16805](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g10000/g16805c.htm)。注意 [珊瑚海时期 CV-2 已拆掉原双联 8 英寸炮塔](https://www.history.navy.mil/our-collections/photography/wars-and-events/world-war-ii/battle-of-coral-sea/battle-of-the-coral-sea--events-of-8-may-1942/uss-lexington-underway--8-may-1942/80-G-16569.html)，不把较早外观列为当前展示版本缺件。
- 从加贺、飞龙、翔鹤等舰拆出简模，供单件校形。尤其是盖罩版本、舷侧双联与桥侧轻炮仍要对照近照校形；只有简化外形的件不冒用已定型的历史炮架身份。
- 当前检索索引验证了大和、武藏、加贺、飞龙、翔鹤五艘的现有游戏展厅。索引来自场景内真实实例，或明确对应的展示位与源场景；不把同名试验件或资料确认但尚未装进展厅的资产混入结果。舰名检索结果不是战争时期实舰配置表。
- 对 39 艘既有展示舰复跑展示回归，11 艘静态展厅仍须按舰别资料单独核对。本轮新做的赤城、约克城、列克星敦部件因此可在全库按型号或资产名找到，但不计为当前展厅已摆放。后续重点为其余航母早期轻炮机枪底座、各舰个别护罩、深弹架等甲板附件与剩余简模校形。纯武器外观与宿主装配验收分开。

回归：`test_naval_armory.gd` 覆盖 66 场景加载与独立摆放、基准面、可见外观端点、独立姿态以及五舰中英文别名和研究件排除。`test_archive_gun_rigs.gd` 验证既有 39 艘展厅未受影响。


## 重建门槛

- 66 个记录中，16 件是独立重建后的外观候选；49 件来自现有展件的裁切，一律归参考档；1 件是研究候选，也归参考档。之前标为可摆放的 10 件裁切件也降为参考。资产总记录和加载测试通过不是制作完成量。
- 不能靠改标签让旧网格变成正式件：裁切来源与状态必须同时满足准入规则才进默认视图。以后同型件复用重建版本；异型不要靠通用简模冒充。重建后先验外观比例、关键形体、安装面及独立活动件，再安排宿主试装；本次只隔离参考件，不宣称这 16 件通过舰上安装验收。
- 原展示舰资料、参考件、可复现的来源、舰船场景和战斗逻辑全保留。没有开始换装。

## 加贺独立舷炮外观重建
- 独立外观登记为 `jp_kaga_203mm_rebuilt`，原裁切件继续只存在于参考档，实际舰体的装配索引没有改。
- [海军历史与遗产司 NH 75484 舰尾档案照](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-75000/NH-75484.html)用于判断舰尾外观语境；[Fujimi 成品模型舰尾斜视](https://stat.ameba.jp/user_images/20150428/18/fujimi-co/a8/d1/j/o0800053413289873326.jpg)用于辨认可见罩壳的大形。后者为模型参考，不宣称得到实舰细节、测绘或装配证据。仅制作游戏用圆顶罩壳、凹位和外露轮廓，不包括舰壁或实际操作结构。
- 仅验收独立预览；不改舰船，也不开展换装、战斗或数据调整。

## 长门独立外观重建
- 新增长门 41 厘米双联与 14 厘米单装舷炮两件游戏展示模型；保留旧裁切记录，未更改舰船场景或实际展品索引。
- [1945 年长门原照 80-G-374671](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g370000/g374671c.htm)可辨前部主炮大形；以 [1944 年构型的 Fujimi 成品示例](https://high-geared.com/ijn-battleship-nagato1944-fujimi700-finished/)的第 03、04、07 图辅助看斜前、斜后及舷侧外观。采用主炮壳的低宽轮廓、斜前脸、帆布套和舷侧单装的低位半圆外形；不据成品示例推定 1945 年舷炮数量、位置或细节，不复刻武器内部。
- 用 Godot 原生独立资产库检查两件的斜前与斜后外观、预览姿态及互相独立的实例。展示模型已复核，舰上适配与整批质检没有完成。

## 日军舰载独立外观补齐：巡洋舰、金刚、驱逐舰和轻炮
- 新做游戏外观：高雄、利根 20.3 厘米双联分别建模，不因同口径判定能复用；阿贺野 15.2 厘米双联、金刚 35.6 厘米双联、雪风 12.7 厘米 C 型双联、九六式 25 毫米露天双联、25 毫米开放防盾双联和三联、十年式 12 厘米单装大鹰露天型。另有一个通用不透明甲板罩壳，仅装饰，不是四联装备的等价件。
- 重型外观参考 [Aoshima 高雄](https://www.aoshima-bk.co.jp/en/product/4905083203408/)、[利根原照](https://commons.wikimedia.org/wiki/File:Tone_1942.jpg)、[Tamiya 利根后期模型](https://tamiya.com/japan/products/78024/index.html)、[阿贺野近照](https://commons.wikimedia.org/wiki/File:Agano_twin_turrets_closeup_300px.jpg)、[金刚 NH 90512](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-90000/NH-90512.html)、[金刚成品模型](https://www.modellmarine.de/index.php/modelle/89-cmentzel/2671-schlachtkreuzer-kongo-fujimi-1700-von-christoph-mentzel)和[雪风 NH 73052](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-73000/NH-73052.html)。档案限于照片中可见大形，不据模型厂照片推定所有晚期舰的架型和装配。
- 轻炮参考 [FineMolds 露天型](https://www.finemolds.co.jp/WA/WA21-23.html)、[开放防盾型](https://www.finemolds.co.jp/WA/WA24-25.html)、[大鹰无遮罩型](https://www.finemolds.co.jp/WA/WA44-45.html)。开放防盾和隔烟圆罩不作等价；[Nauticos 加贺报告](https://nauticos.com/ijn-carrier-wreckage-identification-analysis-report/)只支持后部双联的大类，不用来认定项目展位。
- [旧展件对照表](../../data/naval/jp_armory_coverage.json)覆盖 22 条日军参考记录：外观库有对应件 11 条、仍须核具体变体或只有装饰替代 10 条、和资料不符而未分配 1 条。数的是记录不是型号，不表示实舰装配验收。翔鹤隔烟罩、飞龙旧轻炮组、瑞凤独有附件等没有凭猜测补成已完成。
- 未修改现有舰船、战斗数据或展品装配索引。

## 航母罩壳补作及独立质检
- 新增两件非功能展示外观：八九式露天局部上盖型，与翔鹤资料支持的低圆形隔烟罩型。前者以 [FineMolds WA31](https://www.finemolds.co.jp/WA/WA30-31.html) 的成品外观区分弧形局部顶盖和两侧小舱；后者以 [Fujimi 翔鹤开战型](https://www.fujimimokei.com/item/items/4968728433691/sp/) 的型号区分和 [Tamiya 同舰模型](https://www.tamiya.com/english/products/31213/index.html) 的外部造型为依据。不把局部上盖、开放防盾与整罩用同一个标签，也不说明实舰安装位置。
- [Fujimi 飞龙资料](https://www.fujimimokei.com/item/items/4968728433073/sp/)明确区分三联与无盾双联。飞龙旧三联仍按三联关联现有新件，不再误作双联替代。[Nauticos 加贺报告](https://nauticos.com/ijn-carrier-wreckage-identification-analysis-report/)支持露天双联大类，未用于验证游戏位置。对照表有独立外观可供核对 15 条、候选 7 条；这是类型层覆盖，不是历史装备清单。
- 加贺带罩件、翔鹤小口径具体罩形仍缺足够的对照；翔鹤小圆罩草稿未入库。[瑞凤实舰空照](https://commons.wikimedia.org/wiki/File:Japanese_Aircraft_Carrier_Zuiho.jpg)仅能确认大轮廓，独有附件未定稿。
- 独立复核覆盖历史用词、罩壳接合、前后轮廓与预览姿态、旧件/新件区隔及 22 条参考记录唯一性。不更改舰船、实舰配置或游戏逻辑。

## 加贺罩型复用与阿贺野级专用外观
- [Fujimi 加贺中途岛外观](https://www.fujimimokei.com/item/items/4968728433622/sp/)和[翔鹤开战外观](https://www.fujimimokei.com/item/items/4968728433691/sp/)都把同系列罩型列为带隔烟罩 A1 改2。加贺旧带罩记录因此关联现有航母圆罩游戏资产，避免重复造模；两舰的展品和安装关系不更改。
- 独立补作阿贺野级九八式 8 厘米双联的外观。型号依据 [Fujimi 阿贺野](https://www.fujimimokei.com/item/items/4968728433264/sp/) 和 [Hasegawa 模型厂公布的套件记录](https://www.hasegawa-model.co.jp/hsite/wp-content/uploads/2014/08/nr1409.pdf)。以同一套件的[包装成品外观插图](https://hs-tamtam.co.jp/images/public/products/4967834400894.jpg)保留较低的前肩与紧凑抬高的后罩。非测绘、无内部或功能，不把秋月的 10 厘米外形缩小来冒充。
- 22 条日军旧展件有 16 条找到可复核独立外观、6 条仍是待核候选。晚期利根资料只作类型交叉对照；不借晚期定稿项目中 1942 年的展位。舰船和战斗数据未改。

## 剩余六项逐项复核
- 秋月和长门的两条旧轻炮现在关联同一个九六式露天双联独立外观，粒度为外观家族。[秋月试航原照](https://commons.wikimedia.org/wiki/File:Akizuki.jpg)只支持早期露天轻件大形，结合[竣工期模型](https://www.fujimimokei.com/item/items/4968728451336/sp/)及[早期型号资料](https://dokumen.pub/imperial-japanese-navy-destroyers-1919-1945-2-asashio-to-tachibana-classes.html)判断家族；[长门1944年10月的厂家资料](https://www.fujimimokei.com/item/items/4968728433660/sp/)明列九六式双联。实舰照片与厂家模型均不等于本项目的装配验收。这两条未造重复网格，旧记录未改为可用。
- 利根两件依然待核。舷侧用早期成品模型记录及晚期厂家型号信息交叉比较，但未查询到能同时验证1942年与具体盖型的照片。桥侧未从1942年的原照区分小型双联的具体子型。
- 翔鹤小口径罩不能直接归到现有开放防盾，厂家只支持带盾/不带盾大类；旧驱逐舰设备的通用外壳仍是装饰，不能按等价件结案。四条均不进入装舰范围。22 条中 18 条有对应独立外观，4 条仍待核；瑞凤专用附件另列。

## 利根 1944 舷侧双联外观
- 基于 [Fujimi 利根 1944 套件](https://www.fujimimokei.com/item/items/4968728433974/sp/)对 A1 改1的分型说明与 [Tamiya 成品近照](https://tamiyashop.jp/img/goods/2/78024_2.jpg)、[另一舷整体照](https://tamiyashop.jp/img/goods/4/78024_4.jpg)，重建两侧护壳的紧凑弧顶及露天中部。只建非功能游戏外壳和展示表面；不复制比例模型几何，不套用航母全罩或通用上盖。
- 新件有 1944 标签，利根舰体旧展件为 1942 代表外观，不能用新件给旧展位定稿。四条待核记录不调整为已确认，另一个桥侧小件及翔鹤小口径罩未得到可验证历史外形。
- 原生 Godot 单件检查与既有舰船展示回归，不更改舰船及其装配数据。
- 航母轻炮另补了九六式三联低隔烟罩的独立游戏外观，参考 [MUYI 罩壳 A 的厂家彩图](https://www.hobbyeasy.com/upload/suppliers/VIVAN/MU-R350078.jpg)（现成模型照片只作外轮廓，不复用几何）。[翔鹤厂商品说明](https://www.fujimimokei.com/item/items/4968728600512/sp/)没有将本舰带盾小件细分到该罩壳，故仍只列为对照，和大和的圆罩即便近似也不当作相同。

## 金刚舷炮外观与同型复用检查
- 金刚 15.2 厘米单装舷炮另做独立的简化外观，区别于长门舷侧单装和加贺圆顶插入件。以 [Fujimi 最终期金刚（1944）](https://www.fujimimokei.com/item/items/4968728433950/sp/) 区分年代；[成品模型舷侧](https://schizophonic9.com/re4/fujimi_350kongo_f028.jpg)、[另一近角度](https://schizophonic9.com/re4/fujimi_350kongo_f030.jpg)用于辨认低平舷面与短罩的外部视觉特征。独立展示的背板为封闭的游戏展件，不是实舰舷壁复刻；不判断1944具体点位与数量，不更改1938版金刚整舰。
- 利根1944年10月另据同舰厂家资料记录九六式单装外观家族的复用，不新增重复网格；这不是对1942年旧桥侧双联的确认。瑞凤新加有明确日期的原照与同年成品来源，但不足以判定专用小件子型。
- 仍有四条原参考记录没有达到精确换装门槛；舰上隔离与装配没有执行，也未更改战斗逻辑。

## 日军独立外观收尾
- 在 Godot 的独立资产库开启「日军独立外观 · 收尾对照」，可逐件切换四条尚未落实到实舰配置的旧展件，查看已经处理好的游戏外观和各自边界。关闭后仍可照常按型号或已验证的展舰配置搜索。
- 利根舷侧采用上轮独立制作的 1944 年款作为新版展示外观，不替换 1942 年旧位；利根舰桥轻炮显示通用双联，翔鹤显示通用航母低罩，二者标明仅对照，不标为本舰确认配置。
- 旧驱逐舰装备不纳入换装，重制通用封闭装饰罩。看得见实心罩壳、凸缘和束带，不设武装部件、操作控制、运动轴或舰上挂载。旧展件保留在参考档，不另造一个貌似精确的替代武装。
- 「游戏外观选择」和「历史档案对应」分开登记。四条作为独立展厅可核对的选择已处理，不宣布原档历史问题解决；舰船、地图和战斗仍保持原样。

## 独立轻件外观精修
- 通用九六式双联展示件改用倒角外形、高低分层与较平顺的圆形底座。使用相同通用轮廓的开盾双联同步继承，不动已在舰上的模型。
- 航母通用低罩用一体过渡的圆弧顶与正面边缘，去掉此前突出的椭球拼接。只校游戏外观，不改变翔鹤原档仍未确认的结论。
- Godot 正反斜视复核通过，独立展厅 1594 项、现有 39 艘展示舰回归 1942 项均无失败。

## 利根与翔鹤照片补核
- 利根：打开了 [1942 年 8 月空照 80-G-88024](https://commons.wikimedia.org/wiki/File:Aerial_view_of_Japanese_cruiser_Tone_during_the_Battle_of_the_Eastern_Solomons,_24_August_1942_(80-G-88024).jpg)、[1940 年远距侧照](https://commons.wikimedia.org/wiki/File:Tone-194009.jpg)原图与 [1942 年侧照](https://commons.wikimedia.org/wiki/File:Tone_1942.jpg)原图。空照只支持船体大形；两个近黑侧面的旧展示小件依然没有可判读的盖型或子型。没有把已有的 1944 部件重标为 1942。
- 翔鹤：查看了 [NH 73066 竣工日侧照](https://commons.wikimedia.org/wiki/File:Aircraft_carrier_shokaku_h73066.jpg)和 [1942 年的局部照片](https://commons.wikimedia.org/wiki/File:Shokaku_Coral_Sea_battle_damage_9.jpg)。前者舷侧局部过暗，后者清楚的部分是别处；只记录来源和排除理由，不将通用低罩提升为翔鹤实舰外观。
- 这轮未提升任何精确换装判定，舰上数据不变；仍将独立模型、通用对照和装饰件分开。

## 暂缓的四条缺口

本批 22 条旧档中，18 条已有对应独立外观。以下四条按用户要求跳过并暂缓，保留原来各自的候选、来源和展示用途。它们不计入已确认，不用通用件换装，也不安排自动追查。

- 缺能确认利根 1942 年舷侧罩型的同舰近照；已有 1944 版独立外观。
- 缺能辨认利根 1942 年舰桥轻炮子型的同舰近照；通用双联仅对照。
- 缺能辨认翔鹤小口径三联具体罩型的同舰近照；通用低罩仅对照。
- 缺可核对的独立展示外观；现有通用封闭罩仅为装饰，不作武装替代。
