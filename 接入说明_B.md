# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 8 轮（已回滚破坏手感的胶囊体假物理补丁，`control20.gd` 与 `running_gear.gd` 100% 还原至 0.26.1 原版，仅保留干净可用的地图/体积雪/去单关去 HUD/步态差异与基础空格跳跃）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界改动（均按用户指令）：`City012/main.gd`、`City012/bearing19.gd`、`City012/walk18.gd`、`City012/walker18.gd`
  - **重要说明**：原版驾驶手感文件 `City012/control20.gd` 与 `City012/running_gear.gd` **均未改动（与 0.26.1 基线 0 差异）**，平地驾驶手感已 100% 恢复原版。

---

## 1. 当前保留的干净改动清单

1. **体积雪与多层雪地印迹（B 职责：`snow20.gd`、`marks24.gd`、`art/drift20.gdshader`）**
   - 修复晴间云默认天气下所有雪地（雪下的阵地/白色板阵/雪原潜艇等）因 `active` 漏判 `thick > .02` 导致体积雪完全消失的 Bug。
   - 修复 `contact_patch()` 缺 `Gradient.offsets` 导致的车底黑色硬边矩形框。
   - 消除体积雪在路边高坎处拉起的垂直锯齿雪墙（收紧高度窗 + 邻格跃变抑制 + Shader 世界面法线丢弃陡峭拉伸面）与 `0.75 m` 网格斜坡条纹（改为平滑高度法线）。
   - 进出室内/隧道保留室外雪厚不从 0 重长；补全下车第一步脚印、修复静止/倒车首帧履带错位与步行开局车辆接触阴影。
   - `marks24.gd` 支持多层城市同一 XZ 超过 2 层时的槽位动态淘汰与压缩无损重载，补充 512 页 LRU 兜底。
2. **底层瘦身：去老单关、合并入口、去常驻 HUD（`main.gd`、`bearing19.gd`）**
   - `main.gd` 从 1,318 行精简至 ~640 行，彻底移除 13 话老单关代码与模式拆分菜单，统一为极简开发入口（保留快捷传送选点方便测图取坐标）。
   - 去掉常驻抬头显示（HUD），画面干净无遮挡；完整保留 `F3` 世界坐标面板（上移至左上角 `y=26`）、`F4` 复制坐标与短时 Toast。
   - `main.gd` 驾驶物理循环与 `ground_y` **完全保持 0.26.1 原版逻辑不动**。
3. **人物步态差异与基础空格跳跃（`walk18.gd`、`walker18.gd`、`main.gd`）**
   - 改善千户与尤莉跑步僵硬感（后踢折叠、3D 摆臂、肩胯扭转与弹性起伏），拉大尤莉与千户步幅（约 +21%）和步频相位差异、走路大摆臂摇晃与东张西望个性。
   - 新增步行 `KEY_SPACE` 跳跃（含 `0.10 s` 土狼时间、`0.12 s` 输入缓冲、柔和自然的屈膝落地衔接与脚步音效），并平滑处理尤莉跟随落差（去掉单帧瞬移）。
   - 顺手修复 `walk18.gd:start()` 中 `parked.transform` 晚于 `mounting.room()` 导致的下车净空检测旧坐标 Bug。

---

## 2. 新增 / 修改 / 拟删除的相对路径

- **修改（B 默认职责）**：
  - `City012/snow20.gd`
  - `City012/marks24.gd`
  - `City012/art/drift20.gdshader`
- **修改（A 职责 / 共享文件，按用户指令）**：
  - `City012/main.gd`
  - `City012/bearing19.gd`
  - `City012/walk18.gd`
  - `City012/walker18.gd`
- **已还原回基线（0 差异）**：`City012/control20.gd`、`City012/running_gear.gd`
- **新增（交付文档，不在 `City012/` 内）**：`接入说明_B.md`

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 7 项，冲突 0 项。`

---

## 3. 已跑的验证与结果

| 命令 / 测试项 | 结果 |
| --- | --- |
| `.\开发试玩.cmd --check` | `WALK25 ERRORS 0`、`CHECK OK` |
| `--map-check --path --drop15` | `QA15 ERRORS 0` |
| `--map-check --path --feel20` | `FEEL20 ERRORS 0` |
| `--map-check --path --climate27` | `CLIMATE27 ERRORS 0` |
| `--map-check --path --ride24` | `RIDE24 ERRORS 0` |
| `python -X utf8 .\对比双方改动.py --only-b` | `基线 464 个文件，差异 7 项，冲突 0 项` |

---

## 4. 后续架构建议（真物理车辆）

当前车辆底层是单个直立的 `CharacterBody3D` 胶囊体 + `running_gear.gd` 假角度倾斜，无法靠外挂补丁做出自然的翻车、真悬挂与飞坡，硬加补丁反而会破坏原版平地驾驶手感。若后续确实需要真实的翻车/撞击/飞坡物理，建议由 A/B 协作将车辆升级为真正的 **`RigidBody3D` 刚体 + 物理射线悬挂系统**。

---

## 5. 回退步骤

用共同基线覆盖上述 7 个修改文件并删除 `接入说明_B.md`，运行 `.\开发试玩.cmd --check` 即可完整回退至 0.26.1 基线。
