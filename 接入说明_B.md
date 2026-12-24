# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 13 轮（远景升级 v3：彻底告别程式化几何重复感，改用 3 张 `3072×512` 启动期动态绘制的动漫水彩感全景图 + 硬件 Mipmap 大气柔焦 + 蓬松翻滚云雾谷 + 真实 3D 视差，紧贴图二/图三原片质感）
- **交付时间**：2026-12-24
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v1` / `v2`：前两轮远景迭代存档
  - `v0.26.1-horizon-v3`：本轮手绘全景 3 层远景终版（当前最新）
- **双人边界说明**：
  - **本轮改动 100% 属于 B 职责域（天空/天气/后处理/远景）**：`City012/weather.gd`、`City012/art/horizon.gdshader`、`City012/art/print.gdshader`
  - 既有 B 职责改动：`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 既有跨边界改动（均按用户指令）：`City012/running_gear.gd`、`City012/main.gd`、`City012/walk18.gd`、`City012/bearing19.gd`、`City012/walker18.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮核心重做（紧贴原片图二/图三质感的 3 层手绘远景全景）

放弃易显假感的纯着色器周期重复几何，在 `City012/weather.gd` 启动初始化时用 C++ 原生 `Image.fill_rect` 在 `<20ms` 内实时绘制 **3 张 360° 无缝 `3072×512` RG8 Mipmap 全景图**（R 通道存建筑/桁架剪影，G 通道存受光面/背阴面/层板带/屋顶雪檐明暗），再在 `City012/art/horizon.gdshader` 中叠加翻滚云雾团与 3D 视差合成：

1. **近远景第 1 层（`pano_near`，`7.5 km`，`mip=0.0`，清晰冷青灰 `68%` — 对照原片图二）**
   - 修长密集的工业塔群、高耸阶梯主塔、双烟囱、天线桅杆、带斜臂的工业吊机，以及**严丝合缝架设在相邻塔楼之间的双层交叉斜撑钢桁架桥**，顶部带淡淡受光/雪檐高光，底部由贴水乳白雾带自然包裹。
2. **远景第 2 层（`pano_far`，`15 km`，`mip=0.45`，柔焦雾蓝 `44%`）**
   - 更大体量的多层退台工业综合体与高架钢桁架连桥，与第 1 层之间以蓬松不规则的流动亮雾带（`puff_mist`）隔开，拉开清晰的前后纵深。
3. **极远景第 3 层（`pano_ultra`，`30 km`，`mip=0.85`，幽淡雾青 `26%` — 对照原片图三）**
   - 11 座错落分布、高耸入云的非对称多层巨型都市堡垒（多层退台主体 + 侧翼悬挑平台与斜撑 + 吊机与塔尖 + 两端严格锚接相邻巨构的高空跨雾连桥），之间留出开阔云雾山谷与沉静干净的蔚蓝晴空。
4. **地平线 0px 硬边消融与全天候自适应（`print.gdshader`、`horizon.gdshader`、`weather.gd`）**
   - 晴空上方还原图二那样干净平静的动漫蔚蓝渐变（仅极高处保留淡淡卷云，不再凌乱），远海裁剪面通过与天穹同色的流动雾带无缝融入贴水雾层，零硬边、零 1px 描边线；支持白昼/阴天/夕阳/月夜/层间红隙/浓雾暴雪与真 3D 水平/垂直视差。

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
| 实机 1280×720 渲染审片（水坝外海 + 高层雪地观景台） | 3 层景深雾幕清晰分明，无重复假感、无悬空天线/连桥、无硬地平线 |
| `python -X utf8 .\对比双方改动.py --only-b` | **`差异 11 项，冲突 0 项`** |

---

## 4. 回退步骤

- 随时在 `AgentB\LastLight_012` 用 `git reset --hard <tag>` 切换回 `v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v1`、`v0.26.1-horizon-v2` 并跑 `.\开发试玩.cmd --check`。
