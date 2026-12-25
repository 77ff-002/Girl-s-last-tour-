# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 14 轮（新增行囊背包系统 `bag28.gd` + 全面升级 38 式步枪持枪与栓动开枪手感）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-story-v3`：第 13 轮尤莉取枪切人与第一章全程星空版
  - `v0.26.1-story-v4`：本轮行囊背包 + 38 式栓动枪械手感升级版
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`、`City012/art/horizon.gdshader`
  - B 新增模块：`City012/story28.gd`、`City012/bag28.gd`（均已在 `Tools/testpack.py` 打包清单注册）
  - 跨边界改动（均按用户指令）：`City012/kit17.gd`、`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/walker18.gd`、`City012/riders.gd`、`City012/bearing19.gd`、`Tools/testpack.py`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（0 差异）**。

---

## 1. 本轮新增：行囊背包系统 + 38 式步枪手感全面升级

1. **行囊背包系统（新增 `City012/bag28.gd`，按 `N` 开关 / `Esc` 菜单可进）**
   - **数据驱动物品目录（`CATALOG`）**：内置 `压缩干粮`、`铝制水壶`、`备用汽油罐`、`6.5mm 步枪弹`、`三八式步枪`（实时显示 `车架收纳` 或 `尤莉持握中 · 弹仓 X/5`）、`千户的日记本`（关键物品防误丢）。
   - **12 格分类行囊 UI**：支持 `全部 / 补给 / 装备 / 关键` 分类筛选、点击选中查看详情、使用补给（分食干粮恢复饱食度并触发尤莉开心反馈、喝水恢复水分、加油恢复油量）与丢弃非关键物品；底部收纳轻生存状态条与弹药统计（平时游玩画面仍保持 0 常驻 HUD）。
   - **与世界交互实时联动**：雪地营地按 `F` 捡起干粮自动入包（`+1 压缩干粮`）；尤莉开枪与换弹实时消耗背包 `6.5mm 步枪弹`；在营地箱子按 `F` 重摆罐子同步补满练习备弹。
2. **枪械持握、瞄准与栓动开枪手感全面升级（`City012/story28.gd`、`City012/walker18.gd`、`City012/main.gd`）**
   - **持枪与瞄准手感**：
     - 指数级丝滑开镜过渡（`FOV 53° -> 39°`）、随开镜比例平滑过渡的精细瞄准灵敏度（`1.0 -> 0.44`）；
     - 鼠标甩动枪身惯性滞后（`sway_x / sway_y`）与自然呼吸微晃，还原木托钢管的真实重量感；
     - **动态扩散准星**（移动扩散、开枪瞬间炸开再丝滑收拢，瞄到罐子变金）+ **金色斜十字命中反馈（`×` Hit-Marker）** + 右下极简弹药数（`5 / 15`，仅举枪/换弹时显示）。
   - **真实三八式 5 发栓动开枪闭环**：
     - **开枪瞬间**：相机临界阻尼弹簧上跳后坐力 + 微抖、枪口火光 + **枪口瞬时暖光照明（`OmniLight3D` 照亮雪夜与尤莉脸庞）**、从原版 Sculta 枪口直飞命中点的**高亮弹道拖尾（Tracer）**、分层合成枪声（超音速脆响 + 膛压低频 + 雪谷回声）以及墙面/雪地命中火星；
     - **拉栓退壳动作**：每枪后 `0.20 s` 尤莉右手自动离开扳机、向上拉动枪机拉栓、向右侧抛出**带重力与弹跳的旋转黄铜弹壳**，并同步播放金属拉栓声；
     - **5 发弹仓 + `R` 桥夹装弹**：支持按 `R`（或空仓扣扳机自动触发）播放尤莉侧枪、开栓、腰包取桥夹压弹、合栓完整动画与换弹音效，从背包扣减备弹补满 5 发。

---

## 2. 既有干净改动汇总（第 1–13 轮保留）

1. **剧情系统与第一章全程星空（`story28.gd`、`art/horizon.gdshader`、`kit17.gd`、`walker18.gd`、`walk18.gd`、`riders.gd`）**：第一章（一层 `y<270m`）全程保持星夜与银河、桥尽头无遮挡仰望运镜与大字「星 空」（零预设字幕，预留外部语音位）、千户弯腰捡干粮动画、车架原版 Sculta 步枪拆件并由尤莉取枪切换镜头与操控。
2. **240 Hz 6-DOF 刚体 + 7 点射线悬架半履带车（`running_gear.gd`、`main.gd`、`walk18.gd`）**：修正防倾杆方向防误翻车、无棱角圆胶囊碰撞、14 cm 越野坡道行程与坡道驻车，保留 `control20.gd` 原版平地手感。
3. **体积雪、多层印迹、去单关去 HUD 与人物步态跳跃（`snow20.gd`、`marks24.gd`、`drift20.gdshader`、`bearing19.gd`、`walker18.gd`）**。

---

## 3. 全套 6 项验证实测结果（0 报错）

| 测试项 | 实测结果 |
| --- | --- |
| `--map-check --story28`（第一章全程夜空 / 桥尽头星空 / 干粮拾取 / 背包增减使用 / 尤莉取枪切人 / 开枪耗弹+拖尾+飞罐 / `R` 换弹扣背包弹药 / 放枪还权） | **`STORY28 ERRORS 0`**（`STORY_BAG true before=2 after=1 hunger=100.0`, `STORY_SHOOT true mag=4 can_moved=5.28`, `STORY_RELOAD true mag=5 ammo=14/15`） |
| `.\开发试玩.cmd --check`（`WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 4. 回退步骤

- 回退至第 13 轮（无背包/基础开枪版）：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-story-v3` 并跑 `.\开发试玩.cmd --check`。
- 回退至第 10 轮（纯刚体无剧情版）：执行 `git reset --hard v0.26.1-rigidbody-v2` 并跑 `.\开发试玩.cmd --check`。
