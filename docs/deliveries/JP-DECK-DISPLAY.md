# 日舰甲板装备 · 六个独立静态展件

范围：四联与三联鱼雷架外观、封闭深水炸弹外壳、舰尾投放架外观、单装轻机枪外观、瑞凤防空火箭架外观。六项全新生成，不拆解旧舰模型；不包含真实机构、可用规格或发射行为。它们是游戏里的外形表现，细节未作逐舰逐年的史实定型。不会替换任何舰体配装，不改战斗场景或展厅的已装登记。利根此前暂缓的 1942 炮型、翔鹤的小隔烟罩与赤城/加贺老舷炮的命名仍不在本轮。

## 游戏内查看

打开 `res://showcase/naval_armory/armory.tscn`，默认资产库搜索「静态展件」。六个模型各有自己的 PackedScene、ID 和平置底面。静态展件不会启用回转、俯仰或火力预览。登记中的状态表示独立展件可预览，不代表舰上已装、原型已考证或已验收换装。

## 视觉参考及适用范围

- [NHHC NH 73052，雪风 1940](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-73000/NH-73052.html)：全舰甲板装备的低矮体量与视觉关系，不用于逐件定型。
- [NHHC SC 286589，雪风 1947](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nara-series/sc-series/SC-200000/SC-286589.html)：战后甲板视角仅供机械罩和甲板表面的时代感参考，不推定战时配置。
- [NHHC NH 95471，瑞凤 1944-10-25](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-95000/NH-95471.html)：俯斜视仅做飞行甲板与舷侧设备体量的背景参考；照片不足以确认本展件的分组、细节和安装点。
- AI 风格板仅用于哑光灰蓝、色块、轮廓层次和收边，不用于确定构型。实际成品源自 Godot 网格。模型底面高度为展览坐标，不是实际装备尺寸。

## 复建和回归

```sh
godot --headless --path . --script res://tools/build_jp_deck_display.gd
godot --headless --path . --script res://tests/model_audit/test_naval_armory.gd
```

- [AI 风格板（非定型图）](../references/jp_deck_display/target/deck_style.jpg)：低反射灰蓝色、大面+细收边可用。照抄圆罐数量、前盖分组或支架内部会造成误导，因此没有采用。
- 2026-11-30 使用 Godot 4.7.2：资产库回归 1851 项检查，0 失败；六项均实拍斜前、正侧和俯视，检查底面、组件外观连接以及轮廓辨识；不包含实舰安装或战斗验证。
- 单独复拍：`godot --path . --script res://tools/capture_jp_deck_display.gd -- /absolute/existing/output_directory`。
