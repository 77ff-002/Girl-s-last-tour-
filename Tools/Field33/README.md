# 第一章 · 雪原补给线

基于 B 的 0e5ba2b。游戏读取 City012/field33.citybin，已在 .gitignore 单独放行。由 City012/works16.gd 在城市初始化时一次加载。9 种 Sculta 实体原型共 84 件，4 种固定雪堆网格共 298 处，另有按现有飞机表面提取的覆雪层。新模型有 108 个简化碰撞体，积雪为视觉网格，沿用原始地面碰撞。旧动态雪系统仍关闭。

## 取景与布置依据

本机 F 盘第 1 话，含片头版。以下是抽帧附近的观察时刻。世界坐标与堆积轮廓为适配游戏路线的设计，原片没有给出地理坐标。

- 09:34 至 10:30 左右，出口桥梁和断裂钢构，留出观星上方视线。
- 12:22 至 15:10 左右，露天战场、断架和积雪，补给场与射击点周边堆雪。油罐、缆盘和卸货架用于解释游戏中的补给来源。
- 17:58 至 18:26 左右，螺旋桨及覆雪机翼。保留既有飞机和箱子，增加脱落发动机及翼面覆雪。
- 后段开阔雪地保持低矮轮廓。沿路雪带由 network.citydata 中 snow 路段的固定采样点烘焙，没有按车或镜头位置刷新。

## 维护

在 B 工程根目录运行 PowerShell：

    & F:/GameDev/Python/glt-env/Scripts/python.exe -X utf8 Tools/Field33/build.py
    python -X utf8 Tools/testpack.py

build.py 是制作源，design.py 和 mesh16.py 复用既有 Works16 的 Sculta 建模与网格转换逻辑。脚本会重写同目录的 .sculta 和 .glb 以及 field33.citybin。使用 Sculta CLI、NumPy、SciPy。静态积雪坐标在 yard、snow 及 route 代码段，路网改变后需要复查固定索引。不要用旧 Tools/pack.py 出包。

试玩用根目录的开发试玩.cmd。无头测试用 --map-check --story28，实机对照用 --map-check --story28 --fieldviews，追加 --bare 可关闭这批模型和雪堆。实机截图在 Preview/field_new*.png，旧图 field_old*.png。测试时 APPDATA 指向 Tools/ManualProfile。原图为开发用抽帧，仅本地保留。

剧情、气候、步行回归结果均为 0。--auto15 --to 1 --direct --hz 60 能抵达发电所，抵达瞬间速度约 0.221 m/s，未过低于 0.03 m/s 的断言。全图默认 20 Hz 的 --auto15 在 (-842.6,164.9,966) 中断。两项在 --bare 模式下可同样复现，未改自动驾驶逻辑。
