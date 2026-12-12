# 美、日、德海空模型复查

2026-12-12 · Godot 4.7.2 Stable · Compatibility

[海空展厅](../../showcase/archive_gallery/inspection.tscn)按 F6 打开，依次选择国家、军舰或飞机、具体展品。左键旋转，右键平移，滚轮缩放，方向键切换，V 切换视角，R 恢复取景。F5 仍进入港湾。另有[逐项测量记录](TRI-AUDIT.csv)和[军舰等比例总览](../../showcase/static_fleet/fleet_display.tscn)。

| 国家 | 军舰 | 飞机 | 合计 | 导出资源包原生截图 |
|---|---:|---:|---:|---|
| 美国 | 54 | 11 | 65 | [埃塞克斯号](../references/fleet/checks/US01.webp) · [F4U-1A](../references/aircraft/checks/US-A06.webp) |
| 日本 | 51 | 10 | 61 | [雪风号](../references/fleet/checks/JP03.webp) · [Ki-43-II](../references/aircraft/checks/JP-A06.webp) |
| 德国 | 24 | 12 | 36 | [俾斯麦号](../references/fleet/checks/DE01.webp) · [Me 262 A-1a](../references/aircraft/checks/DE-A12.webp) |
| 合计 | 129 | 33 | 162 | 每件展品六个取景预设 |

[清单](../../data/visual_catalogs/all_exteriors.json)中的 163 个源场景都经过加载和材质检查。每艘舰及每个机系只展出现有较晚的一套。按舰号区分同名异舰。零战展示五二型甲，二一型保留场景和原机号预留位，标记为已替代，避免旧引用失效。机号是展厅分配的识别号。

当前图册和导出模型已换用[三国统一涂装](NATIONAL-PAINT.md)。下列史料保留用于核对外形与年代。文中的“本轮复核”筛选项仍对应这 10 项单独的外形复查。

## 第二轮复核

在图册中选“本轮复核”，可查看下表 10 项。8 项更新了静态外观，另 2 项通过透明底复核。[照片记录](../references/fleet/exterior-photos.json)保存了 6 艘舰所用的 12 张影像的来源、尺寸、文件指纹和局限。重复刊载、裁切和同一馆藏的不同角度不算多次独立定年。

