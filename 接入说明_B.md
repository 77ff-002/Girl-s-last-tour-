# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 24 轮（第一章实玩体验 5 项集中打磨：极简大字手写体字幕 + Z 键引路线终点竖线触发点 + 现阶段关闭动态体积雪 + 闪白转白天后 BGM 5.5s 缓慢淡出 + 地图亮度压暗校准；实机 OpenGL GPU 零报错 + 6 项 QA 全绿）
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
  - `v0.26.1-ch1-dawn-skymeteors-v1`：第 22 轮天空幕布真实流星、舒缓星空运镜与第一章闪白转白天版
  - `v0.26.1-unified-chalk-ui-v1`：第 23 轮全游戏手绘粉笔 / 手记 UI 统一风格重构版
  - `v0.26.1-ch1-polish-v1`：本轮第一章实玩 5 项集中打磨版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/print.gdshader`（本轮压暗白昼过曝与整体亮度）、`City012/weather.gd`（本轮下调白昼与夜间光照/环境光强度）、`City012/snow20.gd`（本轮默认关闭动态体积雪，预留框选常驻雪区接口）、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（本轮更新 `ui_chalk28.gd`、`guide28.gd`、`audio28.gd`、`qa28.gd`）：
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（对应第一章实玩 5 项反馈）

1. **字幕极简化 + 切换真正手写体 + 放大字号（`City012/ui_chalk28.gd`）**
   - 彻底移除字幕上下横线、四角星、说话人椭圆框与暗底色块，仅保留干净柔和的文字暗影描边与平滑淡入淡出，避免视觉冗杂。
   - 字号由 `25px` 放大至 **`34px`**（超长句自动微调防裁切），字体升级为真手写体组合（英文/按键用 `Ink Free` / `Segoe Print`，中文优先使用系统已装手写体 **`FZShuTi / 方正舒体`** 与 **`STXingkai / 华文行楷`**）。
2. **`Z` 键引路线延长直达并竖立触发点竖线（`City012/guide28.gd`）**
   - 引路线最远延伸从 `44–66m` 放宽至 **`175m`**，直接连到下一个语音/交互触发点正上方，停留时间微增至 `5.45s`（总计 `7.25s`）。
   - 在精确触发点地面立起一根清晰的手绘粉笔**竖线标柱**（高度 `3.85m`，路线末端优雅绕行竖线），让所有语音与互动触发位置一目了然。
3. **现阶段干净关闭动态体积雪（`City012/snow20.gd`）**
   - 实机游玩默认设置 `volumetric_enabled = false` 并保留 `permanent_zones = []` 接口（待后期按玩家 `F3/F4` 框选坐标生成常驻体积雪）；关闭不稳定的 48m 滑动雪层网格与 `snow_depth` 抬升，同时保留车辆地面阴影贴片，且不影响 `--feel20 / --ride24 / --climate27` 底层雪地回归测试。
4. **第一章闪白转白天后 BGM 缓慢淡出（`City012/audio28.gd`）**
   - 在 `chapter_done == true`（闪白纯白峰值切入晴朗白天）后，通过 `master_gain` 将第一章背景音乐在 **`5.5 秒`**内平滑淡出至静谧清晨并自动停止音轨，为第二章留出干净过渡空间。
5. **压低全图过曝亮度（`City012/weather.gd` + `City012/art/print.gdshader`）**
   - 下调白昼阳光强度（清朗日照 `1.09 → 0.78`，基础光照 `0.71 → 0.56`）与日/夜环境光、远雾亮度；在 `print.gdshader` 收敛白昼高光上限与过强泛光，并做整体柔和曝光校准（`×0.85–0.88`），让雪地与夜空观感更沉静耐看。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_TUNNEL true`、`STORY_CH1_DAWN true (bgm_fade=0.86 night=0.0)`、`STORY_CHALK_ROUTE true (pts=237 beacon=true)`、`STORY_VOL_SNOW_OFF true (enabled=false sheet=false)`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | `print.gdshader`、`chalk28.gdshader` 与全部自定义绘制 **0 着色器/脚本报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 47 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮 5 项打磨：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-unified-chalk-ui-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`。
