# 全图路线第二批

延续 Ground45 的前三章地面。原地图的 40 组路径继续共用同一套索引、站点与平面路线。此批从联络塔上站一直处理到观景台，包括各站的停车支路。地形以外的剧情触发顺序、对白、天气开关和操作键位沿用原版。

## 交接与重建

开发包直接使用 City012/ground46.citybin 和 City012/ground46.citydata。地图再烘焙需要 Tools/route.py、Tools/legacy.citydata、City012 下的 network.citydata、passage.citybin、ironwork.citybin、Tools/Ground46 下的脚本和四个 slab*.mask。运行环境需要 NumPy 与 SciPy。

```powershell
python -X utf8 Tools/Ground46/build.py
python -X utf8 Tools/Ground46/check.py
python -X utf8 Tools/testpack.py
python -X utf8 Tools/regression40.py
```

楼板轮廓来自 Tools/atlas.py 输出的地面占用图。更换城市楼板时，先更新 Study/floor*.npy，再给 build.py 加 --survey。修改 Sculta 管件或重新导出 ironwork.citybin 后应一起重烘焙本批，管件的偏移按装配批次与实例编号存放。原始 passage.citybin 重新分批后要核对 first 的单元索引和 runs 的站点区间，导出时会校验顶点与路径是否对应。

## 路段处理

| 路径编号 | 地区 | 处理 |
|---|---|---|
| 0–6 | 机房、发电所、倒楼 | 保留 Ground45、Ravine43 和倒楼触发结构 |
| 7–11 | 拱桥、背街、寺前、住宅夹道 | 拱桥补承重桁架，背街保留水平方向的巷口分支，临空段补支架和承台，巷内铺到楼基 |
| 12–15 | 积水大道、立柱原野、机场支路 | 路面局部下沉 1.16 米，沿边布排水沟。原野抬升 2.26 米，接回平整的场坪 |
| 16–20 | 输送管、圆形干道、筒仓、墓墙 | 跨沟段缓升 6.4 米，设备随坡。厂区留装卸空间，墓墙前留平地 |
| 21–26 | 螺旋井、水路、车站 | 井壁加托架。水道与月台补格栅，旧轨边露出部分枕木和道岔 |
| 27–33 | 铁路后巷、暗道、层间夕阳、环形遗迹、齿轮街、板阵 | 暗道地面接到墙脚。保留原有机房坡度、升降台运动范围及原有的夕阳街，出口补检修件。板下按固定位置做小片积雪 |
| 34–39 | 网架斜桥、雪原、雪街、上层运道、风口 | 高处补钢梁和边板。雪面起伏最高 3.85 米，雪街跨沟段经过机房屋顶，爬升 4.65 米。观景台保留水平的起降面 |

## 验证

- 开发试玩.cmd 启动隔离存档。选择「背街里的小像」「立柱之间」「齿轮与白色板阵」「雪原潜艇」可以分段检查。Shift + P 为连续巡游。
- City012/qa46.gd 在 --map-check --ground46 下拍摄同位置的实机图。追加 --drive46 按固定 60 帧模拟，每三帧保存一张，预览按 20 帧每秒合成到 Study/Ep46。
- Tools/regression40.py 增加全程 14 站巡游和顶层至寺院反向驾驶。全路网扫查另外检查各站和支路，不覆盖所有可离开路线的自由探索区域。
- check.py 沿新建的连续地面检查中心和左右各 2.5 米、4 米处的网格覆盖，侧向高差包括坡面横倾。该检查不包含桥面、障碍物和临空段的碰撞，实车验证见完整回归报告。
- 单独修改某处时可查看 City012/layout40.gd 的 regrade_checkpoint 和 City012/works16.gd 的装配修正。地面材质编号 10 的三个通道分别控制风积雪、积水和煤灰。

