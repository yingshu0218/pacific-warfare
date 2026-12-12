# 海空编队行动与任务交接

2026-12-12 · Godot 4.7.2 Stable · Compatibility · T13–T15、T19、T20、CMD02

在默认港湾场景中选中「雪风」或「弗莱彻」，可以查看护航对象、所在舷侧和距指定站位的距离。选中编队中的飞机可以查看领机、分队长机或僚机身份。打开「指挥态势」可核对任务来源、成员进度和结束原因。

![两机间距变化、伤舰伴随与归队误差的采样动画](unit-actions/formation.gif)

[原始坐标和状态](../showcase/evidence/S06/unit_actions.json)来自[专项测试](../../tests/test_unit_actions.gd)。图一显示沿航线的位置和三维间距，图二、三分别展示同一次撤离的伴随和归队阶段。三幅图各自按模拟时间取样，回放加速播放，不代表实时帧率。

## 行动规则

| 局面 | 运行时行为 |
| --- | --- |
| 不同命令护航同一艘舰 | 按共同的被护航对象分配站位，尽量从当前一侧加入。已有成员保留席位，新来的补空位。切换护航任务时，站位会随任务和舰艏方向变化。 |
| 巡航队列拉开 | 对照每艘舰自己的站位判断掉队。落后时领舰减速，回到较小的误差范围后恢复巡航。超前的舰自行减速。旗舰退出后，接替者延续当前航段。 |
| 受损舰仍能自主撤离 | 舰队指挥官可从可调派舰中安排一艘附近舰艇伴随。保留旗舰及必要的掩护力量，优先保留已有的伴随关系。受护舰到达撤离区后完成任务，护航舰可在下个决策周期归队。失去受护舰、失去移动能力与安全撤离分别处理。 |
| 飞机落后或离开护航范围 | 巡航、护航中，长机在飞行限制内减速等候落后的僚机。离保护对象过远的飞机优先归队，到达内圈后恢复编队。 |
| 机群换领机 | 先确定仍在执行任务的成员，再确定领机和双机关系。返航飞机保留自己的执行记录。僚机可在同一模拟步接替，整组退出后由下一组接续。原有双机编号保留，多组飞机分用不同站位。 |

指挥官只读取本方快照并通过原有命令入口派遣。人工任务、航母作业占用和退出状态沿用原有权限约束。日常编队不接管舰载机起降或独立任务执行器。站位是航行目标，仍由现有运动、避让和飞行安全模块决定实际轨迹。观战界面只读模拟结果。

## 实测片段

- 六机巡航中，第一对飞机在第 1 秒采样间距约 1,307 米。第 45 秒缩至约 499 米，领机恢复巡航。随后测试注入低油和受损状态，连续检查两次接替与航段延续。
- 四舰场景中，伴随命令只签发一次。第 134 秒采样时受护舰已撤离，第 138 秒采样时护航舰已接到归队任务。北海演练修正了避让结束后仍沿旧航向行驶的问题。重新取样后，归队期间的最大站位误差约 1,482 米，第 738 秒采样时缩至约 136 米。以上时间来自本次轨迹，运行时不按时间表触发行动。
- 两架舰载机先后从甲板起飞。第一架独立开始巡航，第二架进入任务阶段后组成双机。第一架被航母调回时，第二架接替并继续巡航。[航母用例](../../tests/air_operations/fixture.gd)沿用正式港湾命令的 110 秒在站时长，未设时长的巡逻命令仍可持续执行。
- 专项测试还覆盖不同批次护航、撤销和补位、长队列、受损舰无法航行、人工命令优先、编队换领机、护航范围和中文状态。港湾观战测试从实际地图选中护航舰，比对界面显示和当前站位数据。

## 文件与复验

- [舰队编队](../../scripts/behaviors/fleet_formations/fleet_formations.gd)和[舰队任务](../../scripts/behaviors/fleet_formations/fleet_tasks.gd)负责站位与航段。
- [航空编队](../../scripts/behaviors/aircraft/air_formations.gd)和[航空任务](../../scripts/behaviors/aircraft/aircraft_tasks.gd)负责成员筛选、重组和接替。
- [舰队指挥官](../../scripts/command/commander/fleet_planner.gd)分配伴随任务。[观战界面](../../ui/observer_hud.gd)与[中文说明](../../ui/observer_text.gd)显示执行结果。

在独立检出目录中执行。专项测试会重写相应的采样记录。

```sh
python3 tools/verify.py --owner UnitActions --timeout 360 import
python3 tools/verify.py --owner UnitActions --timeout 360 test \
  res://tests/test_unit_actions.gd res://tests/test_fleet_formation.gd \
  res://tests/test_aircraft_tasks.gd res://tests/test_commander.gd \
  res://tests/test_cmd01.gd res://tests/test_cmd02.gd res://tests/test_cmd02_observer.gd \
  res://tests/air_operations/test_cycle.gd
python3 tools/build_first_playable.py --owner UnitActions
python3 tools/audit_first_playable_pack.py
python3 tools/verify.py --owner UnitActions --timeout 120 godot -- \
  --main-pack "$PWD/build/first-playable/index.pck" --audio-driver Dummy --quit-after 10
```

## 验证结果

- 15 个测试脚本通过。其中 12 个脚本合计 306 项检查，含本轮 50 项专项检查和 29 项港湾观战检查。其余三项分别验证飞机回放一致性、舰载机完整起降循环和 AIR02 的规则子集（`rules-only`）。舰载机约在模拟第 550 秒回到待命状态。
- 港湾实战使用原有舰载机任务接口。测试从地图选择「雪风」，核对被护航对象、舷侧和实时站位误差，同时覆盖上一局指令在重开时的清理。
- 此次初验的默认 Web 导出包共 766 个资源条目，资源内容、源文件和输出校验均通过。用 Godot 无窗口模式加载导出的 `index.pck`，港湾入口运行 10 帧后正常退出。本轮未做浏览器渲染及帧率测试。新增德国模型后的包见[北海编队演练](NORTH-SEA.md)。
- 临时导入、导出与测试日志留在独立验证目录。仓库只保留专项采样和回放，未提交构建产物或缓存。

## 范围

此处的采样使用已有美日可行动单位及指挥系统。德国舰机在[北海编队演练](NORTH-SEA.md)中单独运行。编队规则按单位状态运行，未增加国别性能加成。测试场景用于验证游戏行为，不能视为史实战术复原。
