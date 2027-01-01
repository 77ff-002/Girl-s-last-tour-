# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 38 轮（完整可玩第三集剧情插件 `story/ch03_kanazawa.gd` 落地：接入 18 条纯干人声 `voices/ep03/ep03_01..18.wav` 与原片精校时间轴字幕、新增说话人 2「金泽」3D 空间定位、燃烟烟头互动、同步倒楼爆破与金泽入队、油气站加油与闲谈、联络塔 3 件机械零件收集修电梯、电梯半途 ~19.5° 倾斜故障+火花+48 张 3D 地图漫天散落+金泽惊慌扑栏、全严格原片冷阴白昼→金橙日落→幽蓝雾夜变化、二层 38 盏拱桥路灯逐排闪烁亮起+光晕、分享干粮、赠送「金泽的成影仪」入背包与沿灯桥步行告别离队；全套 30/30 回归 + 真机 GPU 零报错）
- **交付时间**：2026-12-28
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
  - `v0.26.1-ep02-blizzard-v1`：第 25 轮第二集暴风雪天气系统版
  - `v0.26.1-dam-walk-water-v1`：第 26 轮水坝空气墙/穿模修复 + 清澈水面、活鱼与管口喷涌水流版
  - `v0.26.1-water-wade-rainbow-v1`：第 27 轮水体焦散法线升级 + 踩水涟漪水花音效 + 语音触发淡淡彩虹版
  - `v0.26.1-ep02-v1`：第 28 轮第二集第一版完整可玩剧情与 12 条精选语音接入版
  - `v0.26.1-spatial-audio-v1`：第 29 轮 3D 方位音频系统、柔和脚步声、去重 BGM 与移除第一章结语版
  - `v0.26.1-studio-ost-v1`：第 30 轮 4 首末广健一郎原曲完整版 OGG 接入版
  - `v0.26.1-anime-ost-v1`：第 31 轮原片配乐节奏与单轨电影级顺序切歌重构版
  - `v0.26.1-ambient-dawn-v1`：第 32 轮真实风声环境底床、半履带摩托引擎/履带 3D 音效与 11.5s 拂晓超长淡出版
  - `v0.26.1-vivid-starry-v1`：第 33 轮水彩银河、四层闪烁星场、新月流云与自然流星实机精调版
  - `v0.26.1-sky-cam-engine-v1`：第 34 轮星空剪影遮挡与疏密调优、标题页静音、第三人称视角与原片摩托音效版
  - `v0.26.1-dam-surge-v1`：第 35 轮水坝落水点扁球穿帮修复与原片语音触发泄洪演出版
  - `v0.26.1-chapter-plugin-arch-v1`：本轮面向 12 章扩展的章节插件化与零硬编码底层解耦版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/dam_water28.gd`（本轮瀑布音效升级 3D 方位发声）、`City012/art/water28.gdshader`、`City012/art/waterbed28.gdshader`、`City012/art/splash28.gdshader`、`City012/art/rainbow28.gdshader`、`City012/art/spray26.gdshader`、`City012/snow20.gd`、`City012/weather.gd`、`City012/art/snow24.gdshader`、`City012/art/flakes20.gdshader`、`City012/art/print.gdshader`、`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/horizon_pano.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 音频、剧情与系统模块（本轮更新 `sfx_synth.gd`、`walk18.gd`、`main.gd`、`story28.gd`、`rifle28.gd`、`audio28.gd`、`story/ch02_bath.gd`、`dam_water28.gd`、`qa28.gd`）：
    - 水坝碰撞与几何修复：`City012/pilgrim.gd`、`City012/terrain.gd`、`City012/world.gd`
    - 统一手写体粉笔 UI 与引导：`City012/ui_chalk28.gd`、`City012/guide28.gd`
    - 多章节剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/story/ch02_bath.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/voices/ep02/*.wav`、`City012/bgm/*.ogg`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**。

---

## 1. 本轮核心改动（第 36 轮 · 面向 12 章节扩展的底层解耦重构，游戏表现 0 变更）

1. **新增统一章节插件契约 `City012/story/chapter_base.gd` + 迁移 `ch01_starry.gd` / `ch02_bath.gd`**
   - 定义标准章节生命周期与扩展接口：`chapter_id()`、`voice_dir()`、`get_beats()`、`get_interactions()`、`is_done()`、`collect_callouts()`、`handle_interact()`、`resolve_route_goal()`、`update_bgm()`、`save_state()` / `load_state()`、`on_progress_advance()`、`dispose()`。
   - `ch01_starry.gd` 与 `ch02_bath.gd` 全面继承 `chapter_base.gd`，各自独立管理自身粉笔引路目标、交互气泡、配乐点位、存档字段与清场逻辑；今后新增第 3–12 章只需新建单个 `story/chXX_*.gd` 并在 `story28.gd` 的 `CHAPTER_SCRIPTS` 追加一行即可接入，无需改动三大公共导演脚本。
2. **三大公共导演彻底章节无关化（`story28.gd` + `guide28.gd` + `audio28.gd`）**
   - `story/` 目录外硬编码的 EP01/EP02 剧情 ID 由 **32 处降至 0 处**；
   - `story28.gd` 改为按 `CHAPTER_SCRIPTS` 动态注册章节、自动合并叙事顺序表 `order` 与 `end_order_idx`、自动扫描各章 `voice_dir()`、多态分派交互/过场/存档/回收（保留 `chapter`/`ch02` 只读兼容别名，存档 JSON 结构与既有 QA 100% 兼容）；
   - `guide28.gd`（精简 61 行）与 `audio28.gd`（精简 95 行）剥离全部章节专属逻辑、坐标判断（`px > 515` / `px < -15`）及天气魔法数字（`preset == 5`），退化为纯净的粉笔引导渲染器与单轨电影级顺序 OST 播放引擎。
3. **单一服务入口 + 全子系统对称 `dispose()` 清理（`main.gd` + `walk18.gd` + `bag28.gd` + `rifle28.gd` + `dam_water28.gd` + `weather.gd`）**
   - 在 `main.gd` 新增统一服务查询 `dam_water()`，收拢跨文件散落的 `places[1].dam_water` 硬编码访问；
   - 为 `audio28`、`guide28`、`rifle28`、`bag28`、`dam_water28`、`weather` 与章节插件补齐对称 `dispose()` 回收钩子，并在 `main.unload_world()` 统一释放，防止多章节切换/反复进出地图产生音轨或引用残留。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| 静态解耦指标复审 | `story/` 外硬编码章节 ID **`32 → 0`**，循环 `preload` **`0`**，全子系统 `dispose()` 覆盖率 **`100%`** |
| `.\开发试玩.cmd --check`（全套 **28 项**回归） | `STORY28`、`AUDIT40`、`ROUTE38`、`DEV44`、`EP41`、`QA36`、`WALK25`、`CLIMATE27`、`snow45/tour46` 等全部 **0 报错 / `CHECK OK`** |
| `--map-check --story28`（无头 + 实机 OpenGL GPU） | **`GPU_ERR_COUNT=0` / `STORY28 ERRORS 0`**，双人冲突检查 **`冲突 0 项`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | **`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 71 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮完整原曲接入：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-spatial-audio-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`、`v0.26.1-ch1-polish-v1`、`v0.26.1-ep02-blizzard-v1`、`v0.26.1-dam-walk-water-v1`、`v0.26.1-water-wade-rainbow-v1`、`v0.26.1-ep02-v1`、`v0.26.1-spatial-audio-v1`。
