# 三国统一涂装

2026-12-12 · Godot 4.7.2 Stable · Compatibility

美、日、德各用一套游戏配色。照片与年表仍用于核对舰机身份、轮廓、比例和时期。模型保留国籍标志、舷号、机号与必要的甲板标线。展厅每个型号只展示已经选定的一版。

| 美国 · 54 艘舰、11 型飞机 | 日本 · 51 艘舰、10 型飞机 | 德国 · 24 艘舰、12 型飞机 |
| --- | --- | --- |
| ![衣阿华号](../references/fleet/checks/us03-angle.webp) | ![大和号](../references/fleet/checks/jp02-angle.webp) | ![俾斯麦号](../references/fleet/checks/de01-angle.webp) |
| 海军蓝灰舰体与蓝灰甲板 | 深灰舰体与暖木色甲板 | 浅钢灰舰体与灰褐色甲板 |
| ![F6F-5](../references/aircraft/checks/US-A02-angle.webp) | ![A6M5a](../references/aircraft/checks/JP-A01-angle.webp) | ![Fw 190 D-13](../references/aircraft/checks/DE-A05-angle.webp) |
| 深蓝上表面、浅蓝灰机腹 | 深绿上表面、暖灰机腹 | 灰绿双色上表面、浅灰蓝机腹 |

## 看效果

- 在 Godot 打开[海空展厅](../../showcase/archive_gallery/inspection.tscn)按 F6。F5 仍进入原有港湾。
- 运行[图册生成命令](TRI-AUDIT.md#复查命令)并传入飞机测量文件。打开生成目录中的 `colours.html`，每列可各选一艘舰和一型飞机，顶部同步切换斜视、侧视、俯视。点击图片进入同一视角的单项资料。
- 单项图独立取景。请用图册下方的等比例总览比较舰船大小。飞机编号由展厅分配，GLB 不含动态编号。

## 如何调整

[国别色板](../../scripts/presentation/models/national_paint.gd)同时供模型、GLB 烘焙和对照页取色。改动后重新生成渲染图、GLB 及图册。舰体和甲板分别使用 `hull`、`deck`。飞机上表面、下表面和框架分别使用 `top`、`underside`、`frame`。德国飞机共用 `shade` 作为第二种上表面颜色。船底与水线为三国通用色。

旧场景的材质和新场景的顶点色使用同一组 sRGB 基色。保留甲板板缝、曲面明暗和玻璃反光。避免在给顶点赋值前重复转到线性空间，否则部分飞机会显著偏暗。[表面光泽](../../scripts/presentation/models/archive_finish.gd)仍由独立的材质处理步骤控制。

## 复核结果

| 范围 | 结果 |
| --- | --- |
| [材质与实际网格取色](../../tests/model_audit/test_archive_finish.gd) | 129 艘舰、34 个飞机源场景通过。旧版零战只用于兼容检查。 |
| [舰船外观](../../tests/model_audit/test_fleet_editions.gd) | 101 个研究模型和 28 个早期场景，名单与尺度检查通过。移除逐舰配色字段，仍检查西姆斯号舷号等识别标记。 |
| [机号遮挡](../../tests/model_audit/test_aircraft_markings.gd) | 33 型在展飞机共 66 个正侧面，最低可见率 98.04%。该项只测遮挡。 |
| [逐项记录](TRI-AUDIT.csv) | 387 张舰船视图、198 张飞机视图、5 张等比例总览。另检查旧版零战的 6 张回归图。 |
| 图册与 Web 包 | 对照页 6 个选择器覆盖 162 项、486 个图片与展品链接组合。Godot 原生读取 Web 包并检查 972 个取景预设，未在浏览器实测 WebGL。 |
| 模型文件 | 延续原下载范围，主图册附 8 个 GLB。连同德国独立包共 29 个不同的 GLB，通过格式校验，Godot 与 Blender 回读 588 个带贴图的网格。 |

本轮检查覆盖展厅外观和导出结果。不同查看器的灯光与色彩管理会影响最终观感。
