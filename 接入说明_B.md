# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 15 轮（尤莉《森林之子》风格自主探索 AI 升级 + 蹲下研究/坐地休息全套 IK 动作；全套 7 项 QA 均 0 报错）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v4`：第 14 轮稀疏留白 4K 分层远景版
  - `v0.26.1-yuuri-ai-v1`：本轮尤莉自主探索 AI 版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界改动（均按用户指令）：`City012/companion21.gd`（本轮新增）、`City012/walker18.gd`（本轮新增蹲/坐 IK）、`City012/walk18.gd`（本轮放宽日常散步间距）、`City012/running_gear.gd`、`City012/main.gd`、`City012/bearing19.gd`
  - **关键保护**：原版手感核心 `City012/control20.gd` **全程未改动（与 0.26.1 基线 0 差异）**。

---

## 1. 本轮新增核心改动（尤莉《森林之子》式自主活体 AI）

解决此前尤莉“长期锁死在千户身后 1 米、探索一次后永久锁死直到千户走远 10 米才解锁”的牵绳感，将其升级为真正有好奇心和独立生活节奏的同行伙伴：

1. **多跳自主探索循环 + 去重记忆（`City012/companion21.gd`）**
   - **解除单次锁死与短绳召回**：自由探索活动半径从 `10.4 m` 放宽至 `16.8 m`，单次停留不再立刻跑回千户身边，而是以 78% 概率**连续多跳串行探索**（最多 5 跳），并维护最近 10 个去过地点的记忆环（`memory`）避免来回打转。
   - **逛街主动脱离（`stroll_free`）**：不再要求千户站着不动；千户在广场/遗迹慢慢转悠看风景超过 `3.6 s` 时，尤莉也会自然脱离去逛自己的；停步时则等她伸完大懒腰（或接完雪花）后立刻出门探索。
   - **6 类活体自主行为（`discover_activity`）**：
     1. **检查停放的半履带车（`_try_bike_check`）**：主动走到履带车旁查看车体/货架，或蹲下检查履带（随机冒泡吐槽“履带车没问题吧～”“车上还有压缩饼干吗？”）；
     2. **蹲下好奇研究杂物/玩雪（`_try_crouch_curiosity`）**：用膝腰高度射线扫描周围低矮杂物/箱体/路沿，或在雪地上选点走过去蹲下伸手戳戳看看（“这是什么东西呀……能吃吗？”“这里的雪软乎乎的呢～”）；
     3. **寻找安全高台远眺风景（`_try_vista`）**：探测前方安全落差边缘，在边缘前 `1.35 m` 停下远眺云雾与远景城市，并会向千户招手/指景；
     4. **逛累了就地坐下休息（`_try_sit_break`）**：连逛 2–3 个点后找空地坐下来吹风看天看千户（“走累啦，我先坐一会儿～”“小千，要不要休息一下吃点东西？”）；
     5. **自主建筑观察与广域漫步（`_try_wall_or_roam`）**：在 `3.6–10.5 m` 范围内多方向绕障巡游（升级 `route()` 多宽距绕障规划，轻松绕过履带车与柱子）；
     6. **完整保留全部原有协作直觉**：雨雪优先找屋檐招手避雨雪、落差预警指路、顺着千户视线共看、命名剧情地标（如“灯旁的手记”）发现与分享。
   - **丝滑呼唤与跟紧切换**：按 **`B`** 立刻呼唤尤莉起身小跑回来（“来啦小千！”），并在 `8 s` 内贴近陪伴；按 **`Shift + B`** 可随时在“自由探索”与“跟紧千户”之间切换；千户冲刺远离或按 `E` 上车时她会自动起身追上。
2. **新增蹲下研究与坐地休息全套全身 IK 动作（`City012/walker18.gd`）**
   - `crouch_w`：屈膝下蹲（重心下降 `0.29 m`）、躯干前倾、歪头观察、右手探向地面/物体轻戳、左手扶膝保持平衡；
   - `sit_w`：舒展坐地（重心降至 `0.31 m`）、双腿自然前伸微张、双手后撑地面微微后仰，面带轻松微笑抬头看天看千户；起身时通过 `stand_wait` 平滑站起再起步，杜绝坐姿滑步。
3. **日常散步松弛间距（`City012/walk18.gd`）**
   - 在非“跟紧模式”、非呼唤期内慢慢散步时，自然间距由紧贴脚跟的 `1.04 m` 放宽至 `1.58 m`，并完全保留并肩走（`SIDE25`）与全部原有队列逻辑。

---

## 2. 修改文件清单（相对 `AgentB\LastLight_012`）

- **B 默认职责（6 项）**：`City012/art/horizon.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
- **A 职责 / 共享文件（6 项，按用户指令）**：`City012/companion21.gd`（本轮新增）、`City012/walker18.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/main.gd`、`City012/bearing19.gd`
- **确认未改（0 差异）**：`City012/control20.gd`
- **交付文档**：`接入说明_B.md`

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 17 项，冲突 0 项`（本轮仅改动 `companion21.gd`、`walker18.gd`、`walk18.gd` 与 `接入说明_B.md`）。

---

## 3. 全套 7 项 QA 验证结果（全绿 0 报错）

| 测试项 | 结果 |
| --- | --- |
| `.\开发试玩.cmd --check`（含 `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --pair21` | **`WALK21 ERRORS 0`** |
| `--map-check --path --motion22` | **`MOTION22 ERRORS 0`** |
| `--map-check --path --mount23` | **`MOUNT23 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

---

## 4. 回退步骤

- 仅回退本轮尤莉 AI：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-horizon-v4` 并跑 `.\开发试玩.cmd --check`。
- 随时切换历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`。
