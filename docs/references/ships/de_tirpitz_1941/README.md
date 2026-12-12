# 提尔皮茨号｜约 1941 年 3 月试航静态外形

> 以下为上游 [ec37f69 的原版检查及图版](https://github.com/yingshu0218/pacific-warfare/tree/ec37f69b2bc92f96a5e971e1e645a115044ea740/docs/references/ships/de_tirpitz_1941)。图片文件留在上游，原版计数和尺寸仅适用于当时的展模。当前版本见[逐舰复核](../../fleet/exterior-review.json)与[交付记录](../../../deliveries/FLEET-117.md)。

恢复 118 艘原始外观归档的提尔皮茨专属场景及上层建筑。沿用原有舰级船壳基线，不用俾斯麦号场景改名。以本舰试航照核对上扬舰艏、两层前伸舰桥、单烟囱与后方高桅的相对顺序；补齐两层舰桥栏杆的侧向收尾，保持两层宽度和高度错落。

- 主证：[NH 59668 档案页](https://www.history.navy.mil/content/history/nhhc/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59668.html)及[图像镜像](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59668.jpg)，档案标注约 1941 年 3 月试航，左艏斜照。画面不能独立确认背舷、艉甲板细件或真正顶视比例。
- `tirpitz-ai-three-view.jpg` 从本舰照片生成，只用作外轮廓与舰桥体量参照。舰艉收束和俯视甲板装备有推定，部分装备跨视图不一致；未用于配置或定尺寸。
- `tirpitz-godot-review.jpg` 是同一模型的四个实拍角度。本轮交付原版静态船体和上层建筑，未装甲板武器或增加任何作战机制，背舷和后甲板附件不作历史定稿。
- Godot 4.7.2：425 个有效网格，船壳模型包围 251.00 × 35.92 m（项目尺度）；连续甲板、主要建筑落座、两层舰桥平台与德国分组通过。展厅 50/50 加载，全展厅 1,523 项检查，0 错误。历史长度资料覆盖率与通过加载分开统计。

## 中线与艉锚外观迭代

- 原有试航照 NH 59668 保留为版本基准；[NH 59655](https://www.ibiblio.org/hyperwar/OnlineLibrary/photos/images/h59000/h59655.jpg) 为约 1941 年侧视，核对前后两高两低的静态轮廓。四处由本舰场景放置并复用既有德舰展厅资产；视觉位置为估算，不是实物测绘。没有运行时功能。
- [NH 59672 现行美国海军历史档案](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-59000/NH-59672.html) 标为提尔皮茨、约 1940–41 年，而旧镜像印了俾斯麦。依现行编目作为次级外观依据，只取相对艉部的可见锚形，不声称拍于同一次试航。复用现有惰性锚具，不开真实孔洞。`tirpitz-stern-concept.jpg` 是由该图生成的外观草案，不是史证。
- `tirpitz-centerline-stern-godot.jpg` 为 Godot 实际截图。4 处静态件通过相邻包围盒检查，艉锚朝向与场景结构核验通过，船壳约 251.00 × 35.92 m（项目尺度）未改。侧舷细件及武装仍未定稿。
