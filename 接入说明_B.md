# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 12 轮（远景升级 v2：《少女终末旅行》正统 4 档景深“多层基板 + 擎天斜撑巨柱 + 层板下透雾开敞空间 + 层板上高密工业城”分层巨构城市与真 3D 视差）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v1`：第 11 轮远景初版
  - `v0.26.1-horizon-v2`：本轮 4 档景深《少终》正统分层城市远景版（当前最新）
- **双人边界说明**：
  - **本轮改动 100% 属于 B 职责域（天空/天气/后处理/远景）**：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`
  - 既有 B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 既有跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0 差异）**。

---

## 1. 本轮核心升级（正统《少终》分层巨构城市 + 4 档景深层次）

针对玩家实机反馈（“像普通地球城市、看不出少终分层世界观，且需要更明确的远景/更远远景纵深层次”），在 `City012/art/horizon.gdshader` 与 `City012/weather.gd` 中彻底重构远景建筑文法：

1. **一眼可辨的《少女终末旅行》分层巨构建筑文法（`strata_layer` + `deck_city`）**
   - **严格水平的巨型分层基板（Mega-Stratum Slabs）**：以大区块中心求值确保每块横向混凝土层板绝对水平不弯曲、不悬空，带底面肋梁与明暗顶底面对比，块间留出自然断裂豁口与长跨钢桁架空中连桥。
   - **粗壮斜撑擎天巨柱 + 层板下透雾开敞空间**：每块层板下均由 3–4 根对称分布、顶部带 45° 外扩托架的巨型立柱支撑；柱间空间保持透明，可直接透过前层板底部看到后方云雾与更深层的浅色分层城市！
   - **10 倍高密层上工业建筑群 + 二层叠合上层板**：巨型层板之上以 10 倍精细尺度生长密密麻麻的阶梯厂房、竖井、双烟囱、吊机与交叉钢桁架桥，高区块上方再由立柱架起第二层上层板及二次建筑群，拉出震撼的巨构体量感。
2. **明确可辨的 4 档景深层次 + 层间云雾谷 + 真 3D 视差（`ring_coords`）**
   - `weather.gd` 实时传入相机世界坐标 `cam_pos`，4 个虚拟圆柱远景环分别位于 **`5.5 km`（较近远景，浓青灰 `77%`）→ `10.5 km`（远景，中青灰 `57%`）→ `19 km`（更远远景，浅雾蓝 `36%`）→ `34 km`（极远巨构，幽淡雾白 `20%`）**；
   - 任意两档景深之间均穿插独立流动云雾幕（`veil43` / `veil32` / `veil21`）与贴水乳白雾带，驱车或飞行移动时 4 档远景呈现真实的近快远慢 3D 水平与垂直视差。
3. **地平线 0px 硬边接缝消除（`City012/art/print.gdshader`）**
   - 延续并匹配 `mist_col` 远景消融与 `650m–1400m` 深度描边淡出，水坝远海与高层雪原边缘均无缝融入乳白雾海。

---

## 2. 修改文件清单（相对 `AgentB\LastLight_012`）

- **B 默认职责（6 项）**：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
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
| 实机 1280×720 渲染审片（水坝外海 + 高层雪地观景台） | 分层巨型基板/斜撑巨柱/层下透雾/4 档景深雾幕清晰分明，无悬空块、无硬地平线 |
| `python -X utf8 .\对比双方改动.py --only-b` | **`差异 11 项，冲突 0 项`** |

---

## 4. 回退步骤

- 回退至远景初版 / 刚体 v2：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-horizon-v1` 或 `git reset --hard v0.26.1-rigidbody-v2` 并跑 `.\开发试玩.cmd --check`。
- 完整回退至 0.26.1 共同基线：用基线覆盖上述 11 个文件并删除 `接入说明_B.md`，再跑 `.\开发试玩.cmd --check`。
