# Pacific Warfare · 海空交锋

默认进入「港湾实战观战」。打开根目录的 `project.godot` 后按 F5，或从仓库根目录运行下列脚本。脚本支持 macOS 和 Linux，需要 Python 3 和 Godot `4.7.2.stable.official.ed1daf0bf`。引擎路径见[验证说明](docs/validation.md)。

## 北海编队演练

[实机画面与操作说明](docs/deliveries/NORTH-SEA.md) · [编队与任务交接规则](docs/deliveries/UNIT-ACTIONS.md)

从德国 24 艘舰中选一艘旗舰，再从 12 型飞机中选一种。每局四舰、双机，可切换编队巡航、伴随撤离和低油接替。选中单位可以单独下达撤离或返航指令。此场景只演练航行、飞行与任务交接，默认港湾入口保持原样。

在 Godot 中打开 [north_sea.tscn](showcase/north_sea.tscn) 按 F6，或任选一种方式运行。

```sh
python3 tools/run_first_playable.py native --scene north-sea
python3 tools/run_first_playable.py web --scene north-sea --build
```

## 美、日、德海空展厅

[三国涂装对照](docs/deliveries/NATIONAL-PAINT.md)展示美国、日本和德国的舰机配色。生成完整图册后，打开 `colours.html` 可选择舰机并同步切换视角。

[最近一次模型复查](docs/deliveries/TRI-AUDIT.md)覆盖 6 艘舰、2 型飞机的外观更新和 2 艘舰的侧视复核。文档提供实景图、照片来源、量取口径和 GLB 导出命令。

在 Godot 中打开[三国海空展厅](showcase/archive_gallery/inspection.tscn)按 F6。左上角先选国家，再选军舰或飞机。用左右方向键切换展品，V 切换六个预设视角，鼠标左键旋转、右键平移、滚轮缩放，R 复位。共 162 项，见[模型复查记录](docs/deliveries/TRI-AUDIT.md)。默认 F5 仍进入港湾。

### 军舰

在 Godot 中打开 [129 艘规划舰展厅](showcase/static_fleet/editions.tscn) 并按 F6。用 PageUp 和 PageDown 按清单切换，按 V 在五个视角间切换。美国 54 艘，日本 51 艘，[德国 24 艘](docs/deliveries/FLEET-DE24.md)。时期有疑问的部分见[逐舰复核和图集生成说明](docs/deliveries/FLEET-117.md)。

每艘舰只展示现有资料中已建模的最晚时期，同名异舰按舰号区分。[完整展厅](showcase/archive_gallery/viewer.tscn) 包含同一批 129 艘舰和 33 型飞机。[舰船等比例总览](showcase/static_fleet/fleet_display.tscn) 按 0 查看全部，按 1、2、3 查看美国、日本、德国。

### 飞机

打开[航空展厅](showcase/aircraft_gallery/viewer.tscn)按 F6，选择美国 11 型、日本 10 型或德国 12 型。零战仅展示五二型甲，二一型场景保留供旧引用加载。

在 [完整展厅](showcase/archive_gallery/viewer.tscn) 按 F6，从下拉菜单选择 Ar 196 A-5，按 PageDown 顺序查看 12 型德国飞机，用 V 切换视角。从首项按 PageUp 可直接到队尾的 Me 262。每个机系仅保留一套静态外观。参见[六视图、导出与网格检查](docs/deliveries/AIR-DE.md)和[逐型选版依据](docs/design/german-aircraft.md)。

## 原生预览

```sh
python3 tools/run_first_playable.py native
```

脚本会先导入资源。要单独看大和展示、旧版全单位场景或青岬归航，在命令后加 `--scene yamato`、`--scene all` 或 `--scene qingjia`。

## Web 预览

首次构建需要安装相同版本的 Godot 导出模板。若只需要 Web 模板，可运行 `python3 tools/fetch_web_templates.py`。

```sh
python3 tools/run_first_playable.py web --build
```

看到就绪提示后，用浏览器打开 <http://127.0.0.1:8765/index.html>。按 Ctrl+C 关闭服务。后续可省略 `--build`，脚本会检查场景、资源和构建配置是否变化。

进入港湾后可在底栏暂停、切换视角或重开。点「恢复信息」查看小地图，再点「指挥态势」查看时间线。

仅导出和核对资源包时运行下列命令。构建结果在 `build/first-playable/`，验证范围见 [T35 记录](docs/deliveries/T35.md)。

```sh
python3 tools/build_first_playable.py
python3 tools/audit_first_playable_pack.py
```
