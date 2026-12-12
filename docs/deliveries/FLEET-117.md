# FLEET-117 三国舰船外观复核

现版展品采用[三国统一涂装](NATIONAL-PAINT.md)。照片中的颜色差异仅作资料记录。

2026-12-12 · Godot 4.7.2 · Compatibility

[规划舰展厅](../../showcase/static_fleet/editions.tscn)按美国、日本、德国和各自清单顺序显示 129 艘。按 F6 运行场景，PageUp 和 PageDown 切舰，V 切换艏斜、艉斜、俯视、侧视和正面。按 F5 仍进入港湾。展厅使用静态外观，不改变战斗参数、编队或港湾导出清单。

| 国家 | 航母 | 战列舰 | 巡洋舰 | 驱逐及护航舰 | 规划合计 | 新建时期场景 |
|---|---:|---:|---:|---:|---:|---:|
| 美国 | 19 | 13 | 13 | 9 | 54 | 46 |
| 日本 | 14 | 12 | 16 | 9 | 51 | 43 |
| 德国 | 0 | 6 | 12 | 6 | 24 | 12 |
| 合计 | 33 | 31 | 41 | 24 | 129 | 101 |

沿用项目的展厅分类。美日采用 12 月 3 日的[美国清单](../references/fleet/2026-12-03-us-ship-appearance-readiness-zh.csv)和[日本清单](../references/fleet/2026-12-03-jp-ship-appearance-readiness-zh.csv)。德国沿用 [ec37f69 的 12 艘在展名单](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69/docs/references/ships/german-static-gallery-review.md)，再补入 [12 艘德国舰](FLEET-DE24.md)，形成[德国 24 艘清单](../references/fleet/2026-12-12-de-ship-appearance-readiness-zh.csv)。未完工航母仍在范围外。归档国别按原建造国处理，Z33、T35、Z39 保留移交阶段。

## 每舰一个模型

按同一艘舰现有场景的最晚历史时期选取。同年同状态取已校正的模型。日期范围仅限项目已有场景，不把所有舰推到退役时。后续修改直接更新原 `fleet_key`，不得另加同舰展项。大黄蜂 CV-8 与 CV-12、列克星敦 CV-2 与 CV-16、黄蜂 CV-7 与 CV-18 分别为不同舰。

- [完整目录](../../data/visual_catalogs/all_exteriors.json)有 129 艘舰和 22 架飞机。规划展厅、完整展厅、等比例总览、美国分展厅与图集按相同舰号和时期取模。旧场景若仍由游戏、测试或其他资源依赖，保留其文件，不进入选舰列表。
- 原 143 个舰船条目中，25 艘有重复，共移出 26 个额外条目。德国扩充后共 101 艘用可编辑的研究场景，另 16 艘沿用美日独立场景、12 艘采用修整后的德国场景。年代变化的 15 艘均重新检查了模型和对应时期的参考资料。
- [逐舰记录](../references/fleet/exterior-review.json)的 `target_period` 仅保存最初研究清单原文，`scene_period` 是当前唯一展示时期。前者不再导出到图集。较早照片可供轮廓比较，单独记录无法确认的部分。不同裁切、同一底片的转印或生成图不作为独立照片。

| 已调整的舰 | 现用时期 |
|---|---|
| 克利夫兰、南达科他、宾夕法尼亚 | 1944 年 5 月、8 月、7 月 |
| 约克城 CV-5、列克星敦 CV-2、黄蜂 CV-7、西姆斯 | 1942 年 6 月、5 月、8 月、年初 |
| 雪风、赤城、瑞凤、高雄 | 1945 年 4 月、1941 年、1944 年 10 月、1944 年 10 月 |
| 金刚、加贺、利根、瑞鹤 | 1938 年 10 月、1942 年 6 月、1942 年、约 1944 年 9 月 |

## Godot 渲染抽查

| 密苏里 · BB-63 | 瑞鹤 · 1944 年 9 月 | 欧根亲王 · 1941 |
|---|---|---|
| ![密苏里](../references/fleet/checks/us35-angle.webp) | ![瑞鹤](../references/fleet/checks/jp17-angle.webp) | ![欧根亲王](../references/fleet/checks/de07-angle.webp) |
| 圣迭戈 · 蓝灰舰体 | 龙骧 · 改艏后 | 伊势 · 改装后舰艉 |
| ![圣迭戈](../references/fleet/checks/us12-angle.webp) | ![龙骧](../references/fleet/checks/jp18-angle.webp) | ![伊势](../references/fleet/checks/jp28-angle.webp) |

## 证据边界

| 等级 | 数量 | 可支持的判断 |
|---|---:|---|
| A | 94 | 能追溯到同舰的馆藏或政府公开记录与影像。仅采信照片可见部分，有些角度只覆盖一个局部。 |
| B | 35 | 有同舰转印、专题图录或书籍图注可参考，保留定日、裁切或另一舷的不确定性。 |

[第二轮复核](TRI-AUDIT.md)补充了西姆斯、加贺、扶桑、时雨、霞和卡尔斯鲁厄的本舰资料。旧清单中的目标时期保留作检索记录，展厅采纳的时期见逐舰证据表。

等级描述资料来源。即使为 A，仍可能缺背舷、甲板边界、颜色或确日依据。水下曲线、材质、细部和遮挡区按游戏展示需要近似。未逐件确认全部设备、涂装或活动结构，未通过正式整舰史实验收。

## 影响建模的取舍

