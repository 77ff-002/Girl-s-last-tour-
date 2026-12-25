# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 25 轮（第二集暴风雪天气系统：斜劈高速风雪流 + 贴地吹雪帷幕 + 车灯温暖光锥散射 + 动态阵风白雾/寒霜晕边 + 屋檐避风消音与呼啸风声合成 + 一键「暴风雪演示：驶向发电所」入口；实机 OpenGL GPU 零报错 + 6 项 QA 全绿）
- **交付时间**：2026-12-25
- **工作目录**：`C:\Users\33709\Documents\ChatGPT\comfyui\LastLight_Coop_0261\AgentB\LastLight_012`
- **本地 Git 节点**（仅在 `AgentB\LastLight_012` 内部，未触碰父目录与 AI A 工作区）：
  - `v0.26.1-pre-rigidbody`：刚体改造前的第 8 轮干净状态
  - `v0.26.1-rigidbody-v2`：第 10 轮刚体精修版
  - `v0.26.1-horizon-v4`：第 14 轮稀疏留白 4K 分层远景版
  - `v0.26.1-yuuri-ai-v1`：第 15 轮尤莉《森林之子》式自主探索 AI 版
  - `v0.26.1-clean-arch-v1`：第 16 轮底层清洁与模块化架构整理版
  - `v0.26.1-ep01-voice-v1`：第 17 轮 EP01 纯干人声语音接入版
  - `v0.26.1-chalk-ui-v1`：第 18 轮手绘粉笔风互动气泡与 3D 按需引路线版
  - `v0.26.1-ep01-canon-v1`：第 19 轮第一章原片剧情顺序与实听字幕精校版
  - `v0.26.1-ep01-spacious-v1`：第 20 轮三块红 X 空地大空间排布与两段式开箱口粮版
  - `v0.26.1-ost-starryfx-v1`：第 21 轮原版 BGM、原版「星 空」字体与 50ms 字幕精校版
  - `v0.26.1-ch1-dawn-skymeteors-v1`：第 22 轮天空幕布真实流星、舒缓星空运镜与第一章闪白转白天版
  - `v0.26.1-unified-chalk-ui-v1`：第 23 轮全游戏手绘粉笔 / 手记 UI 统一风格重构版
  - `v0.26.1-ch1-polish-v1`：第 24 轮第一章实玩 5 项集中打磨版
  - `v0.26.1-ep02-blizzard-v1`：本轮第二集暴风雪天气系统版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`（以上 5 项均属 B 的天气与着色器职责）、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（本轮同步更新 `sfx_synth.gd`、`main.gd`、`qa28.gd`）：
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（适配第二集暴风雪天气）

1. **大气降雪与地面体积雪解耦（`City012/snow20.gd`）**
   - 保持地面不稳定滑动体积雪（`sheet` / `snow_depth`）在开发期默认关闭（`volumetric_enabled = false`），同时让 64,000 粒子 3D 降雪场（`cloud[0]`）、横向吹雪帷幕（`cloud[1]`，扩容至 `320` 片）与千户/尤莉口中呼出的冷白哈气（`cloud[3..4]`）独立运行。
   - 新增阵风驱动速度（`wind_sp` + `gust_wave`）并向着色器透传 `blizzard`、`use_ground` 与履带车车头灯光锥参数（`lamp_pos` / `lamp_dir` / `lamp_on`）。
2. **高速斜劈暴风雪 + 车灯光锥散射（`City012/art/snow24.gdshader` + `City012/art/flakes20.gdshader`）**
   - `snow24.gdshader` 在暴风雪状态下按真实风向将雪花拉长为锐利的**斜劈风雪流**（`stretch 2.6–4.8×`），大幅增强近中景雪幕密度与湍流，并支持 `use_ground = 0` 下无地面高度图独立渲染。
   - `flakes20.gdshader` 在无地面体积雪时于视野周边动态生成横向翻涌的**吹雪风幕**（3.15× 水平拉伸），并在屋檐/发电所遮蔽下自动避让（`exposed`）。
   - 两套雪粒子着色器均加入**半履带车头灯温暖光锥散射**（还原第 02 集 `04:10 风雪中的车灯` 意境），在暴风雪中由 `main.gd` 自动微增车灯光强与照射距离（`9 → 13.5`、`38m → 48m`）。
3. **动态阵风白雾、屏幕边缘寒霜与呼啸风声（`City012/weather.gd` + `City012/art/print.gdshader` + `City012/sfx_synth.gd`）**
   - `weather.gd` 新增平滑 `blizzard`（`0..1`）与多频起伏阵风波 `gust_wave`，动态驱动浓雾起伏（`0.0155–0.026`）、冷灰蓝阴沉天光与光照压暗，并在 `print.gdshader` 叠加冷钢蓝去饱和色调与仅限画面极外缘的柔和流动寒霜薄晕（进入屋檐/发电所室内后迅速减弱，不遮挡中心视线）。
   - `sfx_synth.gd` 新增 `make_blizzard_wav()` 无缝 4.5s 循环程序化暴风雪风声（低频狂风底噪 + 铁管废墟空腔风啸，无刺耳白噪），仅在暴风雪时播放、随阵风起伏变调、有台词时自动闪避 `-4 dB`、进入发电所遮蔽后立刻闷声减弱 `-10.5 dB`。
4. **第二集快捷测试入口与 QA 校验（`City012/main.gd` + `City012/qa28.gd`）**
   - 游戏内随时按 **`Y`** 循环切换至「暴雪」，并在「快捷传送选点」新增 **`暴风雪演示：驶向发电所`** 一键直达第 72 地上发电所雪道入口（`(-196, 152.1, 1146)`，可直接体验开着车灯冲破暴风雪并驶入发电所避风的强烈反差）。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_VOL_SNOW_OFF true (sheet=false)`、`STORY_BLIZZARD true (bliz=0.72 c0=true c1=true sheet=false)`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | `snow24.gdshader`、`flakes20.gdshader`、`print.gdshader` **0 着色器/脚本报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 49 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮暴风雪天气：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ch1-polish-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`。
