# 北海编队演练

2026-12-12 · Godot 4.7.2 Stable · Compatibility

[启动场景](../../showcase/north_sea.tscn) · [演练配置](../../data/exercises/north_sea.json) · [编队规则与轨迹](UNIT-ACTIONS.md)

![俾斯麦号与 Ar 196 的跟随镜头](north-sea/flight.webp)

这段[七秒动图](north-sea/flight.webp)来自同一局演练。先跟随旗舰，再跟随 01 号机。每 7 个模拟步取一帧，共 84 帧，加速播放。镜头不修改舰机的位置、速度或任务。

## 运行和操作

打开 `showcase/north_sea.tscn` 按 F6，或在根目录选择下列一种方式。Web 需要相同版本的 Godot 导出模板。默认 F5 和不带场景参数的启动命令仍进入美日港湾。

```sh
python3 tools/run_first_playable.py native --scene north-sea
python3 tools/run_first_playable.py web --scene north-sea --build
```

选定旗舰、机型和模式，点击「应用编组」。24 艘舰分为六组，每艘均可担任本组旗舰。12 型飞机均可与任一组搭配，同型双机分别使用 01、02 号。每次只运行四舰与两架飞机。编组允许跨年代组合。

| 操作 | 效果 |
| --- | --- |
| 左侧名册、右侧航迹图或左右方向键 | 跟随一艘舰或一架飞机。离场单位保留在名册中并置灰。 |
| 左键拖动、滚轮、V、H | 调整镜头、缩放、切换全景、隐藏或恢复界面。 |
| 空格或「暂停」、倍率按钮 | 暂停或继续。倍率在 1、2、4、8 倍间循环。 |
| 本舰撤离、本机返航 | 只召回所选单位。暂停中下达的指令会排队，继续后分发。 |
| 指令记录 | 查看任务来源、受令对象、执行状态与结束原因。重新开始会清除上局记录和航迹。 |

![演练中的四舰与双机](north-sea/wide.webp)

## 三种初始状态

| 模式 | 观察要点 |
| --- | --- |
| 编队巡航 | 旗舰带队航行，其余三舰各自就位。两机组成一组。试着召回旗舰或 01 号机，观察其他成员接替。 |
| 伴随撤离 | 第三艘舰开局行动受限。指挥官选择可用的伴随舰。受护舰到达退出区后，跟随镜头转向返回主队的伴随舰。 |
| 低油接替 | 01 号机开局余油不足，02 号机接替并继续飞行。离场时，跟随镜头转向留下的飞机。 |

| 01 号机因低油离场前 | 02 号机继续执行任务 |
| --- | --- |
| ![01 号机返航](north-sea/low.webp) | ![02 号机接替](north-sea/relief.webp) |

| 受护舰离场后，伴随舰重新跟随旗舰 | 指令记录中可查到原任务完成与新任务分发 |
| --- | --- |
| ![伴随舰返回主队](north-sea/regroup.webp) | ![伴随任务完成记录](north-sea/complete.webp) |

[演练场景](../../scripts/exercises/north_sea_exercise.gd)只设置初始状态。之后由同一个模拟世界以每秒 30 步运行。指挥官与人工指令都通过 `BattleOrder` 分发。演练使用独立的单位目录和行动参数，复用现有舰队和航空模块。[观战层](../../scripts/exercises/north_sea.gd)从模拟读取姿态、航速、螺旋桨相位及离场状态。[界面](../../scripts/exercises/north_sea_hud.gd)读取实际事件，[航迹图](../../scripts/exercises/formation_chart.gd)保留各单位最近的采样点。

## 数据和范围

- 复用[展厅目录](../../data/visual_catalogs/all_exteriors.json)中的德国模型、日期与国别涂装。舰长沿用登记值，其余尺寸参考 Godot 加载后量得的网格包围盒。服役年份为近似值，和展品所代表的外观日期分开保留。
- 舰船运动上限、飞行包线、油耗等属于游戏演练估值，记录为 `provisional`。不据此认定历史性能或真实编制。
- 本场景只包含航行、飞行和编队任务。飞机从空中开始，返航到达指定区域后离场。没有起降、交战或加入美日港湾对局。

## 检查与复验

[行动测试](../../tests/test_north_sea.gd)轮换全部 24 艘旗舰，12 型飞机各进行一轮 120 秒双机飞行。每秒采样时，最小双机间距为 101.3 米。默认机型在低油用例的第 125 秒，01 号机已离场、02 号机仍在执行原任务。

四舰伴随用例中，护航舰原先可能在与邻舰拉开距离后仍保持避让航向。[舰船运动](../../scripts/simulation/ship_motion/ship_motion.gd)现在同时检查当前航向与计划航向的间距。相同编组第 600 秒的站位误差从约 1,543 米降至 90.5 米。以下数据均为本次模拟采样，任务切换取决于实际状态。

| 模拟时间 | 伴随舰状态 | 距当前站位 |
| --- | --- | --- |
| 60 秒 | 伴随撤离 | 41.8 米 |
| 180 秒 | 伴随撤离 | 5.6 米 |
| 240 秒 | 受护舰已退出，返回主队 | 1,056.0 米 |
| 480 秒 | 接近主队 | 555.0 米 |
| 600 秒 | 继续护航 | 90.5 米 |

[界面测试](../../tests/test_north_sea_view.gd)实际实例化 36 个模型，核对场景、机号、姿态、菜单、镜头、暂停与指令回执。下列命令在独立检出目录运行。最后一步让原生 Godot 从 Web 的资源包加载演练并复用同一组界面测试。

```sh
python3 tools/verify.py --owner NorthSea --timeout 360 import
python3 tools/verify.py --owner NorthSea --timeout 360 test \
  res://tests/test_north_sea.gd res://tests/test_north_sea_view.gd
python3 tools/verify.py --owner NorthSea --timeout 360 test \
  res://tests/test_ship_motion.gd res://tests/test_unit_actions.gd \
  res://tests/test_fleet_formation.gd res://tests/test_fleet_replay.gd \
  res://tests/test_fleet_mobility_blocked.gd res://tests/test_aircraft_tasks.gd \
  res://tests/test_commander.gd res://tests/test_cmd01.gd \
  res://tests/test_cmd02.gd res://tests/test_cmd02_observer.gd
python3 tools/build_first_playable.py --scene north-sea --owner NorthSea
python3 tools/audit_first_playable_pack.py
python3 tools/verify.py --owner NorthSea --timeout 120 godot -- \
  --main-pack "$PWD/build/first-playable/index.pck" \
  --script "$PWD/tests/test_north_sea_view.gd" --audio-driver Dummy
```

| Godot 检查 | 结果 |
| --- | --- |
| 北海演练行动 | 336 项通过 |
| 北海场景与界面 | 208 项通过 |
| 美日共用逻辑、回放、指挥及港湾观战 | 10 个脚本共 262 项通过 |

共 806 项。用 `north-sea` 和默认 `expanded` 分别导出 Web。两个资源包各有 946 个条目，均通过资源、源文件和产物校验，且都能由 Godot 无窗口模式加载对应入口运行 10 帧。北海包还通过了上述 208 项界面检查，重复项不再计数。

实机截图和动图来自原生 Compatibility 渲染器。未测浏览器渲染、帧率或特定硬件性能。导出包、缓存及临时验证工程均留在提交之外。
