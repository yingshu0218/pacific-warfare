# 22 个飞机机型：参考三视、外观与单位编号

- 基准是项目中已有独立外观的 22 个型号/子型，不把单机检视、飞行和停机包装场景重复计数。全图鉴补录了此前未列出来的 FM-2、P-51D、B-29、PBY-5A；补录不等于新增到战斗阵容。
- 图册中每型的上方是改模前使用的外形参考，下方是改模后的 Godot 正交侧视、俯视、正视以及斜视。参考结合史照、博物馆、识别图或 AI 草图，按子型核对；没有证据支持的尺寸不冒称史实。Godot 图片独立裁切放大，页首跨度与长度直接取可见网格，可能包含外部突出物。
- F4U-1A 在上个提交已按批准的参考重制外形；这里只把固定的 “29” 从资产里拆出。其余 21 型对照后重制或校正了外观，没有重写整个游戏模型的数据接口。
- 单位编号从同一场景实例的单位身份分配：使用顺序号而非随机抽取，空中、甲板、地面停放的飞机在同一场景共享分配；同一身份更新或重建展示模型不改号，同一场景不回收旧号。超过 99 继续分配三位数。跨独立场景不承诺全局唯一，此号也不是历史机尾号。左右两侧用相同号码、方向正常的独立三维涂字沿机身曲面生成，没有写入共同纹理。固定国籍标志、涂装色和识别线保留。
- 全图鉴入口 `showcase/archive_gallery/viewer.tscn`，可选择 22 台飞机，查看侧视、俯视、正视、斜视。图鉴与各战场之间的序号分别管理。
- 不改变飞行、武器、挂点配置、场景阵容、伤害或任务逻辑。模型修改涉及已有外壳、补件和曲线，保留既有动画接口。

## 识别与来源

| 范围 | 重点改动与来源 |
|---|---|
| F4U-1A | 保留先前通过检视的倒海鸥翼、风挡、前整流罩，拆出固定号码。见 [前一轮记录](F4U1A-VF17-EXTERIOR-REVIEW.md)。 |
| F6F-5、A6M5a、A6M2 二一型 | 重整三架水平尾翼、地狱猫翼尖和座舱，五二甲用同系列五二型史料交叉检查，二一型校正前移长主翼。[F6F-5 SAC](https://www.aahs-online.org/images/Navy_SAC/F6F-5.pdf)；[NASM A6M5](https://airandspace.si.edu/collection-objects/mitsubishi-a6m5-reisen-zero-fighter-model-52-zeke/nasm_A19600335000)；[NHHC 二一型](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nara-series/80-g/80-g-100000/80-g-176150.html)。 |
| P-38J、P-51D、FM-2 | P-38J 校正双尾梁和连贯平尾、进气下颌；野马细化泡罩、进气和较方翼尖；FM-2 改短圆整流罩和高垂尾。[NASM P-38J](https://airandspace.si.edu/collection-objects/lockheed-p-38j-10-lo-lightning/nasm_A19600295000)；[NACA RM L6J25 Fig. 1](https://ntrs.nasa.gov/api/citations/20050019329/downloads/20050019329.pdf)；[NNAM FM-2](https://www.history.navy.mil/content/history/museums/nnam/explore/collections/aircraft/f/fm-2-wildcat--pacific-island-.html)。 |
| B-24D、B-25J、B-29 | 分别处理凸出玻璃鼻、B-25J 的鼻罩与座舱窗框、B-29 无台阶的玻璃鼻。[USAF B-24D](https://www.nationalmuseum.af.mil/Visit/Museum-Exhibits/Fact-Sheets/Display/Article/196286/consolidated-b-24d-liberator/)；[CAF B-25J](https://www.cafmn.org/north-american-b-25j-miss-mitchell.html)；[Doc B-29 修复](https://www.b29doc.com/gallery/)。 |
| SB2C-4、TBM-1C、PBY-5A | 校正 Helldiver 座舱、翼面和尾型，Avenger 腹部、舱罩及翼端，Catalina 两栖艇身与高翼支架。[Smithsonian SB2C-4](https://www.si.edu/es/object/archives/components/sova-nasm-xxxx-0356-ref1259)；[NHHC TBM-1C](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/80-G-238000/80-G-238779.html)；[NNAM PBY-5A](https://www.history.navy.mil/content/history/museums/nnam/explore/collections/aircraft/p/pby-5a-catalina.html)。 |
| D3A1、B5N2、D4Y2、B6N2 | 细化各自机鼻、座舱、机翼和尾部识别特征，不混用相近子型。见 [详细参考表](../JP_CARRIER_AIRFRAME_EXT_REF.md)。 |
| Ki-43-II、Ki-61-I、Ki-84-Ia、Ki-21-IIa | 分别校正机翼、进气、座舱和发动机短舱外观。[NHHC 战时三视资料](https://www.history.navy.mil/research/library/online-reading-room/title-list-alphabetically/j/japanese-operational-aircraft-cincpoa-105-45.html)；[Pima Ki-43-IIb](https://pimaair.org/museum-aircraft/nakajima-ki-43/)。Ki-43 二/三型合并识别图、Ki-21 亚型识别图不能单独作工厂级证据。 |
| G4M1 Model 11 | 用 AI 参考推敲外形，再回看一一型原型照片和比例模型；重做平尾尖端与垂尾过渡，修正外翼尖和浅色观察窗。AI 分图不同尺度，未用于网格测量。[NHHC G4M-1](https://www.history.navy.mil/our-collections/photography/numerical-list-of-images/nhhc-series/nh-series/NH-81000/NH-81962.html)；[Tamiya Model 11](https://www.tamiya.com/english/products/61049/index.html)。 |

## 验收

Godot 4.7.2 下，22 型均有四角度原生截图，图鉴 39 艘舰船和 22 型飞机均能加载。新增自动化检查测试 250 个身份的分配和 22 型的双侧、三位数、不共享贴字状态和移除行为，同时用实景入口检查编号和重置稳定性。现有 D4Y2、G4M1、B-25J、早期美机、舵面和图鉴回归脚本一并通过。
