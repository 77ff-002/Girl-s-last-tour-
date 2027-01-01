# 层间晚照 · Last Light（《少女终末旅行》同人游戏）

> 基于 **Godot 4.8 (`gl_compatibility`)** 开发的《少女终末旅行》3D 分层大世界同人游戏。  
> 当前里程碑：`v0.26.1`（第一章《星空 / 战争》完整剧情与纯干人声配音 + 原版 OST、全套手绘粉笔 / 手记 UI、第二集暴风雪天气、水坝碰撞修复与清澈活鱼水体/管口喷涌水流）。

---

## 一、协作者 3 步快速上手

> 仓库内已包含全部代码、着色器、地图配置、第一章语音与原版 BGM；为保持 Git 克隆极速轻巧，体积较大的运行时底包（`LastLight.exe` + `Tools/base.pck`）放在本仓库的 **GitHub Releases** 中，首次克隆只需解压一次。

1. **克隆仓库**
   ```bash
   git clone https://github.com/77ff-002/Girl-s-last-tour-.git
   cd Girl-s-last-tour-
   ```
2. **解压基础运行底包（仅首次需要）**
   - 在本仓库右侧 **Releases** 下载 `LastLight_RuntimeBase_0.26.1.zip`（包含 `CityTest/LastLight.exe` 与 `Tools/base.pck`）。
   - 直接解压到仓库根目录，确认存在：
     - `CityTest/LastLight.exe`
     - `Tools/base.pck`
3. **打包并启动试玩**（需本机已安装 Python 3）
   - 直接双击根目录的 **`开发试玩.cmd`**，脚本会自动把 `City012/` 下最新源码、着色器与语音打包成 `CityTest/LastLight.pck` 并启动游戏。

---

## 二、常用操作按键

| 按键 | 功能 |
| --- | --- |
| `WASD` / `Shift` / `Ctrl` | 驾驶 / 步行移动 · 加速 · 刹车 |
| `E` | 上下车 / 扶正翻倒的半履带车 |
| `Space` | 步行跳跃 / 跳过过场镜头 |
| `F` | 场景交互（拾取补给、打开补给箱、尤莉取枪/放回枪、搭乘升降台等） |
| `Q` / 鼠标右键 / 左键 / `R` | 尤莉持枪瞄准 / 射击 / 换弹 |
| `I` | 开关地图行驶指引 |
| `Z` | 召唤手绘 3D 粉笔引路线（终点竖线直指下一个语音/互动触发点） |
| `N` | 打开行囊背包 |
| `Tab` | 打开手绘路线图 |
| `T` / `Y` | 切换时段（白昼/夕阳/月夜） / 天气（含第二集「暴雪」） |
| `L` / `G` | 开关车灯 / 开发者自由飞行 |
| `F3` / `F4` | 显示世界坐标 / 一键复制坐标报告到剪贴板 |
| `Esc` | 暂停菜单（含「快捷传送选点」与「暴风雪演示」） |

---

## 三、目录与核心模块架构

保持底层模块职责单一、零耦合，新增章节按插件接入：

- `City012/main.gd`：主入口、输入分发、车辆/步行物理循环与全局菜单
- `City012/story28.gd`：章节无关的剧情导演（语音同步字幕、运镜、触发器调度）
- `City012/story/ch01_starry.gd`：第一章《星空 / 战争》剧本与场景道具（后续第二章按 `story/ch02_bath.gd` 独立扩展）
- `City012/ui_chalk28.gd` + `City012/guide28.gd` + `City012/art/chalk28.gdshader`：全游戏统一手绘粉笔 / 手记 UI、世界互动气泡与 `Z` 键 3D 引路线
- `City012/audio28.gd` + `City012/sfx_synth.gd`：原版 OST 双轨淡入淡出（对话闪避）与程序化音效（枪械、暴风雪狂风、瀑布水流等）
- `City012/title_fx28.gd` + `City012/art/horizon.gdshader`：原版几何「星 空」字体、3D 天空幕布流星与拂晓闪白转白天过渡
- `City012/weather.gd` + `City012/snow20.gd` + `City012/art/{snow24,flakes20,print}.gdshader`：天气、第二集暴风雪与后处理（开发期默认关闭地面滑动体积雪，预留 `permanent_zones` 框选接口）
- `City012/dam_water28.gd` + `City012/art/water28.gdshader` + `City012/pilgrim.gd`：第 72 地上发电所水坝可行走碰撞、清澈浅池与游鱼、9 口巨型排水管与破管浴池喷涌水流
- `City012/rifle28.gd` + `City012/rifle_ik.gd` + `City012/bag28.gd`：三八式步枪射击手感、IK 与行囊背包
- `City012/running_gear.gd` + `City012/walk18.gd` + `City012/walker18.gd` + `City012/companion21.gd`：240Hz 6-DOF 刚体履带车物理与尤莉自主探索 AI
- **保护文件**：`City012/control20.gd` 与 `City012/city.gd` 保持与 `0.26.1` 基线一致，改动前请先和团队确认。

---

## 四、提交前自动化回归验证

在仓库根目录执行（PowerShell）：

```powershell
# 1. 打包并运行 21 组回归检查（CHECK OK，报告在 Study/Regression40/full.md）
.\开发试玩.cmd --check

# 2. 跑第一章剧情、粉笔引路、暴风雪、水坝碰撞与水体全套测试（STORY28 ERRORS 0）
$env:APPDATA = "$PWD\Tools\ManualProfile"
.\CityTest\LastLight.exe --headless --audio-driver Dummy --fixed-fps 60 --log-file "$env:APPDATA\story28.log" -- --map-check --story28
```

---

## 五、多人 Git 协作规范

1. 每次新功能或修复先从最新 `main` 切功能分支：
   ```bash
   git pull origin main
   git checkout -b feat/ep02-bath
   ```
2. 改完后跑通 `.\开发试玩.cmd --check` 与 `--story28`，确认 `0` 报错且 `.gitignore` 未误提交 `.pck` / `.exe` / `.log`。
3. 推送分支并在 GitHub 发起 Pull Request 合并进 `main`；重要里程碑打版本 Tag（如 `v0.26.1-ep02-v1`）。
