# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 13 轮（原作考据升级：将半履带车后部原本插着的 Sculta 38 式步枪拆为独立可取放部件；靠近车辆按 `F` 由**尤莉**取下真步枪，镜头与操作权平滑切换至尤莉身上，千户绝不持枪）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-story-v2`：第 12 轮剧情精修版（无预设字幕、桥尽头「星空」）
  - `v0.26.1-story-v3`：本轮原作持枪切人版（尤莉从车上取枪并接管视角与操控）
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`、`City012/art/horizon.gdshader`
  - 新增剧情模块：`City012/story28.gd`（已在 `Tools/testpack.py` 打包清单注册）
  - 跨边界改动（均按用户指令）：`City012/kit17.gd`、`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/walker18.gd`、`City012/riders.gd`、`City012/bearing19.gd`、`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（0 差异）**。

---

## 1. 本轮新增：剧情演出与角色动作系统（无外挂语音即可完整跑通，已预留语音自动加载位）

1. **数据驱动剧情导演模块（`City012/story28.gd`）**
   - **清空全部预设对白字幕**：移除隧道、星空、营地、捡干粮、打罐子的全部预设台词与命中提示，保留完整的字幕与外部语音自动播放底层（`user://voices/<id>.ogg|.wav`），等待后续按实机语音逐条接入。
   - **第一章全程星空 + 出口桥尽头仰望运镜**：
     - 进入第一章（一层 `y < 270m`）从开局隧道内起即无缝锁定为星夜（`night = 1.0`、`Light.NIGHT`），刚出隧道抬头就是完整星空与银河，绝不再在半路突兀切天（按 `T` 仍可手动临时切换时段调试，升入二层后自动解除第一章夜空锁定）；
     - 驶至出口桁桥尽头开阔雪地 **`Vector3(400, 152, 1105)`**（`radius=12`）时仅触发平滑仰望运镜与大字标题卡「星 空」（机位 `cam_side=0.55, cam_height=1.48, pitch=+32°` 避开栏杆）；
     - `快捷传送选点 → 剧情演示：星空与靶场` 起点设在出口桥中后段 **`Vector3(432.9, 152.1, 1116.1)`**，向前开出桥尽头即触发「星空」。
   - **程序化星夜与银河（`City012/art/horizon.gdshader`）**：在 `night > 0.01` 时于高空渲染双层闪烁星点与斜贯天顶的淡雅银河带（白昼与夕阳画面完全不变）。
2. **角色实时动作与物品交互（`City012/walker18.gd`、`City012/riders.gd`、`City012/story28.gd`）**
   - **仰望星空姿态**：无论在半履带车上（`riders.gd`）还是步行（`walker18.gd`），「星空」演出期间千户与尤莉双人同步抬头仰望夜空。
   - **弯腰拾取干粮动作（按 `F`）**：雪原亮灯营地（`Vector3(382, 152, 1108)`）摆放真实 3D 干粮模型（`props/Rations.glb`）；步行靠近显示 `F  捡起干粮`，按下后千户转身面向干粮 → 下蹲弯腰 → 右手伸向地面抓住 3D 干粮 → 起身端起查看 → 收入背包，同时尤莉开心挥手并触发对白。
   - **原作考据：车上原版 Sculta 38 式步枪拆件 + 尤莉取枪与视角切换（`kit17.gd`、`walker18.gd`、`walk18.gd`、`story28.gd`）**：
     - 在 `kit17.gd:split_baggage()` 中把 `cast17.citybin` 里原本烘焙在 `baggage` 末尾的 Sculta 步枪顶点（`v[6904..7279]`）无损拆成 `rifle_rack`（车上 `BikeRifle`）与 `rifle_hand`（手持朝向 `+Z`，带原版卡通着色与黑描边）；
     - **千户不再持枪**；步行靠近半履带车（`< 3.8m`）显示 **`F  尤莉从车上取枪`**，按下后车上 `BikeRifle` 立刻取下消失、尤莉伸手接过真步枪并双手端持，**相机用 `0.55 s` 平滑过渡到尤莉身上并切换玩家控制尤莉**（千户在旁跟随观望）；
     - 控制尤莉时：平时双手自然横端步枪行走，按 **`Q`**（切换）或按住 **`右键`** 举枪贴腮瞄准并切入尤莉右肩过肩视角+中心准星，**`左键`** 开枪（枪口火光、双手同步后坐力、枪声与物理击飞铁罐子）；
     - 走回车旁按 **`F  把枪放回车上`**（或直接按 **`E`** 上车），步枪重新插回半履带车后架，视角与操控平滑交还给千户。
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
- **A 职责 / 共享文件（8 项，按用户指令）**：`City012/kit17.gd`、`City012/main.gd`、`City012/running_gear.gd`、`City012/walk18.gd`、`City012/walker18.gd`、`City012/riders.gd`、`City012/bearing19.gd`、`Tools/testpack.py`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

---

## 4. 全套验证实测结果（0 报错）

| 测试项 | 实测结果 |
| --- | --- |
| `--map-check --story28`（桥尽头「星空」+ 零预设字幕 / 千户捡干粮 / 尤莉从车取原版 Sculta 枪+切视角+射击打罐+放回还权） | **`STORY28 ERRORS 0`**（`CAST17 48`, `bike_hidden=true`, `ctrl_yu=true`, `chito_no_gun=true`, `can_moved=4.34m`, `bike_vis=true`） |
| `.\开发试玩.cmd --check`（`WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 5. 回退步骤

- 回退至第 10 轮纯刚体版：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-rigidbody-v2` 并跑 `.\开发试玩.cmd --check`。
- 回退至第 8 轮刚体改造前：执行 `git reset --hard v0.26.1-pre-rigidbody` 并跑 `.\开发试玩.cmd --check`。