| 模型与实景图 | 修改或核查结论 | 采用的依据与局限 |
|---|---|---|
| [US09 巴尔的摩](../references/fleet/checks/us09-side.webp)、[US10 阿拉斯加](../references/fleet/checks/us10-side.webp) | 两处疑似断缝均为浅色高光被误判为背景。保留网格，新增透明底回归。 | 同一台相机、同一组模型换透明底重绘，在编码前用半覆盖阈值检查局部像素的上下左右连通。仅证明该视角的剪影连续。 |
| [US23 西姆斯](../references/fleet/checks/us23-side.webp) | 保留舷号 409，改用美国统一蓝灰。 | [诺福克 1941-12-16 合照](https://www.navsource.net/archives/05/409.htm)的底片题注明确左边为拉塞尔号。[年表](https://www.shipcamouflage.com/sims_class.htm)仅供查阅历史涂装。 |
| [JP10 加贺](../references/fleet/checks/jp10-angle.webp) | 重绘飞行甲板外缘与右舷连续下弯的椭圆烟囱。 | [NH 73060 与 NH 75483](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/sh-fornv/japan/japsh-k/kaga.htm)配合[斯塔林湾远照](https://commons.wikimedia.org/wiki/File:KdB_Staring_Bay1942_1_copy.png)及[到港记录](https://www.combinedfleet.com/kaga.htm)。排除 80-G-701869 沙盘，1942 年 6 月局部细节有推定。 |
| [JP30 扶桑](../references/fleet/checks/jp30-angle.webp) | 调整塔楼各层错位、桅顶、烟囱及前后建筑的高差，保持正浮。 | [1941-04-20 吴港试验照](https://commons.wikimedia.org/wiki/File:Fuso_flooding_test.jpg)转印页列出图录第 135 页。未直接取得图录原页，试验时的船体倾斜不写进模型。 |
| [JP48 时雨](../references/fleet/checks/jp48-side.webp) | 前烟囱双斜纹直接沿曲面分色，调整前后烟囱及桅高。 | [美国海军博物馆册页](https://www.flickr.com/photos/national_museum_of_the_us_navy/26988177885/)上图标 1938 年 7 月。[1939 年转印](https://commons.wikimedia.org/wiki/File:IJN_DD_Shigure_in_1939.jpg)与上图同源，说明也标明日期存疑。以册页为准。 |
| [JP49 霞](../references/fleet/checks/JP49.webp) | 改用本舰资料，调整舰桥、桅杆和烟囱比例。实测全长 118.000 米，水线长 115.000 米，宽 10.386 米。 | [1940 年编队全图](https://commons.wikimedia.org/wiki/File:Japanese_destroyers.jpg)与裁切只计一次，另核对[训练照](https://commons.wikimedia.org/wiki/File:BarKQk3.jpg)及[1944 年双舰远景](https://commons.wikimedia.org/wiki/File:FOmq_JcaIAA2Wgs.jpg)。[日文资料](https://ja.wikipedia.org/wiki/朝潮型駆逐艦)列全长 118 米，[英文资料](https://en.wikipedia.org/wiki/Asashio-class_destroyer)为 118.3 米。采用日文值。 |
| [DE20 卡尔斯鲁厄](../references/fleet/checks/de20-angle.webp) | 保留 16.6 米宽的改装后舰体，重做两烟囱高差、帽缘与后桅。 | [改装后侧照和年表](https://www.kbismarck.com/karlsruhe.html)与[德文记录](https://de.wikipedia.org/wiki/Karlsruhe_(Schiff,_1929))相互对照。照片不能确定 1940 年 4 月的精确色彩。 |
| [DE-A05 Fw 190 D-13](../references/aircraft/de_archive/checks/DE-A05-angle.webp) | 修整舱罩弧线、风挡分框、机鼻，采用统一灰绿涂装。 | [2013 年原图说明](https://commons.wikimedia.org/wiki/File:Fw-190_D-13_%22Yellow_10%22.JPG)列出 D-13/R11、836017 和“黄 10”，另有[2012 年后斜照](https://commons.wikimedia.org/wiki/File:Focke-Wulf_Fw_190_D-13_%22Dora%22_(8095567611).jpg)。移除旧 D-12 文件及 D-9 旁证。 |
| [DE-A08 He 111 H-20](../references/aircraft/de_archive/checks/DE-A08-angle.webp) | 机鼻玻璃与机身共用曲面，校正顶部蒙皮、两组侧窗及机号反差。 | [馆方机史](https://www.rafmuseum.org.uk/blog/how-an-american-saved-our-german-heinkel-he-111/)确认 701152 为 1944 年 H-20 运输用途个体。按有实物记录的晚期量产型选一套外形。后续分支与交付顺序见[选版说明](../design/german-aircraft.md)。 |

## 第一轮修正与复核

- **12 艘美国航母**。共用的甲板吊机随舰岛外伸，造成底部脱离甲板。将脚点移回飞行甲板边缘，给两艘长烟囱舰留出空间，逐个检查底部轮廓与甲板三角面接触。涉及 US01、04、13、15–18、25–29。见[俯视图](../references/fleet/checks/us01-top.webp)。这些调整只修正游戏几何，落点仍为简化外观。
- **8 型共用桨叶模型**。依据各机现有整流罩的网格调整桨叶根部，逐片验证相接。覆盖 F4U-1A、P-38J、FM-2、PBY-5A、Ki-43-II、Ki-61-I、D3A1、B5N2。见[F4U 侧视](../references/aircraft/checks/US-A06-side.webp)。
- **日机局部悬空**。以实际翼面和机身轮廓修正 [Ki-43 主起落架](../references/aircraft/checks/JP-A06-front.webp)和 [Ki-61 尾轮](../references/aircraft/checks/JP-A07-side.webp)等处的衔接。复核两型的左右两侧与尾部。D3A1 和 B5N2 的天线杆按各自蒙皮取点。
- **9 型机号**。调整 [B-25J](../references/aircraft/checks/US-A01-side.webp)的反差和位置，将 [P-38J](../references/aircraft/checks/US-A07-side.webp)机号移到左右尾梁外侧。P-51D、G4M1、B6N2、Ki-43-II、D3A1、[B5N2](../references/aircraft/checks/JP-A09-side.webp)和 [Me 262](../references/aircraft/checks/DE-A12-side.webp)避开识别带、机翼或机体遮挡。33 型共 66 个正侧面逐面比较单独绘制数字和有机体遮挡时的可见像素。全部超过本轮设定的 97% 回归阈值，最低约 98.04%。这个指标不衡量斜视遮挡和涂装反差。

## 外形证据的适用范围

本轮重新查看了美国航母的同期或近时照片，包括 [80-G-373816](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g370000/g373816c.htm)、[80-G-261904](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g260000/g261904c.htm)、[19-N-84312](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/n80000/n84312c.htm) 和 [80-G-66121](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g60000/g66121c.htm)。俯斜照和侧视照可核对甲板、舰岛和烟囱的大致相对位置，无法据此逐舰测出吊机的精确坐标。

飞机对照了 [Planes of Fame 的 F4U-1A](https://planesoffame.org/aircraft/plane-F4U-1A)、[Pima 的 Ki-43-IIb](https://pimaair.org/museum-aircraft/nakajima-ki-43/)、[Ki-61 地面前斜照](https://commons.wikimedia.org/wiki/File:Kawasaki_Ki-61-14.jpg)和[另一架 Ki-61 侧斜照](https://commons.wikimedia.org/wiki/File:The_Kawasaki_Ki-61_Hien_of_the_244th_squadron.jpg)。只用于机体及轮廓连续性比较。馆藏复原件、不同个体和未锁定批次的照片不确认具体时期的涂装。未能重新打开 NHHC 80-G-419957 的页面，未用作本次新增证据。

[逐舰证据表](../references/fleet/exterior-review.json)现有 94 艘能追溯到馆藏记录，35 艘主要参考转印或出版物。等级只描述来源，不能保证模型每一处均有同日影像支持。[德国飞机资料](../references/aircraft/de_archive/sources.json)另列拍摄个体和外观用途。

## 验证结果

| 范围 | 结果 |
|---|---|
| 129 艘舰 | 129 套不同的可见几何。均按命名的舰壳网格量取。舰长与项目基准的差值在 0.75 米和基准值 1% 二者中较大者以内，最大差值为施佩伯爵海军上将号的 0.40 米。三个国家的筛选、比例和返回总览后的原位恢复通过。 |
| 34 个飞机源场景 | 双侧编号、三位数和移除行为通过。港湾 21 个、全单位场景 12 个机号在重置后保持一致。33 型在展飞机的几何、镜头及交互检查通过。 |
| 原生图册 | 军舰 387 张，飞机含旧场景 204 张，像素内容无整图重复，未发现空图或触边。去掉旧版零战 6 张，交付 585 张，另附 5 张等比例图。局部细线会产生孤立像素，未将其一律判为悬空。 |
| Web 导出 | 独立临时工程只改启动入口和名称，保留主项目设置。核查 1,894 个包内文件的校验值、重映射、中文字体、目录、启动入口和加载大小。Godot 原生读取最终 PCK，162 项共 972 个取景预设通过，实际保存 12 张界面截图。嵌套的 iowa 子工程按引擎规则忽略。尚未在浏览器实测 WebGL。 |
| GLB 导出 | 主图册附 6 艘舰和 2 架飞机的新模型。含兼容的德国旧下载包在内，去重后共检验 29 份 GLB。Khronos 校验器报告 0 错误、0 警告。Godot 4.7.2 与 Blender 4.3.2 均能回读全部 588 个网格的内嵌贴图。17 艘舰共 796,452 个三角形的顶点、法线和索引在调色板转换前后一致。 |

范围限于静态游戏外观、展厅、机号和封装。未验收真实装备安装、飞行、战斗或对局编制。

## 复查命令

在已导入资源的项目根目录执行。渲染命令需要可用显示器。请使用空的输出目录，飞机全量渲染会额外保存供回归的二一型照片。

```sh
set -e
out="$(mktemp -d)"
python3 tools/verify.py --owner TriAudit --timeout 720 test \
  res://tests/model_audit/test_fleet_editions.gd \
  res://tests/model_audit/test_archive_finish.gd \
  res://tests/model_audit/test_aircraft_numbering.gd \
  res://tests/model_audit/test_german_aircraft.gd \
  res://tests/model_audit/test_aircraft_numbering_views.gd
python3 tools/verify.py --owner TriAudit --timeout 720 godot -- \
  --script res://tests/model_audit/test_aircraft_gallery.gd -- "$out/planes.json"
render_exhibit() {
  local script="$1"
  shift
  python3 tools/verify.py --owner TriAudit --timeout 720 godot --render -- \
    --audio-driver Dummy --script "res://tests/model_audit/$script.gd" -- "$@"
}
render_exhibit test_aircraft_markings
render_exhibit test_exterior_inspection "$out/native"
render_exhibit test_static_fleet "$out/review" png
render_exhibit render_fleet_editions "$out/review"
render_exhibit render_german_aircraft "$out/planes" --all
cp "$out"/planes/US-A*.webp "$out"/planes/DE-A*.webp "$out"/planes/JP-A0*.webp "$out"/planes/JP-A10-*.webp "$out/review/"
python3 tools/verify.py --owner TriAudit --timeout 720 godot -- \
  --script res://tools/fleet_review/export_studies.gd -- "$out/review/models" --palette \
  us23 jp10 jp30 jp48 jp49 de20 DE-A05 DE-A08
python3 tools/fleet_review/build.py "$out/review" "$out/review/static_fleet_dimensions.json" --aircraft "$out/planes.json"
```

图册入口为输出目录下的 `review/index.html`。三国对照页为同一目录下的 `colours.html`。可用 `?review=latest&view=side#jp48` 直接打开本轮复核列表的时雨号侧视图。只生成舰船图册时省略 `--aircraft`。德国飞机原有的独立生成命令和编号保持兼容。

在空白临时工程中验证图册附带的 8 份模型。该测试检查 Godot 回读后的材质，避免仅凭文件里有颜色数据就判断显示正确。

```sh
mkdir -p "$out/check"
cp "$out"/review/models/*.glb tools/fleet_review/check_imported_palette.gd "$out/check/"
printf 'config_version=5\n[application]\nconfig/name="Palette check"\n[rendering]\nrenderer/rendering_method="gl_compatibility"\n' > "$out/check/project.godot"
python3 tools/verify.py --owner TriAudit --project "$out/check" --timeout 720 godot -- --import
python3 tools/verify.py --owner TriAudit --project "$out/check" --timeout 720 godot -- \
  --script res://check_imported_palette.gd -- 8
```
