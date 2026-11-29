# 青钾岛 · 机场与东港扩建

入口：Godot，`scenes/qingjia/qj04_island.tscn`。场景下拉可选机场俯视、机库前坪、港湾和装卸场。该更新只扩建 QJ04 展示场景的地形、铺装和码头布景，不改变旧任务地图、单位行为或交通 AI。

## 机场

- 原主跑道从 1,160 × 43 m 扩为 1,320 × 47 m；另一条可区辨的跑道为 1,000 × 37 m。
- 七段滑行铺装把两条跑道、停机坪与机库前坪连起来；停机坪从 213 × 68 m 扩为 213 × 84 m。
- 附近民居、既有道路和山体保留。数值均为游戏场景的模型尺寸。

## 东港

- 货运侧连续混凝土靠岸面从 158 m 延至 200 m；两块主要货运硬化基座按平面去重约从 3.37 万 m² 扩至 5.49 万 m²（不含北侧长码头和南侧服务栈桥）。
- 北侧长码头从 234 m 延至 338 m。货运侧以仓储、装卸场和吊机识别，北侧长泊位和南侧服务栈桥保持独立轮廓。

## 检查

用同一 Godot 相机比较改造前后；以原 QJ04 回归检查道路和居民区；机场与东港分别检查几何、地表和入口。

```
godot --headless --path . --script tests/qingjia/test_qj04_island.gd
godot --headless --path . --script tests/qingjia/test_qj04_airfield.gd
godot --headless --path . --script tests/qingjia/test_qj04_east_port.gd
```
