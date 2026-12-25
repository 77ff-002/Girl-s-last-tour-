# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 22 轮（3D 天空幕布真实流星 + 放缓星空特写至 12.5s + 第一章完结闪白转晴朗白天过渡；实机 OpenGL 着色器零报错 + 6 项 QA 全绿）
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
  - `v0.26.1-ost-starryfx-v1`：第 21 轮原版 BGM、原版「星 空」字体与 50ms 字幕精校版
  - `v0.26.1-ch1-dawn-skymeteors-v1`：本轮天空幕布真实流星、舒缓星空运镜与第一章闪白转白天版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/horizon.gdshader`（本轮新增天空幕布流星）、`City012/art/chalk28.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（本轮仅更新 `title_fx28.gd`、`story28.gd`、`story/ch01_starry.gd`、`qa28.gd`）：
    - 剧情、引导、标题特效与音频：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/guide28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/bgm/*.wav`
    - 角色与车辆：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd`、`City012/city.gd` 与 `City012/main.gd` **本轮未改动**（`control20.gd` 与 `city.gd` 与 0.26.1 基线 0 差异）。

---

## 1. 本轮核心改动

1. **流星迁入 3D 天空幕布着色器（`City012/art/horizon.gdshader` + `City012/title_fx28.gd`）**
   - 彻底删除 `title_fx28.gd` 中会浮在城市建筑前的 2D 屏幕流星；在天空球着色器 `art/horizon.gdshader` 的夜空星海区块（位于 4K 远景天际线绘制之前、且天然处于所有 3D 城市场景之后）新增 `sky_meteor()` 函数与 `meteor_t` / `meteor_fwd` 统一变量。
   - 5 道高空纤细渐变流星（细锐冰白核心 + 淡钴蓝高空晕尾 + 柔和仰角遮罩 `dir.y > 0.12`）完全处于真实夜空幕布上，天然被建筑、桁架和远景天际线遮挡，绝不会再飞入城里。
2. **放缓「星 空」特写节奏（`City012/story/ch01_starry.gd` + `City012/story28.gd`）**
   - `story28.gd` 支持按演出配置自定义 `ease_in` / `ease_out` / `title_in0..1` / `title_out0..1`；星空特写从 `7.6s` 放缓至舒缓的 **`12.5s`**（`ease_in = 2.6s` 缓慢抬镜仰望、`ease_out = 2.2s` 轻柔回正，原版几何字体「星 空」于 `2.0s–3.6s` 柔和浮现、`8.6s–10.3s` 渐隐；仍随时可按 `Space` 跳过）。
3. **第一章完结闪白转正常白天（`City012/story/ch01_starry.gd` + `City012/title_fx28.gd` + `City012/story28.gd`）**
   - 当第一集最后一段台词（`ep1_food_war` / `ep01_08`）播放结束并安静停顿 `1.1s` 后，自动触发 **3.65s 暖白拂晓闪白过渡**（`1.15s` 柔和升至纯白 → 峰值停顿 `0.35s` → `2.15s` 舒缓消散）。
   - 在纯白峰值瞬间，将 `chapter_done = true` 并调用 `snap_to_daytime()` 瞬间把夜空切换为晴朗正常白天（`Light.DAY` / `Weather.CLEAR` / `night = 0.0` / `wash = 1.0`），白雾散去后整个一层世界已进入准备衔接第二集的清晨白昼，同时弹出收尾提示 `"第一章 · 星空  完  ·  驶向第 72 地上发电所"`。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_STARRY true (meteor_t=3.6 fx_alpha=1.0)`、`STORY_CH1_DAWN true (started=true day=true ended=true night=0.0)`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | `horizon.gdshader` 3D 天空幕布流星编译与绘制 **零报错 / 零警告** |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 43 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮天空幕布流星与闪白转白天：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ost-starryfx-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`。
