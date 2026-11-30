# 雪风号：1945-04 游戏静态轮廓对照

展厅新增「雪风号 · 1945 外观对照」，与「雪风号」1942 版并列。两者复用同一游戏船壳；对照版改成一前一后两座大型炮塔轮廓，旧版后部高位炮塔由低平台轮廓代替，前桅加简化外形。中段两组新四联罩壳使用同一独立 PackedScene，按旧游戏模型的占位收边并配色；之前的模型只在这个展品隐藏。此场景没有武器控制面板或演示，不改变游戏单位表、战斗配置及 1942 展品。

依据与未确认：
- [日本亚洲历史资料中心：1945 年 4 月出航档案导览](https://www.jacar.go.jp/exhibition/modernjapan/p16.html)确认对应时间段与船只身份，不用于推定甲板零件位置。
- [田宫雪风 1945-04 静态比例模型](https://www.tamiya.com/english/products/78020/index.html)支持晚期整舰轮廓、两座大型炮塔、雷达外形及甲板设备仍在的外观参考。比例模型不是战时原照，不作为逐件位置验收。
- [NHHC 雪风 1947 年甲板照片](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nara-series/sc-series/SC-200000/SC-286589.html)是战后复员期状态，不能用于补 1945 年细节。
- 小型防空部件、舰尾附件未按 1945 年逐件定型；新罩壳仍是简化的游戏外观，不作为史实复原。此次不写入实舰配装登记。

Godot 检视：`res://showcase/archive_gallery/viewer.tscn`。用相同显示比例比较舰艉斜视、侧面、俯视。复拍通过 `godot --path . --script res://tools/capture_yukikaze_late.gd -- /现有输出目录`。
