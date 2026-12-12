# AIR-DE · 德国飞机静态外观

现版展品采用[三国统一涂装](NATIONAL-PAINT.md)。照片中的颜色差异仅作资料记录。

2026-12-12 · Godot 4.7.2 Stable · Compatibility

后续[三国复查](TRI-AUDIT.md)合并了零战的展厅选项。现有 162 项展品，独立航空展厅可按国家筛选。下文记录德国 12 型首次接入时的状态。

三批 12 型均已在[完整展厅](../../showcase/archive_gallery/viewer.tscn)逐项加载。打开该场景按 F6，在下拉列表选 Ar 196 A-5，再按 PageDown 顺序切换。按 V 查看其他角度。原有 129 艘舰、22 型飞机保留原顺序。新增飞机在目录末尾，完整展厅共 163 项。

单独检查飞机时使用[德国飞机查看器](../../showcase/aircraft_gallery/viewer.tscn)。以鼠标左键拖动旋转、右键平移、滚轮缩放。按左右方向键切换机型，V 循环切换六个预设视角，R 恢复当前视角。独立查看器和完整展厅读取相同的模型文件。

每型只有一套[可编辑场景](../../aircraft/de_archive/)，包含机身、机翼、尾翼、座舱和各机型专有外形。展厅按条目分配机号。检查图另用 01 至 12 对应 DE-A01 至 DE-A12，导出的 GLB 不带机号。默认港湾、舰上与机场摆位、飞行和战斗逻辑均未改动。

## 展品与资料边界

[选版记录](../design/german-aircraft.md)给出拟复现年代和出处。[逐图记录](../references/aircraft/de_archive/sources.json)列出 42 份采用的参考影像，附图像链接、原页面、像素大小、文件指纹及适用部位。展品涂装统一按游戏调色，不据此判断个体身份。未生成独立的 AI 风格目标图。下列截图均由实际 Godot 场景渲染。

| 编号 | 单一展模 | 已体现的外形 | 仍需核实 |
|---|---|---|---|
| DE-A01 | [Ar 196 A-5](../references/aircraft/de_archive/checks/DE-A01-angle.webp) | 双浮筒、撑杆、长座舱 | 两个馆藏个体的履历不同，未与早期舰模同框 |
| DE-A02 | [Fw 200 C-8](../references/aircraft/de_archive/checks/DE-A02-angle.webp) | 四发长翼、窗列 | 复原机混用不同机体，晚期窗列待同期照片确认 |
| DE-A03 | Bf 109 K-4 | 细机身、收窄翼尖 | 主要依据 K-4 绘图，仍缺同期整机照片 |
| DE-A04 | [BV 138 C-1](../references/aircraft/de_archive/checks/DE-A04-angle.webp) | 短艇身、双尾梁、高置中间机舱 | 俯视色块与艇底为推定 |
| DE-A05 | [Fw 190 D-13](../references/aircraft/de_archive/checks/DE-A05-angle.webp) | 长机鼻、舱罩弧线、风挡分框 | 采用序号 836017 的馆藏展照，排除旧 D-12 文件 |
| DE-A06 | [Ju 87 G-2](../references/aircraft/de_archive/checks/DE-A06-angle.webp) | 折线机翼、固定轮罩 | 排除 1970 年展出时的错误涂装 |
| DE-A07 | Ju 88 S-3 | 弧形机首、紧凑双发机身 | 1944 年图主要覆盖机首，翼尾参考同系列 |
| DE-A08 | [He 111 H-20](../references/aircraft/de_archive/checks/DE-A08-angle.webp) | 连续玻璃机鼻、分组侧窗 | 依据馆藏 78/A/1033 的 1944 年实物，明确为运输用途，系列交付顺序见选版记录 |
| DE-A09 | [Do 24 T-3](../references/aircraft/de_archive/checks/DE-A09-angle.webp) | 高翼、三发、侧浮体 | 馆藏机由两架飞机组合，西班牙时期照片仅作大形参考 |
| DE-A10 | Ju 52/3m g14e | 方形机身、波纹蒙皮、固定起落架 | 现有战时照片早于拟展时期 |
| DE-A11 | Bf 110 G-4 | 长座舱、低翼、双垂尾 | 馆照有文件名与图注冲突，未据此推定同期细节 |
| DE-A12 | [Me 262 A-1a](../references/aircraft/de_archive/checks/DE-A12-angle.webp) | 后掠翼、低置双舱 | 馆照均为同一个体，尚缺独立的战时涂装证据 |

