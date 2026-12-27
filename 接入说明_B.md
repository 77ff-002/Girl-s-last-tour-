# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 34 轮（5 项实玩体验集中精修：远景巨构剪影前置遮挡星空零穿帮 + 星星疏密留白优化、根除标题页 3D 零距离音效爆响、重做无推挤开阔第三人称步行视角、替换原片实录无缝循环半履带摩托引擎声；无头 + 实机 GPU + 全套回归全绿）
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
  - `v0.26.1-sky-cam-engine-v1`：本轮星空剪影遮挡与疏密调优、标题页静音、第三人称视角与原片摩托音效版（当前最新）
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

## 1. 本轮核心改动（第 34 轮 · 5 项实玩体验集中精修）

1. **修复远景建筑与星空重合穿帮 + 优化星点疏密留白（`City012/art/horizon.gdshader`）**
   - 在绘制银河、星点、新月、气辉与流星之前，前置采样三层远景巨构剪影（`pano_near` / `pano_far` / `pano_ultra`）生成天际线遮挡掩码 `sky_occ`，确保任何星点、银河云带与月晕**绝不再穿透实心建筑剪影**；同时复用采样结果，零额外贴图开销。
   - 降低全天星点密度约 60%（银河微尘阈值 `0.72 → 0.855`、背景星 `0.81 → 0.915`、星座亮星 `0.912 → 0.955`、四芒星一等星 `0.964 → 0.978`），让深靛蓝夜空在星群间拥有舒朗留白。
2. **彻底根除标题页莫名吵闹音效（`City012/main.gd` + `City012/weather.gd`）**
   - 定位根因：此前 `audio.motor` / `audio.tracks`（`AudioStreamPlayer3D`）在 `_ready()` 启动后停在原点 `(0,0,0)` 与标题页相机完全重合（距离 `0.0`），触发 Godot 4 距离反比衰减 `+98 dB` 放大至 `max_db` 满载爆响。
   - 修复：`_ready()`、`home()` 与 `unload_world()` 严格停止所有环境/车声音轨并归零；`audio.motor` 仅在真实进入 `state=="play"` 驾驶态且同步完车身坐标后才柔和起播，离开驾驶/返回标题或暂停立即静默停止；雨声亦改为仅在真实降雨时起播。
3. **重做第三人称步行视角：杜绝尤里挤视角 + 视野更开阔（`City012/walk18.gd` + `City012/main.gd`）**
   - 移除原先跟随尤里位置产生的横向偏移（`shoulder` 侧挤）与强制压低俯仰（`-elevation * 0.49` 顶镜头），相机 100% 稳定服从玩家控制，不再被尤里走近挤歪。
   - 抬升支点至自然肩眼高度（`1.28m`）、放宽默认视场角（`53° → 62°`）与镜头臂长（`4.3m → 4.75m`，滚轮可顺滑拉远至 `7.2m` 广角观景或拉近至 `2.1m`）、调平下车初始俯仰（`-0.08 rad`），并取消原先抬头超过 46° 强制切第一人称的生硬跳变，仰望星空与远景高塔丝滑自如。
4. **车辆音效升级为原片实录无缝循环半履带摩托声（`City012/bgm/sfx_kettenkrad.wav` + `City012/sfx_synth.gd` + `City012/main.gd`）**
   - 从 F 盘原片第 1 集提取纯净无音乐无人声的真实半履带摩托行驶段，通过等功率交叉叠接制作 7.60 秒无缝循环 `sfx_kettenkrad.wav`（天然融合温润老式引擎突突与轻柔履带滚动感），淘汰生硬合成波形与高频杂音；怠速 `-17 dB` 轻柔陪伴、加速平滑升调至 `-8.2 dB`、隧道自然增强共鸣、说话自动闪避 `-3.5 dB`。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28`（无头 + 实机 OpenGL GPU） | `STORY_STARRY true`、`STORY_AUDIO_3D true (amb=true mot_db=-17.0 seq_cinema=true)`、`STORY_CH1_DAWN true`、`STORY_EP02 true`，**`GPU_ERR_COUNT=0` / `STORY28 ERRORS 0`** |
| `.\开发试玩.cmd --check`（全套 23 项回归） | 步行、上下车、骑乘、天气、剧情全部 **0 报错 / `CHECK OK`** |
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
