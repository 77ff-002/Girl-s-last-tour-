# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 27 轮（水坝水体全面重做 + 角色真实踩水波纹/飞溅水花/涉水音效 + 水坝旁语音触发淡淡彩虹；实机 OpenGL GPU 零报错 + 6 项 QA 全绿）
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
  - `v0.26.1-ch1-polish-v1`：第 24 轮第一章实玩 5 项集中打磨版
  - `v0.26.1-ep02-blizzard-v1`：第 25 轮第二集暴风雪天气系统版
  - `v0.26.1-dam-walk-water-v1`：第 26 轮水坝空气墙/穿模修复 + 清澈水面、活鱼与管口喷涌水流版
  - `v0.26.1-water-wade-rainbow-v1`：本轮水体焦散法线升级 + 踩水涟漪水花音效 + 语音触发淡淡彩虹版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/water28.gdshader`、`City012/art/waterbed28.gdshader`（新增水底焦散河床着色器）、`City012/art/splash28.gdshader`（新增踩水飞溅水花/水冠着色器）、`City012/art/rainbow28.gdshader`（新增水坝旁淡淡水雾彩虹着色器）、`City012/art/spray26.gdshader`、`City012/dam_water28.gd`、`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 场景碰撞与系统模块（本轮更新 `walk18.gd`、`sfx_synth.gd`、`story28.gd`、`main.gd`、`qa28.gd`）：
    - 水坝碰撞与几何修复：`City012/pilgrim.gd`、`City012/terrain.gd`、`City012/world.gd`
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（水体质感重做 + 角色踩水交互 + 水坝旁语音触发淡淡彩虹）

1. **水体质感全面升级（`art/water28.gdshader` + 新增 `art/waterbed28.gdshader` + `art/spray26.gdshader`）**
   - **真实水底混凝土河床与动态阳光焦散**：将原本纯灰单调的水底替换为独立不透明焦散着色器（正确写入深度缓冲，完美融入 `print.gdshader` 手绘水彩后期），呈现水下混凝土接缝、浅滩苔石渐变与双层波动阳光焦散（水坝大池与上方破管浴池同步生效）。
   - **法线扰动波浪 + 真实阳光碎闪 + 菲涅耳天空反射 + 岸边白沫**：基于三层流动噪声梯度构造真实水面法线 `N`，结合实时太阳方向 `sun_dir` 计算锐利动漫水面钻闪与天空渐变反射；直视水下保持通透清澈（`alpha ≈ 0.33` 可清晰看见涉水靴子、焦散与 12 条游鱼），远眺平视呈现柔亮天光倒影；并在孤岛圆台、钢梯入水口、桁架塔基、大坝落水区与前端溢水沿生成贴合白沫边。
   - **瀑布水雾与层次增强**：强化 9 口排水瀑布的纵向白沫丝缕、边缘柔化与底端雾化，并让 `OutfallSpray` 在非强晴天也保持柔和飘散水雾；同时将水面 `render_priority` 调整至 `116` 并自动在涉水时隐藏干地暗脚底影，消除黑影浮在水面上的穿帮。
2. **角色真实踩水 / 跑动 / 落水效果（`dam_water28.gd` + 新增 `art/splash28.gdshader` + `walk18.gd` + `sfx_synth.gd`）**
   - **16 槽物理扩散脚步涟漪队列（`ripples[16]`）**：千户与尤莉每次踩步（取真实落脚靴世界坐标）、涉水走跑尾流、半履带车涉水以及跳跃落地入水，都会在水中刻印真实向外扩散的双峰波纹，并物理扰动水面法线让阳光碎闪随涟漪弯折闪耀；站立静止时仅在脚踝周围保留细腻湿润水圈，不再出现旧版死板闪烁圆环。
   - **合批 3D 飞溅水花与水面水冠（`WaterSplashPool`，单 Draw Call）**：走步溅起 8 颗弧线水珠 + 轻盈水冠，奔跑激起 16 颗高飞水花，高处跳落入水爆发 24–38 颗大水花与强扩散浪圈。
   - **专属涉水与落水音效（`sfx_synth.gd`）**：新增程序化浅水踩水声 `make_wade_step_wav()` 与跳落溅水声 `make_water_splash_wav()`，进入水池自动切换为清脆踩水声（登上孤岛干地自动切回干地脚步声）。
3. **水坝旁淡淡的彩虹（触发语音后出现）（新增 `art/rainbow28.gdshader` + `dam_water28.gd` + `story28.gd` + `main.gd`）**
   - 在大坝东侧排水瀑布水雾中新建弧形 3D 光学彩虹（`DamRainbow`，`blend_add` 柔和低饱和粉彩色谱 + 极淡次级霓虹 + 水雾呼吸明暗，避免生硬高饱和 RGB）。
   - **默认隐藏，由语音触发渐显**：初始状态 `rainbow_active = false`（完全隐藏）；已在 `story28.gd` 预留语音触发接口（剧情节拍配置 `"dam_rainbow": true` 或调用 `story.trigger_dam_rainbow()` 时，彩虹会在水雾中用 `3.2s` 缓缓舒展浮现）。
   - 同时在水坝附近提供 **`F5` 快捷预览键**（`水坝下的晴天 · 步行` 提示已同步），方便当前阶段直接实机预览彩虹效果，正式剧情仍由第二集语音触发。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_DAM_WALK true (water=true wade_fx=true rb_init_off=true rb_reveal=0.62 fish=12 ...)`、`STORY_BLIZZARD true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | `water28` / `waterbed28` / `splash28` / `rainbow28` / `spray26` 全部着色器 **0 报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --qa15` | `SAMPLES 15784 errors 0` |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 3. 回退步骤

- 仅回退本轮水体、踩水与彩虹升级：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-dam-walk-water-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`。
