# F4U-1A 海盗：按确认的三视概念重做外观

外观锚定 1944 年 2 月 VF-17「29 号」BuNo 55995。用户批准的 AI 正／侧／俯视参考提供轮廓方向，但面板比例彼此不完全一致，未拿它当测量图。以 NARA 实机图中的长机头、抬高的座舱、倒海鸥机翼、平尾和圆肩垂尾验证外形。引擎罩、玻璃框与机翼连接为游戏展示几何，不是精密复原。

- [NHHC 80-G-425500：2 月地面照片](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-425000/80-G-425500.html)
- [NHHC 80-G-419957：同机地面角度](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-419000/80-G-419957.html)
- [NHHC 80-G-217819：同机飞行角度](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-217000/80-G-217819.html)：可能摄于 3 月初，仅用于外形。
- [Planes of Fame F4U-1A](https://planesoffame.org/aircraft/plane-F4U-1A)是另一个机身号，仅用于同型结构，不据它做编号或标志；颜色也不从黑白档案图单独推断。

Godot 展示库的 F4U-1A 仍为纯外观模型，本轮不改战斗、武装、飞行动力或起落架行为。比较图在同光照、同尺寸、固定正交相机下渲染旧／新模型。

Godot 4.7.2 外观验证：翼展 12.497 m，机身范围约 10.223 m；测试 `tests/us_archive/test_early_us_visual.gd` 332 项零失败，校验了外观模型的尺寸、倒海鸥翼、加载和展示相机。
