# 德国舰船展厅扩充

现版展品采用[三国统一涂装](NATIONAL-PAINT.md)。照片中的颜色差异仅作资料记录。

2026-12-12 · Godot 4.7.2 Stable · Compatibility

[德国清单](../references/fleet/2026-12-12-de-ship-appearance-readiness-zh.csv)现有 24 艘。保留 DE01 至 DE12 的模型和编号，新增 2 艘老式战列舰、7 艘巡洋舰和 3 艘驱逐及护航舰。按已有国别和舰种归档，不纳入未完工的齐柏林伯爵号。美国和日本的 105 艘不变。

在 [Godot 静态展厅](../../showcase/static_fleet/editions.tscn)按 F6 运行，按 PageUp 可从第一艘回到队尾的美洲豹号。[等比例总览](../../showcase/static_fleet/fleet_display.tscn)按 3 看德国，按 0 返回全览。德国分图在同一米制比例下排成七行，改变各舰横向和纵向位置，保持水线高度及比例不变。图集支持用德文舰名、中文别名或展厅编号查找，网址后附 `?country=de#de18` 可直接看埃姆登号。

## 新建展舰

日期代表本项目采用的唯一外观时期。长度是[登记舰壳长度](../../data/visual_catalogs/all_exteriors.json)，用于统一游戏尺度。照片支持的局部、不同阶段的差异、参考来源和推定部分写入[逐舰复核表](../references/fleet/exterior-review.json)。

| 编号 | 展舰 | 时期 | 长度（米） | 外观依据及限制 |
|---|---|---|---:|---|
| DE13 | 石勒苏益格-荷尔斯泰因 | 1940-04-09 | 127.6 | A · 档案 101II-MN-1002-07A 核对直艏及前桥。侧照片年代有分歧。 |
| DE14 | 西里西亚 | 1939-09 | 127.6 | A · 档案 101II-MN-1585-09A 后景为本舰。NH 50194 俯照按馆藏所记 1938 年处理。 |
| DE15 | 舍尔海军上将 | 1942-02 | 187.9 | A · 以改装后远景核对桥楼。早期高塔未沿用。 |
| DE16 | 吕措夫 | 1942-06-11 | 187.9 | A · NH 110848 可见甲板和舰艏。原名德意志，与更名后合为一项。 |
| DE17 | 布吕歇尔 | 1940-04-08 | 205.9 | A · 档案 101II-MO-0683-07 的前景是拍摄平台埃姆登号。仅取远处轮廓。 |
| DE18 | 埃姆登 | 1941 年夏末 | 155.1 | B · NH 80887 转印可辨舷侧折线，背舷图形和颜色待核。 |
| DE19 | 柯尼斯堡 | 1940-04 | 174.0 | A · NH 80979 卑尔根俯拍与 NH 80970 早期艉斜照相互参照，未锁定具体日期。 |
| DE20 | [卡尔斯鲁厄](../references/fleet/checks/de20-angle.webp) | 1940-04 | 174.0 | B · 按[1939 年改装后侧照和年表](https://www.kbismarck.com/karlsruhe.html)校核后桅、改短的后烟囱和前后烟囱帽。1940 年 4 月涂装为近似。 |
| DE21 | 莱比锡 | 1939 年 | 177.0 | B · 运河档案原题未列舰名，结合早期侧照采用单座宽烟囱。 |
| DE22 | Z4 理查德·拜岑 | 1937 年 | 119.0 | B · DVM 10 Bild-23-63-25 中白色 11 靠近舰桥，展厅仍按 Z4 检索。 |
| DE23 | Z39 | 1945-09-12 | 127.0 | B · 波士顿照片组，按移交后状态展示。 |
| DE24 | 美洲豹 | 1934 年 | 92.6 | B · DVM 10 Bild-23-63-36 显示 JR 舷字和烟囱高差，背舷仅作近似。 |

德国 24 艘中 A 级 16 艘，B 级 8 艘。分级反映证据条件。即使有明确日期和本舰照片，背舷、遮挡区、水下曲线、材质与颜色也有推定。模型限于静态美术展示，尚未逐舰通过历史外观验收，未改动战斗编队和默认港湾入口。

## 交叉核对与处理

- [德意志级的换艏记录](https://en.wikipedia.org/wiki/Deutschland-class_cruiser)与[吕措夫舰历](https://en.wikipedia.org/wiki/German_cruiser_Deutschland)对照。舍尔和吕措夫均采用换艏后的 187.9 米，保留各自的桥楼和烟囱轮廓。[布吕歇尔德文资料](https://de.wikipedia.org/wiki/Bl%C3%BCcher_(Schiff,_1939))与[英文正文](https://en.wikipedia.org/wiki/German_cruiser_Bl%C3%BCcher)对照后，采用换艏后的 205.9 米。
- [卡尔斯鲁厄改造记录](https://de.wikipedia.org/wiki/Karlsruhe_(Schiff,_1929))列出增宽后的 16.6 米。早期 [NH 98277](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h98000/h98277c.htm) 和 [NH 99643](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h99000/h99643c.htm) 用于对照轮廓，不能独立确认 1940 年细部。
- [埃姆登侧影](https://upload.wikimedia.org/wikipedia/en/2/20/German_cruiser_Emden_NH_80887.jpg)可见明暗折线。该特征只在照片说明中保留。Z39 采用 [NavSource 波士顿系列](https://www.navsource.net/archives/05/939.htm)中 9 月 12 日的两张照片，另将 8 月的 NH 75374 标作较早参照。

## Godot 实景抽查

| 石勒苏益格-荷尔斯泰因 | 吕措夫 | 埃姆登 |
|---|---|---|
| ![DE13](../references/fleet/checks/de13-angle.webp) | ![DE16](../references/fleet/checks/de16-angle.webp) | ![DE18](../references/fleet/checks/de18-angle.webp) |
| 柯尼斯堡 | Z39 | 美洲豹 |
| ![DE19](../references/fleet/checks/de19-angle.webp) | ![DE23](../references/fleet/checks/de23-angle.webp) | ![DE24](../references/fleet/checks/de24-angle.webp) |

## 复建和验证

[三国图集说明](FLEET-117.md)列出导入、回归、总览、逐舰截图和 HTML 生成命令。德国新增场景在 [models](../../scenes/ships/fleet_studies/models) 内按舰分开保存。[船壳和涂装](../../scenes/ships/fleet_studies/german_profile.gd)与[舰桥、桅杆和艇架](../../scenes/ships/fleet_studies/german_exhibit.gd)共用原展厅的静态网格接口。

可在仓库根目录导出这 12 艘的 GLB。文件仅含可见的静态网格和材质。各视图使用同一份模型数据。

```sh
python3 tools/verify.py --owner Fleet --timeout 360 godot -- --headless --audio-driver Dummy --script res://tools/fleet_review/export_studies.gd -- "$PWD/.local/de-studies" --palette de13 de14 de15 de16 de17 de18 de19 de20 de21 de22 de23 de24
```

- Godot 的展厅检查通过 6,333 项，等比例总览通过 4,300 项，含国别切换、缩放和还原。129 艘舰的登记长度与场景实测吻合。
- 新增 36 张视图，三国图集共 387 张逐舰图和 5 张总览。脚本检查了所有切换、国别筛选、德国别名、图像边缘和重复内容。
- 12 份 GLB 均通过 Khronos glTF Validator 2.0.0-dev.3.10 校验，错误和警告均为零。用内嵌调色板保留颜色，另核对法线、船壳长宽与场景实测值。查看器的灯光和材质表现可能有差异。
