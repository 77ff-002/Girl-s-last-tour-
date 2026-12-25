# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 20 轮（利用三块红 X 空地大幅拉开第一章节奏 + 拾荒汽油/6.5mm 子弹后再打靶 + 取消飞机强制特写 + `ep01_09a`/`09b` 两段式发现开箱音画精准对齐；6 项 QA 全绿 0 报错）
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
  - `v0.26.1-ep01-spacious-v1`：本轮三块红 X 空地大空间排布、搜刮汽油/子弹循环与两段式开箱口粮版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/chalk28.gdshader`、`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（本轮仅更新 `bag28.gd`、`rifle28.gd`、`story28.gd`、`story/ch01_starry.gd`、`guide28.gd`、`qa28.gd` 及新增 `ep01_09a.wav`/`ep01_09b.wav`）：
    - 剧情、引导 UI 与武器系统：`City012/guide28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`（14 个本地 WAV，自动打入 `CityTest/LastLight.pck`）
    - 角色与车辆：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd`、`City012/city.gd` 与 `City012/main.gd` **本轮均未改动**（`control20.gd` 与 `city.gd` 与 0.26.1 基线 0 差异）。

---

## 1. 本轮核心改动（大幅拉开第一章空间节奏 + 搜刮循环 + 音画对齐）

针对用户俯瞰图指出的“剧情太挤、三块空地全空、飞机无需特写、干粮语音不匹配”四项问题，完成模块化重构：

1. **充分利用三块红 X 空地，拉开所有站点间距（60m–125m）**（`City012/story/ch01_starry.gd`、`City012/bag28.gd`、`City012/rifle28.gd`）
   - 桥头 `(400, 152, 1105)` 恢复彻底留白，只演 **`星  空`** 仰拍镜头与 `ep01_03` 对话。
   - **右下红 X 东南空地 `(398, 150.0, 1168)`（距桥头 63m）**：布置废弃油桶堆（`Drum.glb` × 3 + 暖光提灯），下车按 **`F 捡起备用汽油`** → 背包 `备用汽油罐 +1` 并补油（开局改为 0 备油桶、62% 油量）。
   - **右上红 X 东北空地 `(394, 150.0, 1044)`（距油堆 124m）**：布置废弃军械弹箱（`Case.glb` + `Pack.glb` + 暖光提灯），下车按 **`F 捡起步枪子弹`** → 获得 `6.5mm 步枪弹 ×15`（自动装填 5 发入仓 + 10 发备弹入背包；开局改为 0 仓弹 / 0 备弹，未捡子弹扣扳机发出清脆空仓咔嗒声并提示去东北空地拾取）。
   - **中北红 X 大空地 `(274, 150.8, 1068)`（距弹箱 122m）**：将整套 **5 罐子物理靶场**移入宽阔无遮挡大空地，捡完油与子弹后再开车过来取枪打靶（`04` 命中/脱靶短语音 → `05` 开探索）。
   - **雪原主路武器墓场 `(286, 152.5, 1116)`**：播 `ep01_06`（`wait_quiet: true`）。
   - **巨型轰炸机 `(258, 152.2, 1122)`**：**移除强制特写镜头与大字标题卡**，保持 100% 自由视角自然播放 `ep01_07`。
   - **雪原远端西路 `(168, 152.5, 1063)`（距飞机 105m）**：安静开阔雪原上自然衔接 `ep01_08`（食物与战争），彻底消除话没说完就撞下一个触发点的问题。
2. **飞机外干粮两段式音画精准对齐（`ep01_09a.wav` + `ep01_09b.wav`）**
   - 将 `ep01_09.wav` 按真实波形切分为两段独立 16-bit WAV（均带 20ms 淡入淡出，打包进 `LastLight.pck`）：
     - **阶段 1（靠近飞机外闭合木箱 `dist < 11.5m`）**：自动播 **`ep01_09a.wav`（5.10s）**——尤莉 `"咦，小千，这边这个呢？"` / 千户 `"嗯？是什么呀？"`，箱顶浮现手绘粉笔气泡 **`F 打开补给箱`**（口粮此时隐藏在闭合箱内）。
     - **阶段 2（按下 `F 打开补给箱`）**：箱上**立刻显现**装满的军用口粮 `Rations.glb`，尤莉惊喜欢呼，**同步播放 `ep01_09b.wav`（9.80s）**——`"是军用口粮吗？哇啊——！好多啊！嗯！"`，在 `t = 7.3s` 千户喊出 `"一、二、起！"` 的瞬间精准触发弯腰抬箱动作并收入背包（`+2` 份干粮）。
3. **粉笔引导与 QA 全同步（`City012/guide28.gd`、`City012/story28.gd`、`City012/qa28.gd`）**
   - `guide28.gd` 新增 `F 捡起备用汽油`、`F 捡起步枪子弹`、`F 打开补给箱` 粉笔气泡，并更新 `Z` 键 3D 引路线依次贯穿三块红 X 空地、巨型飞机与第 72 地上发电所。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `ep01_09a/09b` 解码、`X1 捡汽油(150.0m)`、`X2 捡子弹(0→5+10)`、`X3 靶场打罐/换弹/还枪`、`06 武器`、`07 飞机自由镜头(scenic=false)`、`09a 发现闭合箱` → `09b 开箱露粮+7.3s抬箱(+2)`、`08 西路战争`、`Z 引路` 全绿，**`STORY28 ERRORS 0`** |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 39 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮大空间重排：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ep01-canon-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`。
