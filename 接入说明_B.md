# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 11 轮（远景分层巨型城市天际线与柔和雾海地平线优化 —— 完全位于 B 职责域的视觉/大气着色器升级）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v1`：第 9 轮刚体初版
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v1`：本轮远景分层巨构城市与柔和地平线版（当前最新）
- **双人边界说明**：
  - **本轮改动 100% 属于 B 职责域（天空/天气/后处理/远景）**：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`
  - 既有 B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 既有跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮新增改动（远景分层城市与地平线雾海融合）

对照《少女终末旅行》原片水坝远景与高层迷雾分层城市截图，解决原版“主地图外一片空白”和“远海截断处存在锋利蓝白硬边地平线”两个问题：

1. **360° 无缝 3 层分层巨型城市远景天穹（`City012/art/horizon.gdshader`）**
   - **动漫级天空渐变**：晴天（`wash`）上方调整为更沉静通透的蔚蓝天顶，柔化卷云对比度，向下平滑过渡到带乳白青晕的明亮地平线雾带，地平线以下平滑衔接云海雾色，彻底消除 `dir.y = 0` 硬切。
   - **3 个纵深层次的《少终》标志性分层巨构建筑群**（按 `cam_y` 动态计算真实几何视平线下倾，从水坝 `y=122` 到最高层观景台 `y=1082` 皆自然贴合地平线，并自适应白昼/阴天/夕阳/月夜/层间红隙/浓雾暴雪全天候配色）：
     - **远景第 3 层（极远上层巨构）**：双网叠合的巨型阶梯高塔与悬挑上层板/空中连廊，在淡青白厚雾中若隐若现；
     - **远景第 2 层（远方工业城市与钢桁架桥）**：变宽阶梯工业塔楼、筒仓、双烟囱、天线桅杆，以及横跨相邻塔楼之间的双层交叉斜撑钢桁架桥；
     - **远景第 1 层（中远废墟剪影与贴水雾带）**：细节更清晰的水岸工业废墟与吊机轮廓，底部由随风缓缓流动的乳白地平线雾带柔和包裹；各层之间均穿插独立雾幕营造层间纵深感。
2. **远景地平线无缝雾化消融与 1px 描边消除（`City012/art/print.gdshader`）**
   - 原版硬地平线根因在于 `layers.citybin` 底层水平面在 `cam.far = 11500m` 被裁剪，后处理将远海染成青色而上方天空突变为亮白，且深度不连续触发了 1px 描边线。
   - 现对 `650m–1400m` 之外的远处渐隐深度描边 `ink`，并对 `1100m–5200m` 远景几何及地平线附近视线叠加与天穹完全同色的流动雾带 `mist_col`（同步覆盖晴天、阴天、夕阳、月夜及黑白漫画模式），在到达远裁剪面前已 100% 融入地平线雾海，**零硬边、零接缝**，同时 `500m` 内近中景保持原有清晰锐度与线条质感。
3. **天穹与后处理统一大气参数同步（`City012/weather.gd`）**
   - 实时计算全天候统一的地平线雾色 `horiz_mist`，同步下发 `mist_col`、`cam_y`、`haze`/`weather_haze`、`night` 给 `horizon.gdshader` 与 `print.gdshader`，并将 `env.fog_sky_affect` 设为 `0.0` 确保天穹与远景雾色严丝合缝。

---

## 2. 既有干净改动汇总（第 1–10 轮保留）

1. **240 Hz 真 6-DOF 刚体载具 v2（`running_gear.gd`、`main.gd`、`walk18.gd`）**：7 点物理射线越野悬架（`14cm` 爬坡行程 + `25°` 陡坡全轮贴地与驻车防倒溜）、4 组无棱角圆胶囊/球体碰撞、真实防倾杆与 `~50°` 静态倾翻角（平地 S 弯与 `25°` 侧坡稳稳不翻，`54°+` 极端侧坡真翻车并支持 `R` 原地扶正 / `E` 下车）；`control20.gd` 0 差异完整保留原版手感。
2. **体积雪与多层雪地印迹（`snow20.gd`、`marks24.gd`、`art/drift20.gdshader`）**：修复晴间云雪地体积雪消失、车底黑框、路沿锯齿雪墙与斜坡条纹；支持多层城市同一 XZ 多层印迹动态淘汰与压缩重载。
3. **底层瘦身、去常驻 HUD、步态差异与空格跳跃（`main.gd`、`bearing19.gd`、`walk18.gd`、`walker18.gd`）**。

---

## 3. 修改文件清单（相对 `AgentB\LastLight_012`）

- **B 默认职责（6 项）**：
  - `City012/art/horizon.gdshader`（本轮新增）
  - `City012/art/print.gdshader`（本轮新增）
  - `City012/weather.gd`（本轮新增）
  - `City012/snow20.gd`
  - `City012/marks24.gd`
  - `City012/art/drift20.gdshader`
- **A 职责 / 共享文件（5 项，前轮按用户指令）**：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 11 项，冲突 0 项。`

---

## 4. 全套验证结果（0 报错 + 实机出图审片通过）

| 测试项 | 结果 |
| --- | --- |
| `.\开发试玩.cmd --check`（含 `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| 实机 1280×720 渲染审片（水坝外海 + 高层雪地观景台） | 地平线硬边完全消除，3 层分层巨构与交叉桁架桥/雾带融合自然，0 着色器报错 |
| `python -X utf8 .\对比双方改动.py --only-b` | **`差异 11 项，冲突 0 项`** |

---

## 5. 回退步骤

- 仅回退本轮远景与地平线：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-rigidbody-v2` 并跑 `.\开发试玩.cmd --check`。
- 完整回退至 0.26.1 共同基线：用基线覆盖上述 11 个文件并删除 `接入说明_B.md`，再跑 `.\开发试玩.cmd --check`。