## 网格与展示检查

- 在同一台正交相机下逐型看前斜、侧面、正面、俯视、机腹和后斜，共 72 张 1440 × 960 检查图。单机分别构图，图集的等比例页按实际包围盒和取景宽度统一比例。
- 调整了 Fw 200 与 BV 138 的机号留白、Ju 87 轮罩上缘、Me 262 的整流罩和侧面图层。BV 138、Do 24 中间桨叶与座舱相交的问题已修正。对 Me 262 部分三位数机号无法投影的小三角面，补充面内插值，保留原有射线检查。
- Blender 4.3.2 的三角网格检查覆盖 277 个实体图层，均能沿接触关系连到机身。24 个翼下外壳和 7 个背部外形件都与对应表面接触，未发现检查项规定的异常穿插。另用临时副本移开一处外壳，检查正确报错。两侧涂装等有意偏离表面的图层不计入实体。
- 该检查按命名图层进行，不能排除同一图层内每个独立小面的瑕疵。外形件只表示游戏中的静态轮廓。没有对真实武器的型号、安装、运转或使用作验证，也未接入游戏武器系统。未验收地面接地、吃水或动态姿态。

## 自动检查与导出

| 检查 | 结果 |
|---|---|
| Godot 导入及展厅选择 | 12 型，570 项检查通过 |
| 独立查看器 | 通过 72 个预设取景、旋转、缩放、平移、复位和循环选机 |
| 机号投影、替换、清除与实例隔离 | 34 型，808 项检查通过 |
| 材质与选择器 | 129 艘舰和 34 型飞机通过 |
| 舰船目录回归 | 6,333 项检查通过，含 8 艘复查船舶 |
| Khronos glTF Validator | 12 个 GLB，0 错误、0 警告。信息提示包括 Godot 单根节点扩展及未使用的切线 |
| Godot 与 Blender 分别重新导入 GLB | 301 个网格全部带贴图，含 24 个涂装图层 |
| 图集 | 校验 12 个下载文件、72 个视图、资料链接绑定、等比例视图和翻页。未在浏览器实测 WebGL 拖动 |

Godot 4.7.2 的 [glTF 读取逻辑](https://github.com/godotengine/godot/blob/4.7.2-stable/modules/gltf/gltf_document.cpp#L1460)会在读取本图元的颜色前判断材质选项。直接回读单图元顶点色 GLB 时可能丢失涂装显示。飞机导出时使用内嵌 32 × 32 像素的调色板，每个纯色三角面指向对应色块中心。已比对转换前后所有三角面的颜色、顶点位置、法线和索引。Godot 原生场景仍使用顶点色。

在仓库根目录依次运行以下命令，检查图需要本地渲染设备。模型文件的导出和图集生成无需修改默认场景。以下路径指向临时输出目录。

```sh
python3 tools/verify.py --owner AirDE import
python3 tools/verify.py --owner AirDE --timeout 360 test \
  res://tests/model_audit/test_german_aircraft.gd \
  res://tests/model_audit/test_aircraft_gallery.gd \
  res://tests/model_audit/test_aircraft_numbering.gd \
  res://tests/model_audit/test_archive_finish.gd \
  res://tests/model_audit/test_fleet_editions.gd

out="$(mktemp -d)"
python3 tools/verify.py --owner AirDE --timeout 360 godot --render -- \
  --audio-driver Dummy --script res://tests/model_audit/render_german_aircraft.gd -- "$out/photos"
python3 tools/verify.py --owner AirDE godot -- --headless --audio-driver Dummy \
  --script res://tools/fleet_review/export_studies.gd -- "$out/models" \
  DE-A01 DE-A02 DE-A03 DE-A04 DE-A05 DE-A06 DE-A07 DE-A08 DE-A09 DE-A10 DE-A11 DE-A12
blender -b --factory-startup --python-exit-code 1 \
  -P tools/fleet_review/check_aircraft.py -- "$out/models"
python3 tools/fleet_review/build_aircraft.py "$out/photos" "$out/models" "$out/air" --project "$out/Godot"
```

可在 Godot 4.7.2 中导入输出的 `Godot/project.godot`，按 F5 启动独立查看器。直接打开 `air/index.html` 可离线查看静态图集。要增加在线旋转视图，向最后一条命令追加 `--viewer` 和解包后含 `package.json` 的 `@google/model-viewer@4.1.0` 目录，用 HTTP 提供生成的整个目录。查看组件和许可随图集一起复制，GLB 自带材质和贴图。
