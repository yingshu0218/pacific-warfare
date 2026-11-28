# 海空编队试航

Godot 入口：`res://showcase/formation/formation_trial.tscn`。打开场景按 F6，或在项目根目录执行：

```sh
godot --path . res://showcase/formation/formation_trial.tscn
godot --headless --path . --script res://tests/test_formation_trial.gd
```

海空各四个单位。1/2 切镜头，空格暂停，R 重置；面板可请求纵列、横列、楔形、返航、队首退出、模拟掉队。界面只读状态与画面；导航命令经同一个编队对象处理。

- **海上**：成员先集合到移动站位，跟随航线和渐进转向。各舰用自己的速度和转向上限靠近分配位置，近距离预测避让，换队形不改写坐标。掉队试验临时限制尾端成员的速度，之后恢复。
- **空中**：到离场门有空间后，下一架以已经离地的状态入场；飞行中不能停等。机组独立收拢，保留小的高度分层，使用有限加速、转向、爬升／下降和滚转。掉队时自行赶回编队，不绑到长机。
- 队首离队后，活动名单中下一位接替中心站位。返航取消尚未离场的队列，活动成员通过交接门后依次解除编队。
- 60 Hz 固定模拟；58 项检查包含六种跑法整轮、间距、无瞬移、队形切换、换队首、队列取消和实际场景入口。间距检查为此演示中的中心距离，不是通用碰撞认证。

这是独立的**无交战导航试航**。复用现有展品作为观察模型，视觉尺寸为试航可读性缩放。不替换正式关卡、现有舰艇／飞行控制和航空作业。本场景从已经离地的离场点开始，到返航交接门结束，不含跑道或母舰实际起降、地形避障、战斗和真人接管。

## 单位角色试验

- 试航的四架飞机含 B-24 大型轰炸机、SB2C 舰载机和两架 F6F。高／低／中层分别配给不同角色，以 HUD 的相对高度读数验收；这些是演示尺度的游戏参数，不对应史实巡航或作战高度。
- 稳定编队后安排一次战斗机高度转换。下行阶段可短暂提高游戏目标速度，随后恢复原高度带；它不选择敌机，不生成进攻解算或武器动作。允许面板再触发一次纯飞行动作。
- 舰队可按航路段由纵列散开成横列，通过交接门前再收队。此项只验收实际移动、展开和间距，不计算抢占敌方航向、射界或齐射。

## 手感第二轮：公开参考与实际验证

- [美国空军国家博物馆 B-24D](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/196286/consolidated-b-24d-liberator/) 确认重型机型用途；[美国海军 F6F 机型页](https://www.history.navy.mil/content/history/museums/nmusn/explore/photography/aircraft-us/aircraft-usn-f/f6f-hellcat.html) 和 [SB2C 编队档案图](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-105000/NH-105334.html) 用于区分演示角色与观察编队姿态。没有把机型最大升限误当固定任务高度。
- [FAA《Airplane Flying Handbook》第 4 章](https://www.faa.gov/regulations_policies/handbooks_manuals/aviation/airplane_handbook) 提供速度与高度连续互换的基本原理；试航只用这个定性关系。三类飞机有各自的加速、转向、爬升、下降和滚转上限；学术／历史参考与游戏系数分开。纯飞行动作的余速随实际下降累积，在平飞与拉升时消散，并让位于分离逻辑；仅收到动作命令不会凭空得到余速。
- 海上演示中大型领舰更慢起步和转向；转弯、重排与返航仍由固定步长推进。开阔段展开仅触发一次，手动队形不会被持续覆盖。没有引入真实交战规则、对手拦截、实际起降或武器动作。
- 原生 Godot 58 项通过；新增实际下降才积累余速、恢复高度后趋稳、机种爬升差异和自动队形不覆盖手动选择等验证。海空在同一时钟下运行：想完整观察单组，先按 1 或 2 选视角，再按 R 重置。
