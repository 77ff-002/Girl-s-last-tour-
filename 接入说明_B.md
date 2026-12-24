# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 9 轮（方案 A 落地：240 Hz 真 6-DOF 刚体 + 7 点物理射线悬架半履带车；100% 保留 `control20.gd` 原版平地驾驶手感）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - 回滚基线标签：`v0.26.1-pre-rigidbody`（第 8 轮干净状态）
  - 本轮提交：`feat: 240Hz 6-DOF rigid-body raycast-suspension Kettenkrad`
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/walk18.gd`、`City012/walker18.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**，平地巡航 `7.60 m/s`、冲刺 `12.0 m/s`、倒车 `-3.6 m/s`、刹停与滑行手感 100% 保留原版。

---

## 1. 本轮新增核心改动（方案 A：真 6-DOF 刚体载具物理）

1. **240 Hz 6-DOF 辛积分刚体 + 7 点射线弹簧阻尼悬架（`City012/running_gear.gd`）**
   - 彻底告别旧版直立胶囊体 + 假角度倾斜：在 `running_gear.gd` 内部实现完整的 6 自由度刚体求解器（`MASS = 1200 kg`，带双人配重真实质心 `COM_LOCAL = (0, 0.54, -0.06)`，三轴主转动惯量 `I = (1050, 720, 240)`，每物理帧 4 子步 = `240 Hz` 辛欧拉积分，确保真实游玩与 `qa12` 同步无头测试 100% 一致）。
   - **7 点物理射线悬架**（左右各 3 组履带负重轮 + 1 组摩托车前叉）：实时射线探测真实地面高度与法线；弹簧阻尼力直接作用在真实地面接触点 `hit_pos[i]`；采用真实非对称减震器（压缩柔和、回弹高阻尼 `1.45x`）与主履带橡胶限位块（前叉自由压缩，落地不弹跳、不穿地）；前轮与前主动轮增设轮弧前探射线，实现顺畅物理上坎。
   - **3 形状复合车身 3D 碰撞求解**：主车体、上部防滚/风挡箱体、前鼻球体通过 `space.collide_shape()` 计算精确接触点、穿透深度与法线，施加法向恢复（撞墙清晰反弹 `e=0.28`，落地吸能 `e=0.03`）与切向库仑摩擦，支撑侧翻/倒扣后的真实车体支撑与滑动。
   - **真实 3D 翻车与扶正**：大倾角侧坡（`>44°`）或剧烈斜撞时防倾杆随倾角平滑退出，质心越过下坡履带支点后自然发生真物理侧翻/底朝天翻覆（`rig_up.y < 0.42` 持续 `>0.45 s` 判定翻覆并自动退出自动驾驶）；支持按 `R` 原地平滑扶正或按 `E` 安全下车。
   - **原版平地手感无缝衔接**：继续直接调用原版 `control20.gd` 输出目标车速与转向角，以高刚度纵向牵引与横向履带抓地力跟踪目标速度，彻底消除“肥皂滑行”与平地发飘。
2. **主循环接入与影子胶囊兼容（`City012/main.gd`、`City012/walk18.gd`）**
   - `main.gd` 驾驶态改由 `gear.step_physics()` 驱动，并同步影子 `CharacterBody3D`（`player`），保证全项目 40+ 处原生 `player.is_on_floor()` / `get_floor_normal()` 调用（含积雪脚印、相机、QA 套件）100% 兼容。
   - 接入翻车状态下按 `R` 原地扶正、按 `E` 安全下车（`walk18.gd` 下车点改用水平侧向向量，防止翻车时下车卡入地面）及自动驾驶偏航角同步。

---

## 2. 既有干净改动汇总（第 1–8 轮保留）

1. **体积雪与多层雪地印迹（`snow20.gd`、`marks24.gd`、`art/drift20.gdshader`）**：修复晴间云雪地体积雪消失 Bug、车底黑框、路沿锯齿雪墙与斜坡条纹；保留室内外雪厚、补全下车首步脚印，支持多层城市同一 XZ 多层印迹动态淘汰与压缩重载。
2. **底层瘦身与去常驻 HUD（`main.gd`、`bearing19.gd`）**：移除 13 话老单关与常驻 HUD，统一为极简开发入口（保留快捷传送选点、`F3` 左上角坐标与 `F4` 复制坐标）。
3. **人物步态差异与基础空格跳跃（`walk18.gd`、`walker18.gd`、`main.gd`）**：优化跑步动作僵硬感，拉开尤莉与千户步幅/步频/相位/摆臂个性差异，补齐步行 `KEY_SPACE` 跳跃与屈膝落地衔接。

---

## 3. 新增 / 修改的相对路径

- **修改（B 默认职责）**：
  - `City012/snow20.gd`
  - `City012/marks24.gd`
  - `City012/art/drift20.gdshader`
- **修改（A 职责 / 共享文件，按用户指令）**：
  - `City012/running_gear.gd`（本轮新增：240 Hz 6-DOF 刚体与 7 点射线悬架核心）
  - `City012/main.gd`（接入刚体驱动、影子胶囊同步与翻车 `R`/`E` 处理）
  - `City012/walk18.gd`（翻车安全下车水平向量）
  - `City012/bearing19.gd`
  - `City012/walker18.gd`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 8 项，冲突 0 项。`

---

## 4. 已跑的验证与实测数据

| 命令 / 测试项 | 实测结果 |
| --- | --- |
| `.\开发试玩.cmd --check`（含 `WALK25`） | `WALK25 ERRORS 0`、`CHECK OK` |
| 刚体 5 项专项测试（`verify_rigid.gd`） | **`ALL_RIGID_TESTS true`**：平地 `y_err=0.0 cruise=7.6 brake_m=2.82 max_lat=0.0`；上 0.35m 坎 `gain=0.52`；16° 满速飞坡 `air=0.94s above_top=0.38m impact=6.2`；50° 侧坡真翻车 `min_up_y=-0.02 flipped=true righted=true`；撞墙反弹 `min_rebound_v=-1.34` |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`**（46.66m 自由落体 `3.067s peak=30.25`，悬架回稳 `-0.0353 -> -0.0047`，16m 悬崖飞跃 `vx=7.60 in 1.717s x=12.99 nose=-0.130`） |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`**（100% 保留原版手感） |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`**（`grip=0.000136`, `boots=0.254`, `metres=73.60`, `pages=6`） |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |
| `python -X utf8 .\对比双方改动.py --only-b` | `基线 464 个文件，差异 8 项，冲突 0 项` |

---

## 5. 回退步骤

- **一键回到刚体改造前（第 8 轮干净状态）**：在 `AgentB\LastLight_012` 目录执行 `git reset --hard v0.26.1-pre-rigidbody` 并运行 `.\开发试玩.cmd --check`。
- **完整回退至 0.26.1 共同基线**：用共同基线覆盖上述 8 个修改文件并删除 `接入说明_B.md`，再运行 `.\开发试玩.cmd --check`。
