# 海军武装独立资产库

状态：舰队首批已实现，按独立资产验收；现有舰船暂未批量换装。目录范围是项目内现有美日舰种，不把同口径不同炮架混为一件，也不把仅一艘舰使用的炮排除。

## 使用

- 打开 `res://showcase/naval_armory/armory.tscn`，可按型号、类别检索，独立预览回转与俯仰。不可俯仰的甲板道具不提供俯仰。
- `data/naval/armory_catalog.json` 记录 ID、外观场景、来源、虚拟展示炮口数及状态。全部可直接拖进或实例化到任意父节点。根节点在可见安装面，局部 -Z 向前，`Traverse` 为回转。若该资产有俯仰，则相应节点在其下；独立管组的源组件保留多个节点。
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
