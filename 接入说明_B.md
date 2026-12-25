# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 26 轮（水坝碰撞大修 + 清澈涉水浅池/活鱼预备 + 9 口巨型排水管与破管浴池真实水流喷涌；实机 OpenGL GPU 零报错 + 6 项 QA 全绿）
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
  - `v0.26.1-dam-walk-water-v1`：本轮水坝空气墙/穿模修复 + 清澈水面、活鱼与管口喷涌水流版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/water28.gdshader`（新增水坝水体/水流着色器）、`City012/dam_water28.gd`（新增水坝水体、9 口排水流、破管水流蒸汽与 12 条浅水鱼模块）、`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 场景碰撞与系统模块（本轮更新 `pilgrim.gd`、`terrain.gd`、`world.gd`、`sfx_synth.gd`、`main.gd`、`qa28.gd`）：
    - 水坝碰撞与几何修复：`City012/pilgrim.gd`、`City012/terrain.gd`、`City012/world.gd`
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（水坝可行走大修 + 真水体与管口水流）

1. **彻底移除水坝全部空气墙并补齐悬空地块碰撞（`City012/pilgrim.gd` + `City012/terrain.gd`）**
   - **拆除 6 处空气墙**：删除坝顶 `x=109` 与 `x=157` 两道 9 米高空气墙、删除水坝下浅水区围困角色的 4 面空气笼墙（`x=134 / x=164 / z=35 / z=61`），并将楼梯口左侧 `x=148` 的隐形挡板替换为**真实可见钢栏杆**。
   - **补齐全部穿模悬空地块**：为 `Spillway.glb` 坝顶西侧整片雪原与前端通道（`X[-158..109], Z[-213..0.2]`）、楼梯东侧步行道（`X[152..165], Z[-17..0]`）、东侧雪台衔接缝（`X[155.5..171.5], Z[-163..-91]`）及下方 `y=26.4` 检修栈道补齐连续碰撞。
   - **打通整片 324m × 116.5m 浅水涉水区**：下方浅水区可行走碰撞面从原来的 `30m × 26m` 小笼扩展至整片可见水域（`X[-162..162], Z[0.5..117.0]`）；同时为可见的泵房建筑本体、完整坝顶铁护栏、垂直混凝土坝墙与两侧挡水边墙补齐贴合碰撞，消除穿墙穿模。
2. **清澈涉水浅池 + 实时脚下波纹 + 12 条游动浅水鱼（新增 `City012/dam_water28.gd` + `City012/art/water28.gdshader`）**
   - 替换 `Spillway.glb` 原本不透明的死板水面片，改用半透明流动水体着色器（`render_priority = 112`），无论晴天、阴天、暴雪或夜晚都具备清澈通透质感、水底湿混凝土河床、阳光碎闪与角色涉水时脚下实时扩散的同心波纹。
   - 在浅水区水面下预置 **12 条实时游动摆尾的银蓝小鱼**（`fish_list`），可直接透过清澈水面看见，为后续第二集捕鱼玩法做好原生铺垫。
3. **9 口巨型排水管与上方破管浴池真实喷涌水流（`City012/dam_water28.gd` + `City012/sfx_synth.gd`）**
   - 在大坝全部 **9 个圆形排水管口**（`x = -128..+128`）建立真实抛物线弧形 3D 瀑布水柱与水底翻涌白沫水花圈，水流高速连续向下喷涌。
   - 替换上方 **破管热水浴池**（`第72地上发电所 · 破管旁`）原本的静态灰圆柱与灰方块，改为**破管口连续喷出的弧形热流、清澈荡漾的暖色浴池水面与袅袅上升的白色水蒸气**。
   - 新增程序化无缝循环瀑布流水声（`Sfx.make_waterfall_wav()`），按距离平滑衰减，对话时自动闪避 `-4.5 dB`。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_DAM_WALK true (water=true fish=12 w109=true w157=true uw=true ue=true cage=[true, true, true] basin=[true, true])`、`STORY_BLIZZARD true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | `water28.gdshader` 及全部水体、水流、粒子着色器 **0 报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 54 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮水坝碰撞与水体水流：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ep02-blizzard-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`。
