# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 16 轮（底层架构清洁重构：零行为回归拆分膨胀脚本 + 打包工具自动递归发现；全套 9 项 QA 均 0 报错）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v4`：第 14 轮稀疏留白 4K 分层远景版
  - `v0.26.1-yuuri-ai-v1`：第 15 轮尤莉《森林之子》式自主探索 AI 版
  - `v0.26.1-clean-arch-v1`：本轮底层清洁与模块化架构整理版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`（本轮拆出）、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（均按用户指令，保持 100% 原公开接口兼容）：
    - 剧情与武器系统：`City012/story28.gd`、`City012/story/ch01_starry.gd`（本轮拆出）、`City012/rifle28.gd`（本轮拆出）、`City012/sfx_synth.gd`（本轮拆出）、`City012/bag28.gd`、`City012/qa28.gd`（本轮拆出）
    - 角色与车辆：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`（本轮拆出）、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`
    - 打包工具：`Tools/testpack.py`（本轮升级为自动递归扫描）
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮核心改动（零回归底层架构整理）

在后续继续叠加新层地图、章节剧情与人物/玩法系统前，对膨胀最明显的核心脚本做了一次**100% 行为等价的模块化拆解**，同时消除了手动维护打包白名单的隐患：

1. **升级打包工具为自动递归发现（`Tools/testpack.py`）**
   - 去掉手写硬编码 `.gd` / `.gdshader` 文件名白名单，改为递归扫描 `City012/` 下所有 `.gd`、`.gdshader`、`.gdshaderinc`、`.citybin`、`.citydata` 及 `memories/*.jpg`（自动跳过 `.godot/`、`__pycache__/`）。
   - 支持 `City012/story/` 等任意清晰子目录自动打包，并自动剔除 `base.pck` 中对应的旧 `.gdc` / `.gd.remap` 缓存，杜绝“新建模块忘加打包列表”的隐形坑。
2. **拆解剧情与武器巨石脚本 `story28.gd`（1,081 行 → 4 层单一职责模块）**
   - **`City012/sfx_synth.gd`（115 行）**：纯程序化 16-bit WAV 音效合成器（枪声、拉栓、压弹、空仓、击罐清脆声、拾取声）。
   - **`City012/rifle28.gd`（465 行）**：独立三八式步枪系统（履带车取枪/放回、右肩瞄准镜头、临界阻尼后坐力弹簧、弹道曳光、火星、黄铜弹壳抛壳物理、换弹与背包弹药联动、动态准星与命中叉 UI）。
   - **`City012/story/ch01_starry.gd`（246 行）**：第一章《星空》独立章节插件（`BEATS` 触发点、一层夜空规则、雪原营地木箱/提灯/干粮拾取点 + 5 个物理罐子靶场）。后续第 2 章、第 3 章按同样接口直接新增 `story/ch02_*.gd` 即可，不污染主导演脚本。
   - **`City012/story28.gd`（345 行）**：瘦身为章节无关的**剧情总导演**（字幕/配音队列、强制观景镜头 + 大字标题卡、底部交互提示条），并通过 GDScript property getter 完全兼容旧调用方（`story.yuuri_armed`、`story.aim_blend`、`story.mag`、`story.cans` 等），实现 0 调用改动。
3. **拆离远景生成模块（`weather.gd`：463 行 → 232 行）**
   - 将 3 层 4096×512 稀疏留白城市剪影绘制逻辑抽离至 **`City012/horizon_pano.gd`（231 行）**；`weather.gd` 回归纯粹的天气、昼夜与着色器参数驱动。
4. **拆离步枪专属 IK 模块（`walker18.gd`：756 行 → 665 行）**
   - 将三八式步枪挂载、持枪/举枪/拉栓/压桥夹换弹双手 IK 与枪口火光更新抽离至 **`City012/rifle_ik.gd`（108 行）**；`walker18.gd` 专注行走/奔跑/跳落/蹲坐基础全身运动学。
5. **精简主控脚本（`main.gd`：1,143 行 → 1,033 行）**
   - 将内联的 115 行剧情/背包/射击自动化测试抽离到 **`City012/qa28.gd`（103 行）**，与现有 `qa11.gd`–`qa25.gd` 规范完全统一；同时清理了 0 调用死函数 `ground_y()`。

---

## 2. 整理前后体积对比

| 模块 | 整理前 | 整理后 | 拆出职责模块 |
| --- | ---: | ---: | --- |
| `City012/story28.gd` | 1,081 行 | **345 行** | `sfx_synth.gd` (115)、`rifle28.gd` (465)、`story/ch01_starry.gd` (246) |
| `City012/weather.gd` | 463 行 | **232 行** | `horizon_pano.gd` (231) |
| `City012/walker18.gd` | 756 行 | **665 行** | `rifle_ik.gd` (108) |
| `City012/main.gd` | 1,143 行 | **1,033 行** | `qa28.gd` (103) + 清理死代码 |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 23 项，冲突 0 项`（全部新拆模块均为全新文件名，与 AI A 零冲突）。

---

## 3. 全套 9 项 QA 回归验证结果（全绿 0 报错）

| 测试项 | 结果 |
| --- | --- |
| `--map-check --story28`（剧情/干粮/背包/取枪/射击/换弹/还枪） | **`STORY28 ERRORS 0`** |
| `.\开发试玩.cmd --check`（含 `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --pair21` | **`WALK21 ERRORS 0`** |
| `--map-check --path --motion22` | **`MOTION22 ERRORS 0`** |
| `--map-check --path --mount23` | **`MOUNT23 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 4. 回退步骤

- 仅回退本轮底层架构整理：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-yuuri-ai-v1` 并跑 `.\开发试玩.cmd --check`。
- 随时切换历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`。
