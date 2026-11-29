# 轰炸机三视概念复查与小型机外观修整

概念审图来源为前轮 AI 审图册（按原编号），不是 Godot 截图。不从生成稿量取比例，不套用相近子型，也不把观察窗统一画成圆罩。

| 型号 | 审图结论 |
| --- | --- |
| 06 SB2C-4 | 区分前座与后舱窗框，不加独立的圆罩。见 [Smithsonian 照片](https://www.si.edu/es/object/archives/components/sova-nasm-xxxx-0356-ref1259) 与 [Intrepid 后舱照片](https://intrepid.emuseum.com/objects/16293/helldiver-gunner)。 |
| 07 TBM-1C | AI 仅有一处不清楚的小隆起；后方透明圆罩应与主舱明显分开。见 [NHHC 80-G-238779](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-238000/80-G-238779.html)。 |
| 08 B-25J | 玻璃机鼻不是炮塔；机背独立圆罩和尾部罩要能读出来。见 [CAF 的 Miss Mitchell](https://www.cafmn.org/north-american-b-25j-miss-mitchell.html)。 |
| 09 B-24D | 概念图没有把上方和尾部的外观交代清楚，保留 D 型玻璃鼻；腹部形态按选定批次另核。见 [美国空军国家博物馆](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/196286/consolidated-b-24d-liberator/)。 |
| 10 B-29 | 概念图没把标准型上下低矮罩体与尾部区分清楚，机鼻透明区是驾驶舱。见 [美国空军国家博物馆机身展示](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/195885/b-29-walk-through-fuselage/)。不以特殊改装机代替标准型。 |
| 11 PBY-5A | 是巡逻水上机：两侧泡形窗、机鼻外观都应单独识别，不是多座机背圆罩。见 [American Heritage Museum](https://www.americanheritagemuseum.org/aircrafts/consolidated-pby-catalina/)。 |
| 17–20 D3A1 / B5N2 / B6N2 / D4Y2 | 分段前后舱窗框，D3A1 保留固定轮罩。B5N2 的长舱不是单座，也不延伸到尾翼。见 [Smithsonian D3A1 照片档案](https://sova.si.edu/record/nasm.xxxx.0598)、[珍珠港航空博物馆 B5N2](https://www.pearlharboraviationmuseum.org/news/blog-archives/nakajima-b5n2-kate-type-97-3-carrier-attack-aircraft-at-pearl-harbor/)、[Smithsonian B6N2](https://www.si.edu/object/nasm_A19810429000)、[NHHC 识别档案](https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/j/japanese-operational-aircraft-cincpoa-105-45.html)。 |
| 21 G4M1 | 玻璃机鼻、前驾驶位、机背与侧部低矮开口、透明尾部不能混为一个结构。见 [NHHC 影像](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-81000/NH-81962.html)。 |
| 22 Ki-21-IIa | 前驾驶舱与机背观察窗分开，不套用后期高圆罩。见 [Smithsonian IIa 照片目录](https://sova.si.edu/record/nasm.xxxx.1183.a/ref39535?q=Bombers&t=W)，[AWM 整机照片](https://collection.awm.gov.au/C304060)只作家族外观辅助。 |

本轮调整 06、07、08、17–20 的游戏可见外壳、舱窗或材质。B-25J 原模型已有背部外罩和尾部罩，仅提升材质区分；不修改武器节点、挂点、移动范围、飞行或其他行为。09–11、21、22 本轮仅审图，不改模型。Godot 4.7.2 已分别加载改前改后的 7 个图鉴机型并捕捉侧面、斜前两个机位。

## 同轮战斗机外观

按用户已确认的 AI 审图，复核 01–05 与 12–16。五二型甲与 F6F-5 的座舱尾段更紧凑，FM-2 外翼端更圆顺，P-51D 为中性铝面，Ki-61-I 为浅灰底代表性斑驳。F4U-1A、P-38J、A6M2 二一型、Ki-43-II、Ki-84-Ia 核对后保留。AI 稿的透视与尺度偏差不照描。全图鉴 22 型逐一选取成功，F6F 现有回归与 FM-2/P-51D 外观检查通过。独立的 B-29 合批玻璃检查仍有旧差异，本轮未修改其资产。