- [衣阿华号](https://www.navsource.net/archives/01/61a.htm)采用 3 月 18 日 19-N-83886 和修期末段照。8 月 29 日的 [NH 96780](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h96000/h96780c.htm)前景为密苏里。密苏里的舰体参考该照和 [8 月 30 日侧影](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g490000/g490436c.htm)，[9 月 2 日典礼照](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g330000/g332660c.htm)只支持局部，未制作当日人群。
- [海伦娜号 NH 95814](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h95000/h95814c.htm)在编目中注明已删修。保留照片版的局限。圣迭戈号参考 [19-N-64793](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/n60000/n64793c.htm) 与 [19-N-64794](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/n60000/n64794c.htm) 核对两舷轮廓。朱诺号 [19-N-31264](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/n30000/n31264c.htm) 显示上层与舰体分色存在差异。
- [瑞鹤 PG063877](https://jmapps.ne.jp/yamatomuseum/det.html?data_id=78477)约摄于 1944 年 9 月 21 日。采用该时段的圆艉肩、甲板边界和下方内收舷台。没有把摄影前景竖影建到舰上。[瑞凤 1944 年 10 月转印](https://upload.wikimedia.org/wikipedia/commons/5/5c/Japanese_Aircraft_Carrier_Zuiho.jpg)可见艏部收束的白线。两舰涂装仅按可辨明暗模拟。
- [约克城 6 月 4 日侧影](https://www.navsource.net/archives/02/020506a.jpg)用于调整舰桥与桅的高低关系。[列克星敦 5 月 8 日远景](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/g10000/g16569c.htm)可见高烟囱和前桥轮廓分开。[宾夕法尼亚 NH 67584](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h67000/h67584c.htm)支持俯视外形，两舷的色块为推定。
- [龙骧馆照](https://jmapps.ne.jp/yamatomuseum/det.html?data_id=78061) 为 1938 年 9 月 2 日，[舰历](https://en.wikipedia.org/wiki/Japanese_aircraft_carrier_Ry%C5%ABj%C5%8D)显示该时点已经改过舰艏，故未沿用“改装前”的说明。
- [苍龙 1939 年馆照](https://jmapps.ne.jp/yamatomuseum/det.html?data_id=78166)只能提供斜视。新场景采用[资料页](https://en.wikipedia.org/wiki/Japanese_aircraft_carrier_S%C5%8Dry%C5%AB)所列 227.5 米总长与 12.8 米甲板高度，原 222 米对照模型已移出。伊势、日向采用 1943 年后甲板改造型，最上保留 1935 年常规舰艉。
- [欧根亲王](https://en.wikipedia.org/wiki/German_cruiser_Prinz_Eugen)的 207.7 米为直艏时期数据。[希佩尔](https://en.wikipedia.org/wiki/German_cruiser_Admiral_Hipper)摘要和换艏后正文也有差异。用改艏后的 212.5、205.9 米校核，只移动舰艏曲线，保留原桥楼与舰艉坐标。近舷 [NH 69735](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h69000/h69735c.htm) 不能单独证明整舰尺度。

## 实现与复查

[外观场景](../../scenes/ships/fleet_studies/models)各自存储可编辑的比例、建筑、桅与烟囱轮廓、甲板形状。配色由国别色板提供。共用的曲面、舰壳、上层建筑、飞行甲板和德国归档细化代码分文件组织。模型朝向为 −Z 舰艏，+X 右舷，1 单位为 1 米。新建场景用同一组断面生成连续船壳和甲板，按具名图层输出静态网格。几何测试逐边核对每条边两侧的三角形和朝向，并检查重复顶点序列、非有限值与目录对应关系。

运行以下命令可重建检查和图集。带 `--render` 的命令需要可用显示驱动，图集生成脚本只用 Python 标准库。运行后打开 `.local/fleet-review/index.html`，可搜索、按国别、舰种或资料依据筛选，切换视角并查看逐舰来源。选择“年代待核或同级代用”可单独检查西姆斯、加贺、扶桑、时雨、霞和卡尔斯鲁厄。Godot 等比例总览包含 129 艘舰，按 0 显示全部，1、2、3 分别查看美国、日本、德国，V 切换视角。

```sh
python3 tools/verify.py --owner Fleet --timeout 360 import
python3 tools/verify.py --owner Fleet --timeout 360 test res://tests/model_audit/test_fleet_editions.gd res://tests/model_audit/test_archive_finish.gd res://tests/model_audit/test_us_fleet_exteriors.gd res://tests/model_audit/test_aircraft_numbering.gd res://tests/model_audit/test_us_gallery.gd res://tests/model_audit/test_archive_gun_rigs.gd
python3 tools/verify.py --owner Fleet --timeout 450 godot --render -- --audio-driver Dummy --script res://tests/model_audit/test_static_fleet.gd -- "$PWD/.local/fleet-review" png
python3 tools/verify.py --owner Fleet --timeout 900 godot --render -- --audio-driver Dummy --script res://tests/model_audit/render_fleet_editions.gd -- "$PWD/.local/fleet-review"
python3 tools/fleet_review/build.py .local/fleet-review .local/fleet-review/static_fleet_dimensions.json
```

- 规划展厅通过 6,333 项检查，覆盖编号、同名异舰、25 艘合并舰的时期、跨展厅一致性与几何。完整展厅的 129 艘舰和 34 个飞机源场景通过材质检查。美国分展厅与 9 艘美国舰的回归检查通过。
- 等比例总览含五张总览图共 2,148 项检查通过。129 艘均符合各自登记长度，长度检查只比较场景登记值和实际模型，不代表史料已全部核实。
- 每舰从同一 Godot 模型生成斜视、侧视、俯视三张图，共 387 张。局部缩放和摄影角度以画面可读性为准。等比例比较请使用 [舰队总览](../../showcase/static_fleet/fleet_display.tscn)。
- 展厅独立于默认港湾 Web 包。图集交互使用脚本验证，未执行浏览器实机或真机帧率测试。图集和离线包各有 393 个文件，已逐个校验。
