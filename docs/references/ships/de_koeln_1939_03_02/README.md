# 科隆号｜1939年3月2日静态外观

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了高位档照中的狭长船壳、前桥和双烟囱轮廓。照片属于高位斜照，不是正俯视。

- 原始图：[馆藏或公开档案图注](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h80000/h80983c.htm)｜[图片](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h80000/h80983.jpg)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：低像素的甲板和舷侧细件。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：372 个有效网格，船壳包络 174.00 × 15.24 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 1939 年 3 月 2 日外形复核

按 [NH 80983 航拍档案](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h80000/h80983c.htm) 调整前桥与双烟囱的纵向关系，并让后桅靠近第二根烟囱；保留原船壳和基本甲板。比例来自游戏侧影比对，不将斜照当正投影测量。

[AI 三面图](ai-raf-profile-study.jpg)只作轮廓示意，隐蔽部位与远照不清的甲板件不作为依据。[Godot 四视](godot-raf-profile-review.jpg)显示 375 网格，前后烟囱落座、后桅相对位置通过检查；展厅 60 艘、1,871 项零失败。装备和小件仍不作整舰定稿。
