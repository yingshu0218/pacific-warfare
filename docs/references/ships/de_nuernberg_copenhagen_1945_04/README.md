# 纽伦堡号｜1945年4月静态外观

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_nuernberg_copenhagen_1945_04)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复旧归档中的本舰原场景和对应船体／上层建筑，不做占位模型，也不修改战斗逻辑。和本舰照片对照了哥本哈根港照的中段阶梯舰桥、单烟囱及高桅。中段作外形校对，不能依据港照证明艏艉细节。

- 原始图：[馆藏或公开档案图注](https://samlinger.natmus.dk/fhm/asset/214703)｜[图片](https://samlinger.natmus.dk/fhm/asset/214703.jpg?download=true)。
- `godot-review.jpg`：同一 Godot 模型的侧、艏斜、俯、舰桥近景。
- `ai-three-view.jpg`：从原始照片生成的外形参考。生成视角、尤其俯面和隐蔽侧，属于示意；即使可见甲板物件，也不作为位置、外形或数量的史实证据。
- 尚未定稿：被遮挡的两端、背舷和甲板细件。旧版只恢复静态船壳和上层建筑，不表示甲板装备已装或入战测试完成。

Godot 4.7.2：376 个有效网格，船壳包络 181.30 × 16.50 m（归档模型尺度，不是原照测绘数据），甲板纵向尺寸复验通过。德国展区全批加载检查另见分支验收日志。

## 1945 年 4 月，中段可见处复核

按[丹麦国家博物馆 FHM-214703](https://samlinger.natmus.dk/fhm/asset/214703) 补宽烟囱外沿、相邻信号桅座及斜撑、阶梯舰桥翼下支撑。照片中的前景船只、港口起重机未用作舰体参考；远照只支撑轮廓，不支持精确色号、两端或遮挡间细部。

[档案照生成的局部构形示意](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_nuernberg_copenhagen_1945_04/ai-copenhagen-center-study.jpg)只辅助辨形；图里多出的平台和背面未移植。[Godot 四视图](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_nuernberg_copenhagen_1945_04/godot-copenhagen-center-review.jpg)：395 网格、船壳比例不变；烟囱外沿、桅座和斜撑装配检查通过，科隆号未受改动。统一展厅 60 艘、1,871 项零失败。两端和甲板装备未证，未作整舰定稿。

## 近阶段档案补足甲板大轮廓

4 月港照 FHM-214703 仍用于中部外形；用 [帝国战争博物馆 C 5341（1945 年 5 月）照片镜像](https://commons.wikimedia.org/wiki/File:Cruiser_Nuernberg_underway_May_1945.jpg) 辅证被遮挡的艏艉大轮廓。展厅增加一艏两艉的三组静态外观，维持近阶段展示近似；5 月照片不用于确认 4 月当日装备状态、细部或点位。外壳使用独立轻巡展品美术件，不沿用科隆的艉部错位。

[Godot 四视](https://github.com/yingshu0218/pacific-warfare/blob/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_nuernberg_copenhagen_1945_04/godot-deck-silhouette-fit.jpg)，三件落座、邻近甲板和既有外装间隙检查通过。外观无功能；其余舷侧、隐藏处及准确配置仍待核。
