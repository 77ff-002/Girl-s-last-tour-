# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 29 轮（全场景 3D 空间方位音频系统 + 柔和自然多变体 3D 脚步声 + 第一章 BGM 取消循环重复 + 移除第一章结束文字提示；实机 OpenGL GPU 零报错 + 6 项 QA 全绿）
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
  - `v0.26.1-spatial-audio-v1`：本轮 3D 方位音频系统、柔和脚步声、去重 BGM 与移除第一章结语版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/dam_water28.gd`（本轮瀑布音效升级 3D 方位发声）、`City012/art/water28.gdshader`、`City012/art/waterbed28.gdshader`、`City012/art/splash28.gdshader`、`City012/art/rainbow28.gdshader`、`City012/art/spray26.gdshader`、`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 音频、剧情与系统模块（本轮更新 `sfx_synth.gd`、`walk18.gd`、`main.gd`、`story28.gd`、`rifle28.gd`、`audio28.gd`、`story/ch02_bath.gd`、`dam_water28.gd`、`qa28.gd`）：
    - 水坝碰撞与几何修复：`City012/pilgrim.gd`、`City012/terrain.gd`、`City012/world.gd`
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 多章节剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/story/ch02_bath.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/voices/ep02/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动

1. **重做柔和、自然的多变体 3D 脚步声（`City012/sfx_synth.gd` + `City012/walk18.gd` + `City012/main.gd`）**
   - 彻底淘汰原先过大且生硬单一的 `res/step.wav`；新增 `make_footstep_wav()`（区分**雪地轻踩压缩声**与**混凝土/钢板沉闷胶底声**，各 4 套独立变体不连播重复）与 `make_land_wav()` 柔和落地声。
   - 千户与尤莉各自配备独立 `AudioStreamPlayer3D` 发声点，直接绑定到**每次落脚的靴子世界坐标**；步行音量降至舒适克制的 `-18.5 dB`（千户）/ `-20.5 dB`（尤莉），跑步与跳跃落地同步柔和化，涉水脚步/水花也升级为 3D 空间发声。
2. **全场景 3D 空间方位音频系统（`City012/story28.gd` + `City012/rifle28.gd` + `City012/main.gd` + `City012/story/ch02_bath.gd` + `City012/dam_water28.gd`）**
   - **角色人声方位化**：`voice_player` 与 `bark_player` 升级为 `AudioStreamPlayer3D`（`unit_size = 7.5`、`panning_strength = 1.65`），实时追踪说话人真实头部坐标（步行时追踪千户/尤莉头部骨骼，驾驶时千户在前把、尤莉在后座），并提前 0.95s 预判下一句说话人平滑切位；加载器自动将任何立体声人声混缩为单声道以确保清晰左右耳方位感。
   - **世界音效方位化**：枪声/拉栓/换弹/空仓响绑定至尤莉枪口；罐子金属击中声（`sfx_ding`）在**罐子真实命中点**发声；履带车引擎绑定车体底盘；第二集仓库篝火与水坝瀑布/热水破管均升级为 3D 空间源。
3. **消除第一章背景音乐反复循环（`City012/audio28.gd`）**
   - 取消 `bgm_starry` 与 `bgm_main` 的无缝硬循环（改为 `LOOP_DISABLED` 单次播放 + 结尾 4 秒自然淡出）。
   - 地下隧道保持静谧，出隧道与星空段落仅播放一次 `bgm_starry`，雪原探索段落自然留白 12 秒后仅播放一次 `bgm_main`，播完后归于清静环境音不再反复重播；闪白转白天时若仍在播放则 5.5 秒平滑淡出。
4. **移除第一章结束文字横幅（`City012/story28.gd`）**
   - 删除 `begin_dawn_transition()` 中的 `"第一章 · 星空  完 · 驶向第 72 地上发电所"` 顶部提示，只保留纯净的暖白拂晓闪白转白天过渡。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_CH1_DAWN true (no_banner=true bgm_fade=0.86)`、`STORY_AUDIO_3D true (sep=1.4 non_loop=true)`、`STORY_EP02 true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | 全部 3D 空间音频节点与着色器实机初始化/运行 **0 报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 71 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮 3D 音频与脚步声改动：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ep02-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`、`v0.26.1-ep02-v1`、`v0.26.1-spatial-audio-v1`。
