# 三国舰机的游戏配置覆盖检查

2026-12-12 · [目录检查 7aaef99](https://github.com/yingshu0218/pacific-warfare/commit/7aaef996607445f5297eb97a2f9cf63de1c1472b) · [实例检查 6b45270](https://github.com/yingshu0218/pacific-warfare/commit/6b452702b02a5b2f04952806ceeea9380e15933c) · Godot 4.7.2 Stable · Linux x86-64

**全量同版检查未通过。** 162 个在展条目中，只有 8 个与对局定义的编号、时期、模型路径、国家和类别全部相符。其余 154 个分为以下三种情况。对局中使用的 12 份舰机定义都标为 `provisional`，仍待核实。

[查看逐舰、逐机清单](unit-catalog/coverage.csv) · [检查脚本](../../tests/test_unit_catalog_coverage.gd) · [展厅目录](../../data/visual_catalogs/all_exteriors.json)

| 国家 | 类别 | 同版对局定义 | 仅有早期对局定义 | 仅演练 | 仅展厅 | 合计 |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| 美国 | 军舰 | 1 | 2 | 0 | 51 | 54 |
| 美国 | 飞机 | 3 | 0 | 0 | 8 | 11 |
| 日本 | 军舰 | 1 | 2 | 0 | 48 | 51 |
| 日本 | 飞机 | 3 | 0 | 0 | 7 | 10 |
| 德国 | 军舰 | 0 | 0 | 24 | 0 | 24 |
| 德国 | 飞机 | 0 | 0 | 12 | 0 | 12 |
| **总计** | | **8** | **4** | **36** | **114** | **162** |

## 模型实例检查

[实例测试](../../tests/model_audit/test_model_scene_bindings.gd)在原生工程中加载游戏场景，把时钟保持在第 0 步。逐个比对场景指定的单位、模拟状态、画面数据和界面标识，核实每个单位都有独立的模型实例、正确的场景路径和网格节点。统计只计入场景登记的舰机，排除地面单位和港口布景。

完整检查加载了全部 36 个场景，逐项核对 511 个舰机实例。实例均符合各自的场景定义。其中 98 个实例按场景指定加载了较早的模型。同一型号可以在多个场景中重复出现，实例数与展品数分开统计。

| 类别 | 同版实例 | 早期版本实例 | 实例总数 |
| --- | ---: | ---: | ---: |
| 军舰 | 39 | 98 | 137 |
| 飞机 | 374 | 0 | 374 |
| **合计** | **413** | **98** | **511** |

快速检查用两个场景创建了 25 个实例，覆盖全部 12 种对局舰机定义。21 个实例与展厅同版，4 个使用早期版本。新增定义如果没有在这两个场景中出现，快速检查会报出遗漏的编号。

在独立副本中先核对未改动的实例，再临时改错界面编号、画面编号和场景路径，让两个单位共用模型，并移除一个实例引用。测试识别了全部五类异常。这些改动只存在于测试进程的内存中。

### 展示与演练

- [外观检视](../../tests/model_audit/test_exterior_inspection.gd)逐项切换国家、类别和展品。162 个展品的根节点均保持暂停。每个展品检查六个相机视角，共 972 次取景范围检查。无窗口运行，未截图。
- 全览入口逐个切换 162 个条目，检查旧实例释放、当前场景、可见几何和页面标题。下表只统计界面实际显示的文字，未触发同步演示。
- [北海演练](../../tests/test_north_sea_view.gd)通过编组界面轮换加载德国 24 艘舰和 12 型飞机，检查场景路径和初始姿态等，208 项检查全部通过。

| 全览界面文字 | 军舰 | 飞机 | 合计 | 其中与对局同版 |
| --- | ---: | ---: | ---: | ---: |
| 静态外观对照 | 113 | 33 | 146 | 6 |
| 同步演示 | 16 | 0 | 16 | 2 |

展厅标签和对局版本是两个独立的检查项。以上结果只说明游戏模型的加载和版本关系，无法据此确认武器功能或历史配装。

## 版本差异

[展厅](TRI-AUDIT.md)按现行规则只显示同一单位的一版。1 个被替代的飞机条目仍可加载供兼容使用，不计入 162 个在展条目。下表四艘舰的对局记录对应更早的模型，脚本按两边的固定编号关联，单独统计。

| 展厅编号 | 舰名 | 在展时期 | 对局时期 | 早期版本实例数 |
| --- | --- | --- | --- | ---: |
| US01 | 埃塞克斯号 | 1945-05-20 | 1944-04-15 | 10 |
| US03 | 衣阿华号 | 1945-03 | 1944-12-28 | 28 |
| JP02 | 大和号 | 1945-04 | 1944-04 | 28 |
| JP03 | 雪风号 | 1945-04 | 1942-06-04 | 32 |

[北海演练](NORTH-SEA.md)使用单独的目录，36 个德国条目可在该场景中加载。其余 114 个条目在本次核对的两个运行目录中均没有对应定义。

## 数据检查

- [主目录加载器](../../scripts/simulation/state/definition_catalog.gd)成功解析并校验 17 个单位文件及其关联数据。统计范围仅含 6 艘舰和 6 型飞机，另有 5 个地面单位不计入舰机覆盖。
- 12 份对局舰机定义中，8 份只在主表登记，1 份同时在主表和独立任务表登记，3 份只在独立任务表登记。清单的最后一列记录数据所在位置，空白表示未关联到对局定义。检查只判断记录存在、能够读取且引用有效。
- 原生工程 36 个场景含 511 条舰机引用。默认 Web 资源包 35 个场景含 487 条舰机引用，未包含 `qj02_geography.json`。两边均覆盖同一组 12 个对局舰机编号，未发现断链。
- 原生工程能找到 162 个在展模型场景。隔离后的 Web 资源包能找到其中的 44 个，分别为 8 个同版对局条目和 36 个演练条目。资源包另含 4 艘舰的早期对局模型。两边的目录清单逐字节相同，清单不代表所有模型都打入 Web 包。
- 在临时工程中分别模拟漏掉展品、日期更改、编号重复和场景文件缺失，四次均被检查捕获。检查也会拒绝在含源码的目录中验证导出包，以免本地文件补上包中缺失的资源。

## 软件加载耗时

每组预热 10 次，随后计时 200 次。每次新建目录，加载与校验全部单位及依赖文件，再读取全部 12 份舰机定义。使用原生 Godot 无窗口模式。耗时单位为毫秒，P95 表示 95% 的样本在该时间内完成。

| 操作 | 原生工程中位数 | 原生工程 P95 | 独立资源包中位数 | 独立资源包 P95 |
| --- | ---: | ---: | ---: | ---: |
| 加载并校验目录 | 16.318 | 24.651 | 15.610 | 19.898 |
| 批量读取 12 份舰机定义 | 1.889 | 3.604 | 1.702 | 2.633 |

本次计时范围仅限游戏软件读取数据。未运行武器效能测试、历史配装核定或浏览器帧率测试。未修改游戏配置和模拟参数。

## 复验方式

从独立检出目录运行。需要 Godot 4.7.2 及同版 Web 导出模板。两份 CSV 和临时资源包写入临时目录。统一验证脚本会输出报告路径，详细计时在同目录的 `01-output.log`。

```sh
set -e
out="$(mktemp -d)"
python3 tools/verify.py --owner CatalogReview --timeout 360 import
python3 tools/verify.py --owner CatalogReview --timeout 420 test \
  res://tests/model_audit/test_exterior_inspection.gd res://tests/test_north_sea_view.gd \
  res://tests/model_audit/test_model_scene_bindings.gd
python3 tools/verify.py --owner CatalogReview --timeout 1200 godot -- \
  --script res://tests/model_audit/test_model_scene_bindings.gd --audio-driver Dummy -- --all-scenarios
python3 tools/verify.py --owner CatalogReview --timeout 360 test \
  res://tests/test_simulation_definitions.gd res://tests/test_configuration_label.gd \
  res://tests/model_audit/test_archive_finish.gd
python3 tools/verify.py --owner CatalogReview --timeout 360 godot -- \
  --script res://tests/test_unit_catalog_coverage.gd -- --benchmark --csv="$out/source.csv"
cmp "$out/source.csv" docs/deliveries/unit-catalog/coverage.csv

python3 tools/build_first_playable.py --owner CatalogReview --scene expanded
python3 tools/audit_first_playable_pack.py
printf 'config_version=5\n' > "$out/project.godot"
cp build/first-playable/index.pck "$out/index.pck"
cp tests/test_unit_catalog_coverage.gd "$out/check.gd"
python3 tools/verify.py --owner CatalogReview --project "$out" --timeout 360 godot -- \
  --main-pack "$out/index.pck" --script "$out/check.gd" --audio-driver Dummy -- \
  --benchmark --csv="$out/pack.csv"
cmp "$out/source.csv" "$out/pack.csv"
```

默认检查只要求目录有效。以下命令额外要求所有展品都有同版对局定义。当前应返回非零状态，日志显示 `INCOMPLETE: 154`，不应把它算作全量通过。

```sh
python3 tools/verify.py --owner CatalogReview godot -- \
  --script res://tests/test_unit_catalog_coverage.gd -- --require-match
```
