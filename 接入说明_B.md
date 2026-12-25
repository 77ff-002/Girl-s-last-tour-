# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 28 轮（第二集第一版完整可玩流程：12 条精选纯干人声接入 + 暴风雪行车 + 破管热水泡澡互动 + 仓库篝火烧书过夜天明 + 水坝语音/彩虹运镜 + 浅水区捞鱼入包与鱼类讨论；0 原版场景模型破坏性修改，方便后续独立撤回建模）
- **交付时间**：2026-12-26
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v4`：第 14 轮稀疏留白 4K 分层远景版
  - `v0.26.1-yuuri-ai-v1`：第 15 轮尤莉《森林之子》式自主探索 AI 版
  - `v0.26.1-clean-arch-v1`：第 16 轮底层清洁与模块化架构整理版
  - `v0.26.1-ep01-voice-v1`：第 17 轮 EP01 纯干人声语音接入版
  - `v0.26.1-chalk-ui-v1`：第 18 轮手绘粉笔风互动气泡与 3D 按需引路线版
  - `v0.26.1-ep01-canon-v1`：第 19 轮第一章原片剧情顺序与实听字幕精校版
  - `v0.26.1-ep01-spacious-v1`：第 20 轮三块红 X 空地大空间排布与两段式开箱口粮版
  - `v0.26.1-ost-starryfx-v1`：第 21 轮原版 BGM、原版「星 空」字体与 50ms 字幕精校版
  - `v0.26.1-ch1-dawn-skymeteors-v1`：第 22 轮天空幕布真实流星、舒缓星空运镜与第一章闪白转白天版
  - `v0.26.1-unified-chalk-ui-v1`：第 23 轮全游戏手绘粉笔 / 手记 UI 统一风格重构版
  - `v0.26.1-ch1-polish-v1`：第 24 轮第一章实玩 5 项集中打磨版
  - `v0.26.1-ep02-blizzard-v1`：第 25 轮第二集暴风雪天气系统版
  - `v0.26.1-dam-walk-water-v1`：第 26 轮水坝空气墙/穿模修复 + 清澈水面、活鱼与管口喷涌水流版
  - `v0.26.1-water-wade-rainbow-v1`：第 27 轮水体焦散法线升级 + 踩水涟漪水花音效 + 语音触发淡淡彩虹版
  - `v0.26.1-ep02-v1`：本轮第二集第一版完整可玩剧情与 12 条精选语音接入版（当前最新；零原版地图模型改动，适合作为后续改建模前的安全基线）
- **双人边界说明**：
  - B 职责改动：`City012/art/water28.gdshader`、`City012/art/waterbed28.gdshader`、`City012/art/splash28.gdshader`、`City012/art/rainbow28.gdshader`、`City012/art/spray26.gdshader`、`City012/dam_water28.gd`、`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 剧情、交互与系统模块（本轮新增 `story/ch02_bath.gd`、`voices/ep02/ep02_01..12.wav`，更新 `story28.gd`、`guide28.gd`、`title_fx28.gd`、`bag28.gd`、`sfx_synth.gd`、`walk18.gd`、`main.gd`、`qa28.gd`）：
    - 水坝碰撞与几何修复：`City012/pilgrim.gd`、`City012/terrain.gd`、`City012/world.gd`
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 多章节剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/story/ch02_bath.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/voices/ep02/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（第二集第一版完整流程）

1. **接入用户精选 12 条 EP02 纯干人声与实听精校字幕（`City012/voices/ep02/ep02_01..12.wav` + 新增 `City012/story/ch02_bath.gd`）**
   - 逐条实听用户手工筛选的 `EP02_C0001..0012` 全部 12 条纯干人声，精准区分千户/尤莉说话人并编写毫秒级同步中文字幕；无任何虚构/未配音假字幕。
   - `story28.gd` 升级为干净的多章节路由架构（`chapters = [ch01, ch02]`），同时不破坏 `ch01_starry.gd` 任何已有逻辑。
2. **完整串联第二集 7 段可玩流程（含 `Z` 粉笔引路与手绘互动气泡）**
   - **穿过暴风雪 → 驶入第 72 地上发电所**：进入西行雪路触发暴风雪与 `ep02_01` → `ep02_02` → 发电所岔口 `ep02_03` → 破管旁 `ep02_04`（「是热水！」）。
   - **破管热水泡澡互动（`F 泡个热水澡`）**：柔雾转场后，千户与尤莉摘下头盔背包整齐放在池边、头顶叠好的白毛巾惬意泡在冒着蒸汽的蓝绿热水槽中；按 **`F`** 可在热水里拍水嬉闹并泛起涟漪与水花，按 **`Space`** 起身离开。
   - **仓库篝火过夜互动（`F 围火取暖`）**：二人围坐仓库篝火烤手取暖（配专属无缝木柴噼啪声 `make_campfire_wav()`、飘浮火星与旧书堆）；按 **`F`** 尤莉偷偷添一页旧书进火堆引燃火光与千户侧目反应；按 **`Space`** 休息至天明，柔和夜转白昼过渡后暴风雪彻底放晴。
   - **水坝顶护栏与下行钢梯**：坝顶停车依次触发 `ep02_05`（要来水了）→ `ep02_06`（攒了很多水）→ `ep02_07`（排水系统对话），走到钢梯口触发 `ep02_08`（准备步行下去）。
   - **走下浅水区 → 语音触发淡淡彩虹**：步入浅水依次触发 `ep02_09`（到处都是一片湛蓝）→ `ep02_10`（注意脚下）→ `ep02_11`（天空与大海的对话）；当 `ep02_11` 播至 `23.8s` 尤莉喊出「快看快看，小千！」时，大坝水雾中缓缓浮现淡淡的彩虹，并在 `31.2s`（「哇——！」）轻柔偏转镜头望向瀑布与彩虹（`Space` 可跳过）。
   - **捞起浅水鱼入包与鱼类讨论（`F 捞起水里的鱼`）**：浅水区孤岛旁可交互捞起银蓝小鱼，获得背包物品 **`浅水鱼`**（`bag28.gd`）并触发 `ep02_12`（关于鱼与大海的讨论）；同时附近 12 条游动活鱼也支持靠近按 `F` 徒手抓鱼。
3. **快捷试玩入口与后续建模安全隔离**
   - 「快捷传送选点」更新为 **`第二集剧情：泡澡与水坝`** 一键直达第二集暴风雪起点。
   - 第二集全部新增道具严格挂在独立 `Ep02Props` 节点下，**未对 `Spillway.glb` 或原版场景建模做任何破坏性修改**；后续改建模可直接独立提交，随时可安全回退到 `v0.26.1-ep02-v1`。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_EP02 true (wavs12=true bliz=true bath=true camp=true rb=true fish=true)`、`STORY_DAM_WALK true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | 全部着色器与第二集完整剧情/泡澡/篝火/彩虹/捞鱼流程 **0 报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --qa15` | `SAMPLES 15784 errors 0` |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 3. 回退步骤

- 仅回退本轮第二集剧情（保留水体与彩虹升级）：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-water-wade-rainbow-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`、`v0.26.1-ep02-v1`。
