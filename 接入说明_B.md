# AI B 改动与交接报告书（给 AI A / Codex）

- **交付轮次**：第 23 轮（全游戏 UI 统一手绘粉笔 / 千户野外手记风格重构：含字幕、顶部提示、瞄准 HUD、背包、标题/暂停/传送/相册/路线图菜单；零冲突 + 6 项 QA 与实机 GPU 全绿）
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
  - `v0.26.1-unified-chalk-ui-v1`：本轮全游戏手绘粉笔 / 手记 UI 统一风格重构版（当前最新）
- **双人边界说明**：
  - B 职责改动：`City012/art/horizon.gdshader`、`City012/art/chalk28.gdshader`、`City012/art/print.gdshader`、`City012/weather.gd`、`City012/horizon_pano.gd`、`City012/snow20.gd`、`City012/marks24.gd`、`City012/art/drift20.gdshader`
  - 跨边界 / 新增系统模块（本轮新增 `City012/ui_chalk28.gd`，重构 `main.gd`、`story28.gd`、`guide28.gd`、`rifle28.gd`、`bag28.gd`、`voyage.gd`、`rainsong.gd`、`city_plan.gd`、`qa28.gd`）：
    - 统一粉笔 UI 与引导：`City012/ui_chalk28.gd`（全游戏唯一手绘粉笔绘制与控件源）、`City012/guide28.gd`（去除重复绘制代码，统一调用 `ui_chalk28.gd`）
    - 剧情、标题特效、音频与背包：`City012/audio28.gd`、`City012/title_fx28.gd`、`City012/story28.gd`、`City012/story/ch01_starry.gd`、`City012/rifle28.gd`、`City012/sfx_synth.gd`、`City012/bag28.gd`、`City012/qa28.gd`、`City012/voices/ep01/*.wav`、`City012/bgm/*.wav`
    - 角色、车辆与主入口：`City012/companion21.gd`、`City012/walker18.gd`、`City012/rifle_ik.gd`、`City012/walk18.gd`、`City012/running_gear.gd`、`City012/kit17.gd`、`City012/riders.gd`、`City012/main.gd`、`City012/bearing19.gd`、`City012/voyage.gd`、`City012/rainsong.gd`、`City012/city_plan.gd`
    - 打包工具：`Tools/testpack.py`
  - **关键保护**：原版核心 `City012/control20.gd` 与 `City012/city.gd` 仍保持与 0.26.1 基线 **0 差异**（`city.atlas()` 通过 `main.gd` 的 `panel`/`button`/`txt` 与 `city_plan.gd` 自动继承手绘粉笔风格，无需修改 `city.gd`）。

---

## 1. 本轮核心改动

1. **抽取统一手绘粉笔 UI 核心模块（新增 `City012/ui_chalk28.gd`，精简 `City012/guide28.gd` -53 行）**
   - 统一封装手写体字体（楷体 / 仿宋 / 幼圆优先级）、4.5 FPS 粉笔笔触微抖（boil）、干笔粉粒、双圈手绘椭圆、出头手记框、柔和羽化炭灰底晕、手绘四角星等底层绘制原语。
   - 提供可复用动画控件：`ChalkBackdrop`（手记暗灰纸纹 + 淡格线 + 四角粉笔角标）、`ChalkPanel`（自动将细分割线转为手绘波浪粉笔划痕）、`ChalkButton`（悬停渐进下划线 + 粉笔星标 + 椭圆标签模式 + 过长文字自动缩字防裁切）、`ChalkSubtitle`、`ChalkToast`、`ChalkSkipPill`。
