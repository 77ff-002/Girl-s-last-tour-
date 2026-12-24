# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 10 轮（240 Hz 真 6-DOF 刚体载具 v2：修复防倾杆反相易翻车 Bug、换装无棱角圆胶囊车体碰撞、修复陡坡贴地俯仰与坡道驻车；100% 保留 `control20.gd` 原版平地手感）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v1`：第 9 轮刚体初版
  - `v0.26.1-rigidbody-v2`：本轮刚体精修版（推荐当前游玩）
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/walk18.gd`、`City012/walker18.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮专项修复（针对实机试玩反馈的 3 大痛点）

1. **彻底解决“太容易翻车”（`City012/running_gear.gd`）**
   - **揪出并修复隐蔽根因**：v1 版防倾杆（Anti-Roll Bar）力矩符号写反，变成了“哪侧压缩反而把哪侧继续往地里拽”的正反馈助翻器；已修正为正确方向（把受压侧顶起、舒张侧拉下）。
   - 下压重型履带车重心（`COM_LOCAL.y: 0.54 -> 0.44`，静态倾翻角提升至 `~50°`），侧倾转动惯量翻倍（`I_z: 240 -> 520`），急转弯横向抓地力力臂上移至侧倾中心（`y=0.24`、封顶 `0.95G`），仅在车身已倾倒超过 `44°` 时才过渡到地面触点：
     - 满速 `12 m/s` 急打 S 弯最大侧倾仅 `~5.7°`（`s_up = 0.995`），稳如泰山；
     - `25°` 侧坡横穿稳定贴地不翻（`min_up = 0.86`）；
     - 只有冲上 `54°+` 极端陡侧坡或剧烈斜坠才会真实物理翻车，并支持 `R` 原地扶正 / `E` 安全下车。
2. **彻底解决“撞到障碍物卡角/乱翻/爬墙”（`City012/running_gear.gd`）**
   - 将原 3 个锐角方盒碰撞体全部替换为 **4 个无棱角圆滑碰撞体**（左右双侧圆头胶囊 + 顶部防滚圆胶囊 + 前轮球，底盘离地间隙提升至 `0.44 m` / 车头 `0.52 m`），彻底消除直角边卡墙角、卡坡底、卡路边立柱。
   - 碰撞解算改为选取最深单一接触对保证法线与力臂严格一致；侧墙刮擦改为低摩擦滑移（`mu = 0.05`）并压低侧壁诱导的滚转/俯仰冲量（`0.16x`），斜蹭护栏与立柱顺滑带偏而不乱翻；正面撞墙自动卸除前进油门防止按住 `W` 爬墙。
3. **彻底解决“遇到坡道异常”（`City012/running_gear.gd`）**
   - 悬架射线起点抬高至 `+0.46 m`（离地 `0.98 m`），杜绝高速冲陡坡时射线起于坡面网格内部而漏检。
   - 越野悬架行程加大（`MOUNT_Y=0.52`, `REST_LEN=0.72`, `EQ_COMP=0.20`），正常爬坡放开 `14 cm` 压缩行程（仅 `>6 m/s` 高空重落体才收紧到 `4.2 cm` 液压硬限位并吸收角速度），且限制悬崖阻尼绝不干涉上坡抬头 —— 实测冲上 `25°` 陡坡时 7 组悬架全部贴地（`hits = 7`）、车身顺滑抬头贴合坡面。
   - 上坎前探射线改为**仅在高于当前坡面切平面 `5–44 cm` 的真台阶处触发**，绝不误触发干扰连续坡道。
   - 补齐坡道重力前馈与**无油门坡道驻车防倒溜**（`25°` 坡半坡停车滑移仅 `0.06 m`，且踩 `S` 倒车立即解锁不发粘）。

---

## 2. 既有干净改动汇总（第 1–8 轮保留）

1. **体积雪与多层雪地印迹（`snow20.gd`、`marks24.gd`、`art/drift20.gdshader`）**：修复晴间云雪地体积雪消失、车底黑框、路沿锯齿雪墙与斜坡条纹；保留室内外雪厚、补全下车首步脚印，支持多层城市同一 XZ 多层印迹动态淘汰与压缩重载。
2. **底层瘦身与去常驻 HUD（`main.gd`、`bearing19.gd`）**：移除 13 话老单关与常驻 HUD，统一极简开发入口（保留快捷传送选点、`F3` 左上角坐标与 `F4` 复制坐标）。
3. **人物步态差异与基础空格跳跃（`walk18.gd`、`walker18.gd`、`main.gd`）**：优化跑步僵硬感、拉开尤莉与千户步态个性差异，补齐步行 `KEY_SPACE` 跳跃与屈膝落地衔接。

---

## 3. 修改文件清单（相对 `AgentB\LastLight_012`）

- **B 默认职责（3 项）**：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
- **A 职责 / 共享文件（5 项，按用户指令）**：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 8 项，冲突 0 项。`

---

## 4. 全套 13 项验证实测结果（0 报错）

| 测试项 | 实测结果 |
| --- | --- |
| 1. `RIG_FLAT`（平地巡航 / 刹停 / 满速 S 弯防翻） | `y_err=0.0 cruise=7.58 brake_m=2.82 s_up=0.995` — **`ok=true`** |
| 2. `RIG_CURB_UP`（0.35m 上坎） | `gain=0.64 min_up=0.98` — **`ok=true`** |
| 3. `RIG_SLOPE`（25° 满速冲坡 + 贴地 + 半坡驻车） | `climb=7.14/5.92 pitch=18.0deg hits=7 hold=0.06` — **`ok=true`** |
| 4. `RIG_SIDE_25_SAFE`（25° 侧坡安全行车） | `min_up=0.86 overturned=false` — **`ok=true`** |
| 5. `RIG_OBSTACLE_GRAZE`（18° 护栏+立柱满速斜蹭） | `min_up=1.0 overturned=false` — **`ok=true`** |
| 6. `RIG_RAMP_JUMP`（16° 满速飞坡） | `air=0.74 above_top=0.18 impact=5.0` — **`ok=true`** |
| 7. `RIG_ROLLOVER_54`（54° 极端侧坡真翻 + `R` 扶正） | `min_up_y=-0.2 flipped=true righted=true` — **`ok=true`** |
| 8. `RIG_WALL_CRASH`（正面撞墙反弹不翻不爬墙） | `min_rebound_v=-0.98 min_up=1.0` — **`ok=true`** |
| 9. `.\开发试玩.cmd --check`（`WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| 10. `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| 11. `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| 12. `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| 13. `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 5. 回退步骤

- 回退至刚体改造前（第 8 轮）：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-pre-rigidbody` 并跑 `.\开发试玩.cmd --check`。
- 回退至 0.26.1 共同基线：用基线覆盖上述 8 个文件并删除 `接入说明_B.md`，再跑 `.\开发试玩.cmd --check`。
