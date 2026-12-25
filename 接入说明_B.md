# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 17 轮（EP01 9 条纯干人声日配 WAV 全量接入 + 波形精确对齐中文字幕 + 独立 `LastLight.pck` 打包；6 项 QA 回归全绿 0 报错）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v4`：第 14 轮稀疏留白 4K 分层远景版
  - `v0.26.1-yuuri-ai-v1`：第 15 轮尤莉《森林之子》式自主探索 AI 版
  - `v0.26.1-clean-arch-v1`：第 16 轮底层清洁与模块化架构整理版
  - `v0.26.1-ep01-voice-v1`：本轮 EP01 纯干人声语音与时间轴字幕接入版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（均按用户指令，保持 100% 原公开接口兼容）：
    - 剧情、语音与武器系统：`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`（12 个本地语音文件，`.gitignore` 已忽略大体积 `.wav`/`.ogg`，但会随 `Tools/testpack.py` 自动打入 `CityTest/LastLight.pck`）
    - 角色与车辆：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮核心改动（EP01 纯干人声日配 + 波形时间轴字幕）

音频来源：`F:\少终\剧情与语音库\导出_EP01\02_纯干人声\EP01`（9 条单声道 16-bit 44100Hz 纯干人声 WAV）及对应台词稿 `EP01_完整剧情与台词稿.md`。所有音频均已整理并打入 `CityTest/LastLight.pck`，**后续即使拔掉 F 盘也可独立正常播放**。

1. **标准 RIFF PCM WAV 解析与双声道语音导演（`City012/story28.gd`）**
   - 实现 `_load_wav(path)` 解析器，精确解析 RIFF `fmt ` / `data` 区块（自动跳过头与扩展块，设置 `FORMAT_16_BITS` 与真实采样率 `44100Hz`），并带缓存，杜绝直接塞入原始 WAV 字节导致的 8-bit 电流杂音。
   - 新增 `play_clip(key, cues)` 与独立短语音通道 `bark_player` + `queue_bark(key, delay_sec)`（枪声响后延迟 0.18s 播放尤莉命中/偏了反馈，不打断主线剧情，主线开播时自动静音短语音）。
   - 字幕与双人嘴型/说话动画 `speaking(idx)` 改为实时按 `voice_player.get_playback_position()` 精确对齐（无头测试 `silent_test` 自动用 `clip_clock` 推进验证），无语音时不显示任何预设假字幕。
2. **EP01 全部 9 段语音与场景触发接入（`City012/story/ch01_starry.gd` + `City012/rifle28.gd`）**
   - `ep01_01.wav`（17.53s，好黑/吵死了）：出洞前黑暗隧道 `(722, 152, 1120)` 驶过触发
   - `ep01_02.wav`（41.07s，出洞口）：驶出隧道口 `(518, 154.5, 1166)` 触发
   - `ep01_03.wav`（52.97s，星空&对话）：桥尽头 `(400, 152, 1105)` 触发强制星空仰拍镜头 + `"星  空"` 大字标题卡
   - `ep01_09.wav`（27.61s，发现干粮）：雪原营地靠近干粮按 `F` 拾取时触发（替代旧占位字幕）
   - `ep01_hit_1/2.wav` & `ep01_miss_1/2.wav`（从 04 号 `枪声_命中_偏了.wav` 按人声包络精准切片并做 20ms 淡入淡出）：尤莉用三八式射击罐子命中/脱靶时触发对应短语音与字幕
   - `ep01_05.wav`（29.72s，对话 开探索）：打中第 3 个罐子，或打靶后把枪放回履带车时自动触发
   - `ep01_06.wav`（33.95s，武器如数家珍）：雪原遗弃兵器区 `(315, 153, 1118)` 驶过触发
   - `ep01_07.wav`（24.51s，看到飞机）：雪原飞机残骸前 `(215, 152, 1090)` 驶过触发
   - `ep01_08.wav`（18.22s，食物与战争）：雪原更前方 `(110, 152, 1066)` 驶过触发
   - `City012/rifle28.gd` 仅新增 2 行剧情回调钩子（开枪命中/脱靶通知与放回步枪通知）。
3. **打包与版本库隔离（`Tools/testpack.py` + `.gitignore`）**
   - `Tools/testpack.py` 增加 `voices/*.wav` / `voices/*.ogg` 自动扫描打包（`CityTest/LastLight.pck` 体积 146,269,064 B）。
   - `.gitignore` 忽略 `*.wav` / `*.ogg`，避免二进制音频膨胀本地 Git 仓库。
4. **自动化校验升级（`City012/qa28.gd`）**
   - `--map-check --story28` 新增实测 WAV 头解析、16-bit 44100Hz 校验、隧道/星空/干粮语音加载与时间轴字幕同步、以及射击命中语音队列校验。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_WAV true (17.53s / 1.1s)`、`STORY_TUNNEL/STARRY/RATION/SHOOT true`、**`STORY28 ERRORS 0`** |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 35 项，冲突 0 项`（新增 12 个 `City012/voices/ep01/*.wav` 均为全新文件，与 AI A 零冲突）。

---

## 3. 回退步骤

- 仅回退本轮 EP01 语音接入：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-clean-arch-v1`（如需连本地 wav 一起清理可删除 `City012\voices\ep01`）并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`。
