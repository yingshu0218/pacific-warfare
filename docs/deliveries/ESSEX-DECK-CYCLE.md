# 埃塞克斯 · 单机甲板转运

Godot 入口：`showcase/deck_cycle/essex_cycle.tscn`（F6）。
R 重播，空格暂停，H 模拟通行关闭，P 模拟停车位占用。关闭/占用会拦住升至飞行甲板后仍在平台上的飞机，解除才继续。演示自身含一次短暂停等。

循环：机库停放 → 移上后升降机 → 平台升起 → 齐平并等待放行 → 甲板停放 → 模拟回收后转运 → 平台下降 → 返回机库。沿用埃塞克斯 CV-9 与 F6F 的现有 1:1 模型和升降机数据；飞机以现有轮胎接地姿态随台面移动。位置、节奏、灯光和占用规则为演示设计，不是档案中的实舰程序。本场景不模拟着舰飞行、地勤细节、多机调度，不改对局或出击逻辑。

参考：[NHHC 80-G-217565](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-217000/80-G-217565.html) 甲板牵引与机轮姿态；[NHHC 80-G-373595](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-373000/80-G-373595.html) 1944 甲板上飞机与人员的尺度。没有把演示灯光或移动时长当作历史标定。

验证：`godot --headless --path . --script tests/test_essex_deck_cycle.gd`。
