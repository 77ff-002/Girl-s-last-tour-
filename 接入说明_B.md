# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 35 轮（彻底清除水坝落水点残留的实心蓝色条纹扁球穿帮并柔化落水雾气衔接；按原片第 2 集还原「小千说完『所以……差不多也该来了吧。』后 9 个圆形排水口才轰然开闸涌水」的动态泄洪演出；无头 + 实机 GPU + 全套回归全绿）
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
  - `v0.26.1-ep02-v1`：第 28 轮第二集第一版完整可玩剧情与 12 条精选语音接入版
  - `v0.26.1-spatial-audio-v1`：第 29 轮 3D 方位音频系统、柔和脚步声、去重 BGM 与移除第一章结语版
  - `v0.26.1-studio-ost-v1`：第 30 轮 4 首末广健一郎原曲完整版 OGG 接入版
  - `v0.26.1-anime-ost-v1`：第 31 轮原片配乐节奏与单轨电影级顺序切歌重构版
  - `v0.26.1-ambient-dawn-v1`：第 32 轮真实风声环境底床、半履带摩托引擎/履带 3D 音效与 11.5s 拂晓超长淡出版
  - `v0.26.1-vivid-starry-v1`：第 33 轮水彩银河、四层闪烁星场、新月流云与自然流星实机精调版
  - `v0.26.1-sky-cam-engine-v1`：第 34 轮星空剪影遮挡与疏密调优、标题页静音、第三人称视角与原片摩托音效版
  - `v0.26.1-dam-surge-v1`：本轮水坝落水点扁球穿帮修复与原片语音触发泄洪演出版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/dam_water28.gd`（本轮瀑布音效升级 3D 方位发声）、`City012/art/water28.gdshader`、`City012/art/waterbed28.gdshader`、`City012/art/splash28.gdshader`、`City012/art/rainbow28.gdshader`、`City012/art/spray26.gdshader`、`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 音频、剧情与系统模块（本轮更新 `sfx_synth.gd`、`walk18.gd`、`main.gd`、`story28.gd`、`rifle28.gd`、`audio28.gd`、`story/ch02_bath.gd`、`dam_water28.gd`、`qa28.gd`）：
    - 水坝碰撞与几何修复：`City012/pilgrim.gd`、`City012/terrain.gd`、`City012/world.gd`
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 多章节剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/story/ch02_bath.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/voices/ep02/*.wav`、`City012/bgm/*.ogg`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（第 35 轮 · 水坝落水穿帮修复与原片语音触发泄洪）

1. **彻底移除水坝落水点的实心蓝色条纹扁球穿帮（`City012/terrain.gd` + `City012/art/water28.gdshader`）**
   - 删除 `terrain.gd` 中遗留在 9 个排水口下方水面处的 4 层旧版实心不透明扁球（`w.ball(..., Color("a4cacc"))`，此前被描边着色器勾出粗黑边并带青色条纹，浮在新水面之上）。
   - 优化 `water28.gdshader` 瀑布水柱底部渐隐（`UV.y 0.78→1.0`）与冲击白沫外缘柔化（`0.58→1.0`），让落水自然溶入翻涌白沫与上升水雾中。
2. **还原原片第 2 集：小千说完「所以……差不多也该来了吧。」后才开闸涌水（`City012/dam_water28.gd` + `City012/art/water28.gdshader` + `City012/art/spray26.gdshader` + `City012/story28.gd` + `City012/story/ch02_bath.gd`）**
   - 默认抵达水坝时，9 个巨型圆形排水口保持**干涸静谧**（隐藏水柱、冲击白沫、喷雾粒子与下游溢流，浅水池平静如镜，仅保留楼上热水泡澡管独立出水）。
   - 当玩家触发 `ep2_dam_arrive`（`ep02_05`）并播到 `13.4s`（紧接小千说完*「所以……差不多也该来了吧。」*、尤莉问*「来？什么要来了？」*）时，自动触发 `release_outfalls()` 动态泄洪：
     - 9 个排水口带轻微随机错峰，水柱实体从管口喷涌而出、沿抛物线砸向水面（`0→1.55s`）；
     - 水柱落入浅水池瞬间激起翻涌白沫、冲天水雾（`OutfallSpray`）、向外扩散的物理水波涟漪，以及由静渐响的 3D 瀑布轰鸣声，并在 `2.2s` 后开启远端溢流跌水；
     - 读档若已过 `ep2_dam_arrive` 则自动恢复泄洪态，并在 `ep2_dam_pool`/`ep2_dam_drain` 加设幂等兜底。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28`（无头 + 实机 OpenGL GPU） | `STORY_DAM_WALK true (surge=[true, true] water=true wade_fx=true)`、`STORY_EP02 true`，**`GPU_ERR_COUNT=0` / `STORY28 ERRORS 0`** |
| `.\开发试玩.cmd --check`（全套 23 项回归） | 全部 **0 报错 / `CHECK OK`** |
| 双人冲突检查（`对比双方改动.py --only-b`） | **冲突 0 项** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 71 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮完整原曲接入：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-spatial-audio-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`、`v0.26.1-ep02-v1`、`v0.26.1-spatial-audio-v1`。
