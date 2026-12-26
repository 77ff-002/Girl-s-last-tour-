# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 32 轮（补齐层次丰富的真实环境音、半履带摩托引擎怠速/加速与履带滚动 3D 音效，并把背景音乐柔和融入环境底床；第一章闪白后 BGM 淡出时长从 5.5s 延长至 11.5s；无头 + 实机 GPU 全套 QA 全绿）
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
  - `v0.26.1-ambient-dawn-v1`：本轮真实风声环境底床、半履带摩托引擎/履带 3D 音效与 11.5s 拂晓超长淡出版（当前最新）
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

## 1. 本轮核心改动（第 32 轮 · 环境音 / 车声 / 风声底床与闪白长淡出）

1. **重建自然流动的废墟风声与空间环境底床（`City012/sfx_synth.gd` + `City012/weather.gd`）**
   - 新增 `make_ambient_wind_wav()`（6.0 秒无缝循环冷风与空旷废墟空气感，完全摒弃原先刺耳白噪底噪）。
   - 在 `weather.gd` 中接入常驻 `ambient_wind_sfx`：室外开阔雪原/高架桥随阵风波形与骑行车速自然呼吸起伏（`-18.5 dB` ~ `-13.8 dB`）；驶入地下隧道或室内时平滑降调闷沉（`-6.8 dB`、低音调 `0.78`）变成真实的封闭混凝土空间底噪；第二集暴风雪来临时平滑交接给呼啸暴风雪音轨；对话时轻柔闪避 `-2.5 dB`。
2. **重做真实的半履带摩托引擎与履带滚动 3D 音效（`City012/sfx_synth.gd` + `City012/main.gd`）**
   - 淘汰原版极小声且发虚的 `res/motor.wav`，新合成 `make_kettenkrad_wav()`（温暖低沉的四冲程老式军用摩托突突脉动与排气质感）与 `make_track_clatter_wav()`（橡胶块与钢制履带压雪/压路滚动作响），双源均为 `AudioStreamPlayer3D` 分别锚定车头引擎舱与后部履带。
   - **怠速有声、加速饱满、隧道共鸣**：驾驶静止时保持温暖轻柔的怠速突突声（`-15.5 dB`），加速时音量与音调平滑攀升至 `-6.2 dB`，进入隧道/顶棚下自动增强 `+2.6 dB` 管道回响；下车步行或进入泡澡/篝火过场时平滑熄火淡出；角色说话时轻度压低 `-3.2 dB` 不抢人声。
3. **BGM 柔和融入背景 + 闪白后 11.5 秒超长诗意淡出（`City012/audio28.gd` + `City012/qa28.gd`）**
   - 在风声、车声与环境音建立后，将原曲 BGM 基准响度整体微降 `1.5–2.0 dB` 并拉长淡入时间（`3.4–3.6s`），让音乐真正从环境空气里缓缓浮现，成为沉浸感十足的「背景音乐」。
   - 第一章拂晓闪白转白天后的 BGM 淡出时长由 **`5.5s` 延长至 `11.5s`**（留白增至 `24s`），闪白散去见到晨光后，音乐还会温柔萦绕近 9 秒再慢慢消融在清晨微风中。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_CH1_DAWN true (fade_s=11.5 bgm_fade=0.94)`、`STORY_AUDIO_3D true (amb=true mot_db=-15.5 seq_cinema=true)`、`STORY_EP02 true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | 全部 3D 引擎/履带/环境风音频节点与着色器实机运行 **0 报错**（`GPU_ERR_COUNT=0`、`STORY28 ERRORS 0`） |
| `.\开发试玩.cmd --check` + `--climate27` | **`WALK25 ERRORS 0` / `CHECK OK`**，天气回归 0 报错 |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 71 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮完整原曲接入：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-spatial-audio-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`、`v0.26.1-ep02-v1`、`v0.26.1-spatial-audio-v1`。
