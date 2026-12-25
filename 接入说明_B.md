# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 21 轮（原版动画 BGM 接入 + 取消旧铃声/风声底噪与降噪车声 + 原版几何字体「星 空」与蓝白流星演出 + 50ms 级字幕精准校对与音频延迟补偿；6 项 QA 全绿 0 报错）
- **交付时间**：2026-12-25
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
  - `v0.26.1-ost-starryfx-v1`：本轮原版 BGM、原版「星 空」字体+流星与 50ms 字幕精校版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/chalk28.gdshader`、`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（新增两个高内聚独立模块 `City012/audio28.gd` 与 `City012/title_fx28.gd`）：
    - 剧情、引导、标题特效与音频：`City012/audio28.gd`（本轮新增）、`City012/title_fx28.gd`（本轮新增）、`City012/guide28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`（14 个）、`City012/bgm/*.wav`（2 个原版 BGM，随 `Tools/testpack.py` 自动打入 `CityTest/LastLight.pck`）
    - 角色与车辆：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd` 与 `City012/city.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮核心改动

1. **原版动画 BGM 接入 + 彻底消除旧底噪与大音量车声（`City012/audio28.gd` + `City012/main.gd` + `Tools/testpack.py`）**
   - 从 `F:\少终\剧情与语音库\work\ep01\no_vocals.wav` 提取两段纯净无杂音的末广健一郎原版纯器乐 BGM，并做无缝淡入淡出循环（22050Hz 立体声 16-bit WAV，自动打包入 `CityTest/LastLight.pck`，拔盘可独立运行）：
     - `City012/bgm/bgm_starry.wav`（37.8s，第一集「星空」钢琴与弦乐主题）
     - `City012/bgm/bgm_main.wav`（80.7s，《少女终末旅行》竖琴与弦乐主旋律）
   - 新增独立模块 `City012/audio28.gd`：双音轨 2.2s 平滑交叉淡入淡出（隧道低氛围 → 出洞与星空渐强切入 `bgm_starry` → 雪原探索切入 `bgm_main`），说话时自动压低 `-5.5 dB` 避让人声，支持玩家在 `user://bgm/` 放 `.wav`/`.ogg`/`.mp3` 自由替换。
   - 在 `main.gd` 彻底关闭旧版合成 `bells.wav` BGM（`-80 dB`）与刺耳常驻白噪 `wind.wav` 底噪（`-80 dB`）；停车/步行时引擎完全静音（`-80 dB`），行驶时大幅柔化至 `-35 ~ -28.5 dB` 轻柔低鸣，绝不盖过原版 BGM 和对话。
2. **原版几何建筑风「星 空」字体 + 蓝白斜向流星演出（`City012/title_fx28.gd` + `City012/story28.gd`）**
   - 新增独立模块 `City012/title_fx28.gd`，按原片第 1 集标题画面 1:1 矢量绘制几何建筑风格 **「星 空」**（保留 `星` 上方 `日` 框内的标志性圆点 `•`、粗竖柱+细横线建筑比例与冷白柔光，`空` 的对称几何 `穴` 与 `工`；去掉旧英文副标与金线，还原纯净原片构图）。
   - 同步渲染 **5 道从右上斜划向左下的蓝白长尾流星**（深钴蓝大气尾焰 + 冰青内束 + 纯白核心 + 彗头光晕），在 7.6s 星空仰拍期间错峰划过夜空。
3. **50ms 级全量字幕时间轴重校 + 音频输出延迟补偿（`City012/story28.gd` + `City012/story/ch01_starry.gd`）**
   - `story28.gd` 改为 `get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()`，消除播放缓冲与系统输出延迟导致的字幕提前/滞后。
   - 实听补校 `ep01_01`（修正此前 7.9s–11.2s 仍是尤莉 `"好——暗——啊——"`、12.25s 才是千户 `"吵死了。"` 的整句错位）与 `ep01_09b`（修正此前早 0.7s 偏差，并同步千户 `"一、二、起！"` 抬箱动作至 `8.05s`），全部 9 条语音按 50ms 实测波形包络逐句对齐。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_WAV_BGM true (37.8s / 80.7s / quiet_old=true)`、`STORY_STARRY true (fx_alpha=1.0 bgm=bgm_starry)`、`ep01_01`–`09b` 全流程通过，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | `TitleCanvas` 原版「星 空」矢量字 + 5 道流星绘制 **零报错 / 零着色器警告** |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 43 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮原版 BGM、星空字体流星与字幕精校：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ep01-spacious-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`。
