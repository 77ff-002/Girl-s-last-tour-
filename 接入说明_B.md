# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 31 轮（参照原片 EP01/EP02 真实配乐与切歌节奏彻底重构 BGM 导演系统：单轨电影级顺序转场零叠唱、原片留白法则、扩展 57.2s 完整版纯净星空钢琴曲 `bgm_starry.ogg`、事件驱动零硬切保护；无头 + 实机 GPU 全套 QA 全绿）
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
  - `v0.26.1-anime-ost-v1`：本轮原片配乐节奏与单轨电影级顺序切歌重构版（当前最新）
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

## 1. 本轮核心改动（第 31 轮 · 参照原片 EP01/EP02 重构配乐与切歌）

1. **彻底消除「切歌出戏」：单轨电影级顺序转场引擎（`City012/audio28.gd`）**
   - 废除原先双轨直接交叉叠混（`2.6s` 两首不同调性/人声合唱曲硬叠在一起的听感冲突），改为严格单轨状态机：`ST_PLAYING` → `ST_FADING_OUT`（非线性听感平滑淡出）→ `ST_BREATHING`（1.2–2.0s 纯环境音留白呼吸）→ `ST_PLAYING`（柔和淡入），数学层面彻底杜绝两首歌叠唱撞调。
   - 新增「不打断保护（Non-Interrupt Guard）」与废除坐标线反复切歌：一首完整原曲开始播放后，普通漫游与跨越坐标边界绝不中途切歌，让音乐自然收尾并留出 `14–17.5s` 环境呼吸后再进下一首；仅在真正原片级转场节点才走平滑淡出转场。
   - 升级广播级非对称人声闪避（开声快速避让 `-6.0 dB`，停声缓慢回升 `rate=1.8`，杜绝台词间隙抽吸感），举枪瞄准时额外柔和压低 `-2.5 dB`。
2. **还原原片 EP01 / EP02 真实配乐点位与留白节奏（`City012/audio28.gd` + `City012/story/ch02_bath.gd`）**
   - **EP01 黑暗隧道（`px > 515`）**：还原原片 `02:45–04:15` 纯粹无 BGM，只留半履带摩托引擎与管道回响，彻底消灭“刚进隧道放完 10 秒就硬切”的出戏感。
   - **EP01 出隧道 → 桁架桥 →「星 空」特写**：升级替换原先截断的 37.8s `bgm_starry.wav` 为直接提取自原片 `09:24.8–10:22.0` 的 **57.2s 完整纯净 44.1kHz `bgm_starry.ogg`**（带完整弦乐尾声与自然渐隐）。出隧道即缓缓响起，驶到桥尽头「星 空」特写无缝延续不断轨、不重头，完整收束归于宁静。
   - **EP01 打靶 / 雪原探索 / 战争台词 / 拂晓闪白**：尤莉持枪打靶期间不强起合唱新歌，突出真实枪声与铁罐回响；雪原探索按 `bgm_main → bgm_silence → bgm_end` 无打断播放；若 `ep1_food_war` 触发时恰逢静默则柔入《終ワリノ歌》独奏小提琴；拂晓闪白时 5.5s 平滑淡出并留白 18s 清晨安静空气。
   - **EP02 暴风雪 → 热水泡澡 → 仓库篝火 → 晴朗水坝与彩虹**：暴风雪路段还原原片纯呼啸风声静默；进出泡澡与仓库篝火在 `ch02_bath.gd` 中与白/黑视觉转场幕同步淡入淡出（泡澡配柔和《静寂ノ旅路》，篝火配低声《終ワリノ歌》，过夜黑屏同步淡出）；晴天水坝先留 5s 晨风与水声后入《Main Theme》，彩虹显现时经 3.2s 淡出 + 1.2s 水声呼吸后绽放《瞳ニ映ル景色》。
3. **自动化 QA 断言升级（`City012/qa28.gd`）**
   - 新增隧道静默校验（`STORY_TUNNEL bgm=`）、完整 57.2s `bgm_starry.ogg` 加载校验，以及单轨电影级顺序转场（淡出 → 静默呼吸 → 淡入）+ 不打断保护断言（`seq_cinema=true`）。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_WAV_BGM true (starry=57.2s main=368.6s eyes=193.5s end=254.9s silence=222.1s)`、`STORY_TUNNEL true (bgm=)`、`STORY_STARRY true (bgm=bgm_starry)`、`STORY_CH1_DAWN true`、`STORY_AUDIO_3D true (seq_cinema=true)`、`STORY_EP02 true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | 全部音频节点与着色器实机初始化/运行 **0 报错**（`GPU_ERR_COUNT=0`、`STORY28 ERRORS 0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 71 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮完整原曲接入：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-spatial-audio-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`、`v0.26.1-ep02-v1`、`v0.26.1-spatial-audio-v1`。
