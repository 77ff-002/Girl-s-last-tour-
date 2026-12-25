# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 12 轮（剧情与动作精修：清空全部预设剧情台词字幕待按语音接入；将「星空」触发点前移至刚出隧道口并调优机位避开侧栏杆）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-story-v1`：第 11 轮剧情与动作系统首版
  - `v0.26.1-story-v2`：本轮精修版（无预设字幕、刚出隧道口无遮挡触发「星空」）
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`、`City012/art/horizon.gdshader`
  - 新增剧情模块：`City012/story28.gd`（已在 `Tools/testpack.py` 打包清单注册）
  - 跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/walker18.gd`、`City012/riders.gd`、`City012/bearing19.gd`、`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（0 差异）**。

---

## 1. 本轮新增：剧情演出与角色动作系统（无外挂语音即可完整跑通，已预留语音自动加载位）

1. **数据驱动剧情导演模块（`City012/story28.gd`）**
   - **清空全部预设对白字幕**：移除隧道、星空、营地、捡干粮、打罐子的全部预设台词与命中提示，保留完整的字幕与外部语音自动播放底层（`user://voices/<id>.ogg|.wav`），等待后续按实机语音逐条接入。
   - **「星空」触发点前移至刚出隧道口 + 避开侧栏杆机位**：
     - 实测隧道顶部结束于 `(481, 153, 1153)`、洞口露天起点为 `(475, 152.8, 1148.4)`；触发点已前移至 **`Vector3(468, 152.3, 1143)`**（`radius=12`），刚驶出隧道口立刻切入星夜与仰望镜头；
     - 机位从路侧外移改为**车道内无遮挡机位**（`cam_side: 2.2 -> 0.55`, `cam_height: 0.78 -> 1.48`, `cam_back: 5.6 -> 4.6`, 仰角 `+32°`），彻底避开桥侧栏杆；
     - `快捷传送选点 → 剧情演示：星空与靶场` 起点同步前移至隧道洞口内 **`Vector3(493.5, 153.6, 1161.9)`**，往前开 2 秒即驶出洞口触发「星空」。
   - **程序化星夜与银河（`City012/art/horizon.gdshader`）**：在 `night > 0.01` 时于高空渲染双层闪烁星点与斜贯天顶的淡雅银河带（白昼与夕阳画面完全不变）。
2. **角色实时动作与物品交互（`City012/walker18.gd`、`City012/riders.gd`、`City012/story28.gd`）**
   - **仰望星空姿态**：无论在半履带车上（`riders.gd`）还是步行（`walker18.gd`），「星空」演出期间千户与尤莉双人同步抬头仰望夜空。
   - **弯腰拾取干粮动作（按 `F`）**：雪原亮灯营地（`Vector3(382, 152, 1108)`）摆放真实 3D 干粮模型（`props/Rations.glb`）；步行靠近显示 `F  捡起干粮`，按下后千户转身面向干粮 → 下蹲弯腰 → 右手伸向地面抓住 3D 干粮 → 起身端起查看 → 收入背包，同时尤莉开心挥手并触发对白。
   - **38 式步枪双手瞄准、开枪后坐力与物理打罐子（步行按 `Q` 切换或按住 `右键` 举枪，`左键` 开枪）**：
     - 步行状态下随时可举起程序化建模的 **38 式步枪（`Arisaka38`）**：千户转入侧身抵肩射击站姿、右手握枪颈扳机、左手前伸托护木、头部贴腮瞄准，并平滑切入右肩过肩瞄准视角与中心准星（瞄准罐子时准星变金）；
     - 左键开枪触发枪口火光、枪身与双手同步后坐力动画与合成枪声；
     - 营地对面补给箱上摆有 **5 个物理铁罐子（`props/TinCup.glb`）**，击中后发出清脆金属“叮”响、火花闪现并按真实抛物线弹飞翻滚（5 个全中触发剧情祝贺，靠近营地箱按 `F` 可一键重新摆好罐子反复试玩）。
3. **快速试玩入口（`City012/main.gd`）**
   - `快捷传送选点` 新增 **`剧情演示：星空与靶场`** 按钮，一键直达桁桥出口前方（`Vector3(440, 152, 1122)`），往前开几秒即可完整体验「星空」运镜+大字 → 雪地捡干粮 → 举枪打罐子；也可直接从标题按 `Enter` 从地下隧道起点一路开出来体验。

---

## 2. 既有干净改动汇总（第 1–10 轮保留）

1. **240 Hz 6-DOF 刚体 + 7 点射线悬架半履带车（`running_gear.gd`、`main.gd`、`walk18.gd`）**：修正防倾杆方向防误翻车、无棱角圆胶囊碰撞、14 cm 越野坡道悬架行程与坡道驻车，保留 `control20.gd` 原版平地手感。
2. **体积雪与多层雪地印迹（`snow20.gd`、`marks24.gd`、`art/drift20.gdshader`）**：修复晴间云雪地消失、车底黑框、锯齿雪墙与斜坡条纹，支持多层城市印迹压缩重载。
3. **底层瘦身、步态差异与步行跳跃（`main.gd`、`bearing19.gd`、`walk18.gd`、`walker18.gd`）**：去老单关与常驻 HUD，保留 `F3`/`F4` 坐标；拉开千户与尤莉步态差异并补齐 `Space` 跳跃。

---

## 3. 修改 / 新增文件清单（相对 `AgentB\LastLight_012`）

- **B 默认职责（4 项）**：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`、`City012/art/horizon.gdshader`
- **B 新增模块（1 项）**：`City012/story28.gd`
- **A 职责 / 共享文件（7 项，按用户指令）**：`City012/main.gd`、`City012/running_gear.gd`、`City012/walk18.gd`、`City012/walker18.gd`、`City012/riders.gd`、`City012/bearing19.gd`、`Tools/testpack.py`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

---

## 4. 全套验证实测结果（0 报错）

| 测试项 | 实测结果 |
| --- | --- |
| `--map-check --story28`（刚出隧道口「星空」运镜+大字+抬头+跳过 / 捡干粮动作 / 38式举枪打罐子 / 零预设字幕校验） | **`STORY28 ERRORS 0`**（`cam_pitch=32.4°`, `alpha=1.0`, `gaze=1.0`, `no_sub=true`, `hand_prop=true`, `rifle=true`, `can_moved=4.88m`） |
| `.\开发试玩.cmd --check`（`WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 5. 回退步骤

- 回退至第 10 轮纯刚体版：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-rigidbody-v2` 并跑 `.\开发试玩.cmd --check`。
- 回退至第 8 轮刚体改造前：执行 `git reset --hard v0.26.1-pre-rigidbody` 并跑 `.\开发试玩.cmd --check`。