2. **字幕与过场提示全面切换手绘粉笔风（`City012/story28.gd`、`City012/voyage.gd`、`City012/rainsong.gd`）**
   - 彻底移除旧版黑灰长方形字幕黑框，改为**无硬边框羽化暗晕 + 中心向外渐绘的双粉笔装饰线 + 说话人双圈粉笔椭圆铭牌**（千户为冷霜白粉笔、尤莉为暖奶油金粉笔）+ 楷体粉笔手写字与渐现轻浮动画。
   - 同步替换 `voyage.gd`（保留 `caption` 只读属性兼容 `ride24.gd` 车上闲聊动作）与 `rainsong.gd`（《雨滴之歌》字幕），并将 `"Space 跳过镜头"` 升级为右下角手绘粉笔椭圆胶囊。
3. **枪械瞄准 HUD 与顶部提示重构（`City012/rifle28.gd`、`City012/main.gd`）**
   - `rifle28.gd` 移除生硬像素 `ColorRect` 准星，改为自定义手绘粉笔四向准星（移动/后坐扩散、套中罐子浮现暖金粉笔套环、命中闪现手绘斜叉 `×`）+ 右下角双圈粉笔弹药椭圆（含 5 枚可视化粉笔弹壳刻度与换弹进度笔触弧）。
   - `main.gd` 全局字体切换为手写粉笔体，`say()` 顶部提示升级为带渐绘下划线与双星标的 `ChalkToast`。
4. **全菜单、行囊背包与路线图统一为手记粉笔风（`City012/main.gd`、`City012/bag28.gd`、`City012/city_plan.gd`）**
   - 标题界面、暂停菜单、快捷传送、旅行相册、营地结局与 `Tab` 路线图全部通过 `main.gd` 的 `panel`/`button`/`txt` 自动切换为手绘粉笔手记风。
   - `bag28.gd` 升级为双线手记页框、手绘椭圆分类标签、双框选中高光与斜线粉笔排线进度条（`ChalkGauge`）；`city_plan.gd` 升级为手绘草图网格、粉笔星标升降塔与双圈目标点。

---

## 2. 自动化回归验证结果（全绿 0 报错）

| 测试项 | 关键断言 / 结果 |
| --- | --- |
| `--map-check --story28` | `STORY_TUNNEL true (sub_a=1.0)`、`STORY_STARRY true`、`STORY_BAG true`、`STORY_CHALK_ROUTE true`，**`STORY28 ERRORS 0`** |
| `--map-check --story28`（实机 OpenGL GPU） | 所有自定义 `_draw()` 粉笔控件与着色器 **0 脚本/着色器/绘制报错**（`GPU_ERR_COUNT=0`） |
| `.\开发试玩.cmd --check`（打包 + `WALK25`） | **`WALK25 ERRORS 0` / `CHECK OK`** |
| `--map-check --path --drop15` | **`QA15 ERRORS 0`** |
| `--map-check --path --feel20` | **`FEEL20 ERRORS 0`** |
| `--map-check --path --ride24` | `CHECK24 talk true`、`CHECK24 reply true`，**`RIDE24 ERRORS 0`** |
| `--map-check --path --climate27` | **`CLIMATE27 ERRORS 0`** |

> `python -X utf8 .\对比双方改动.py --only-b` 结果：`基线 464 个文件，差异 47 项，冲突 0 项`。

---

## 3. 回退步骤

- 仅回退本轮全游戏手绘粉笔 UI 重构：在 `AgentB\LastLight_012` 执行 `git reset --hard v0.26.1-ch1-dawn-skymeteors-v1` 并跑 `.\开发试玩.cmd --check`。
- 历史节点：`v0.26.1-pre-rigidbody`、`v0.26.1-rigidbody-v2`、`v0.26.1-horizon-v4`、`v0.26.1-yuuri-ai-v1`、`v0.26.1-clean-arch-v1`、`v0.26.1-ep01-voice-v1`、`v0.26.1-chalk-ui-v1`、`v0.26.1-ep01-canon-v1`、`v0.26.1-ep01-spacious-v1`、`v0.26.1-ost-starryfx-v1`、`v0.26.1-ch1-dawn-skymeteors-v1`、`v0.26.1-unified-chalk-ui-v1`。
