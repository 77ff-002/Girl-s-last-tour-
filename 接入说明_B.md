# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 14 轮（远景升级 v4：按玩家“减密留白”反馈完成《少终》苍凉寂寥感重构 —— `4096×512` 纤细尺度 + 5 座稀缺极远巨构 + 大面积空雾留白，与现有 3D 远景建筑无缝融为一体）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v1` / `v2` / `v3`：前三轮远景迭代存档
  - `v0.26.1-horizon-v4`：本轮稀疏留白苍凉感 4K 全景远景版（当前最新）
- **双人边界说明**：
  - **本轮改动 100% 属于 B 职责域（天空/天气/后处理/远景）**：`City012/weather.gd`、`City012/art/horizon.gdshader`、`City012/art/print.gdshader`
  - 既有 B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 既有跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮核心升级（“减密留白”——还原《少女终末旅行》的苍凉寂寥与巨物尺度）

采纳用户关键判断（上一版远景铺得过满过密，挤压了天空与孤独感），在 `City012/weather.gd` 与 `City012/art/horizon.gdshader` 中做减法与精细化升级：

1. **大幅减密与大面积空旷留白（`4096×512` 3 层 RG8 Mipmap 全景）**
   - **极远景第 3 层（`36 km`）**：从 11 座满铺砍至全 360° 仅留 **5 座稀缺巨型退台都市远影**，相互隔开 60°–90° 的大片宁静天空与空雾，顶部引入漂浮云丝噪点柔和消融进天色，彻底告别硬方角贴片感，且低海拔（水坝）轻柔安静、高海拔（雪原/观景台）更具巨物压迫感。
   - **远景第 2 层（`18 km`）**：留出约 50% 开阔雾海间隙，仅在错落孤岛区呈现柔和雾蓝（`35%` 对比度）的工业剪影，与第 3 层和第 1 层之间各以宽阔的流动亮雾带隔开。
   - **近远景第 1 层（`9 km`）**：横向精度提升至 `4096px`，建筑收细为修长纤细的工业废墟、1px 精细交叉桁架与细烟囱吊机，压低整体视高（`y_top=0.122`），将 75% 画面还给干净平静的蔚蓝晴空与辽阔水面，实机与 `layers.citybin` 原生 3D 远景楼群浑然一体、难辨边界。
2. **地平线 0px 无缝雾海消融与 3D 视差**
   - 保持 `print.gdshader` 远海雾带无缝衔接与 3 层真 3D 圆柱视差、全天候（晴/阴/暮/夜/层间红隙/浓雾暴雪）自适应配色。

---

## 2. 修改文件清单（相对 `AgentB\LastLight_012`）

- **B 默认职责（6 项）**：`City012/weather.gd`、`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
- **A 职责 / 共享文件（5 项，前轮按用户指令）**：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 11 项，冲突 0 项。`

---

## 3. 全套验证结果（0 报错 + 实机出图审片通过）

| 测试项 | 结果 |
| --- | --- |
| `.\开发试玩.cmd --check`（含 `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| 实机 1280×720 渲染审片（水坝外海 + 高层雪地观景台） | 空旷留白与孤寂巨构氛围极佳，与原生 3D 远楼自然融合，无硬地平线 |
| `python -X utf8 .\对比双方改动.py --only-b` | **`差异 11 项，冲突 0 项`** |

---

## 4. 回退步骤

- 随时在 `AgentB\LastLight_012` 执行 `git reset --hard <tag>`（如 `v0.26.1-horizon-v3` / `v0.26.1-rigidbody-v2` / `v0.26.1-pre-rigidbody`）并跑 `.\开发试玩.cmd --check`。
