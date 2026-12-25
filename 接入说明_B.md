# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 18 轮（手绘粉笔风世界空间交互 UI + `Z` 键按需 3D 粉笔引路线系统；实机 OpenGL 着色器零报错 + 6 项 QA 回归全绿）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v4`：第 14 轮稀疏留白 4K 分层远景版
  - `v0.26.1-yuuri-ai-v1`：第 15 轮尤莉《森林之子》式自主探索 AI 版
  - `v0.26.1-clean-arch-v1`：第 16 轮底层清洁与模块化架构整理版
  - `v0.26.1-ep01-voice-v1`：第 17 轮 EP01 纯干人声语音与时间轴字幕接入版
  - `v0.26.1-chalk-ui-v1`：本轮手绘粉笔风互动气泡与 3D 按需引路线版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/chalk28.gdshader`（本轮新增）、`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（均按用户指令，保持 100% 原公开接口兼容）：
    - 剧情、引导 UI 与武器系统：`City012/guide28.gd`（本轮新增）、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`（12 个本地语音文件，随 `Tools/testpack.py` 自动打入 `CityTest/LastLight.pck`）
    - 角色与车辆：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd` 与 `City012/city.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮核心改动（手绘粉笔风引导 UI 重做）

按用户提供的两张手绘概念图，全面替换原底部黑框交互提示，并新增按需触发的 3D 手绘引路线条系统：

1. **世界空间手绘粉笔互动气泡（`City012/guide28.gd`）**
   - 移除 `story28.gd` 原先的底部深色矩形提示条（`prompt_bg` / `prompt_lbl`），改为直接悬浮在可交互物体上方的**世界空间粉笔手绘提示**（随距离柔和缩放、自动避让镜头背后/瞄准/观景演出）。
   - **视觉还原图一**：从物体锚点向上伸出略带弯曲的粉笔指示竖线，上方按功能纵向叠放**双圈手绘微倾斜椭圆**（如靠近履带车时同时显示 `F 拿枪` + `E 驾驶`，或 `F 放回枪` + `E 驾驶`；靠近干粮显示 `F 捡起干粮`；靠近靶场显示 `F 重摆罐子`；升降台/潜艇/雨棚同样无缝接入），带纸纹粉笔颗粒、柔和外发光与浅炭背影（雪地亮底与星空暗底均清晰可读），并带有 4.5 FPS 经典手绘线抖动（line boil）与楷体手写质感。
   - **逐笔绘制动画**：走近物体时按“指示竖线向上绘出 → 双层椭圆沿周长顺时针逐笔勾勒（带笔尖微光）→ 文字轻浮渐显”分阶段演出；离开时反向轻柔擦除；按下 `F` / `E` 触发清脆的粉笔脉动高亮反馈。
2. **按需触发 3D 手绘粉笔引路线（`City012/guide28.gd` + `City012/art/chalk28.gdshader` + `City012/sfx_synth.gd`）**
   - **按键触发**：步行或驾驶中按 **`Z`**（同时兼容旧指引键 **`I`**）触发，无须常驻污染画面；未改动 `city.gd`。
   - **智能目标寻路**：第一章内自动按当前剧情/营地进度（隧道出口 → 星空桥尽头 → 营地干粮 → 履带车取枪/靶场 → 兵器雪原 → 旧飞机 → 前方道路）借用 `city.graph` AStar3D 沿道路与地形平滑引路；第一章完成或玩家手动在地图标记地点后，自动沿 `city.nav` 全城路线引路。
   - **视觉与动画还原图二**：
     - 起点在角色/车辆前方地面升起一根**发光粉笔竖杆**，旁侧以手绘粉笔字渐显 **`前往`** + 手绘下划线与小字目的地距离；
     - 3D 贴地悬浮粉笔丝带由三层叠加（外层冷白柔光 + 主粉笔实线 + 偏移素描副线），使用 `art/chalk28.gdshader`（`render_priority = 115`，位于 `print.gdshader` 后，既有真实 3D 遮挡又不被描出丑陋黑边），采样游戏原版 `paper.png` 纸纹呈现粉笔颗粒，末端收束为一个手绘粉笔小卷圈；
     - **缓慢浮现 → 轻呼吸停留 → 尾随消散**：约 1.95s 由近及远逐段向前画出（笔尖带微光），停留约 2.7s 后再在 1.8s 内从起点向末端柔和消散；触发时伴随 `sfx_synth.gd` 合成的轻柔粉笔擦纸与清脆风铃音效。
3. **音频时钟兜底微调（`City012/story28.gd`）**
   - `voice_player.get_playback_position()` 返回 `<= 0.001`（如无音频设备/虚拟驱动）时自动用 `dt` 兜底推进字幕，有真实音频输出时严格锁定真实播放进度。
4. **自动化校验扩充（`City012/qa28.gd`）**
   - 新增 `STORY_CHALK_UI`（校验干粮气泡及履带车 `E 驾驶` + `F 拿枪` 双叠气泡）与 `STORY_CHALK_ROUTE`（校验 `Z` 键生成 3D 路径网格、推进绘制并自动消散）。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28`（无头全项） | `STORY_CHALK_UI true`、`STORY_CHALK_ROUTE true (pts=80)`、**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | **`chalk28.gdshader` 零编译报错 / 零警告**、`ChalkCanvas` 实机绘制正常 |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 37 项，冲突 0 项`（新增 `City012/guide28.gd` 与 `City012/art/chalk28.gdshader` 均为全新文件，与 AI A 零冲突）。

---

## 3. 回退步骤

- 仅回退本轮粉笔 UI 引导系统：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ep01-voice-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`。
