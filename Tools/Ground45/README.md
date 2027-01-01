# 第一至三章地面与泵房

开发试玩包使用 City012/ground45.citybin 和 ground45.citydata。原始 passage.citybin、network.citydata 保持不变。交接时请同时带上两个 ground45 文件。

## 试玩

从「快捷传送选点」选择「雪下的阵地」，按 Shift + P 连续巡游，经过第 72 地上发电所后驶向倒楼。直接选「断崖与联络塔」会跳过泵房。想单看坡道时，用 F2 把车传送到 (-537, 155, 1050)，按 G 检查落点，朝 X 减小的方向行驶。

| 地段 | 设计 | 验收 |
|---|---|---|
| 隧道、桁桥与雪原 | 隧道内保留平整的设备检修地面，出桥后雪面过渡到原有城市地面 | 离开行车线时没有长直台阶。雪地碎片和机体残骸周围可以绕行 |
| 发电所与坝面 | 平整装卸场、供热干管、检修盖板 | 轻生存模式下从车辆走到西侧滤水间，能开箱和接水。供热管要从滤水间背后绕过 |
| 深沟东岸至倒楼 | 倾斜桥板连接跨沟泵房，屋面标高 161.38 米，两侧逐步回落到约 152 米 | 车辆能双向通过，车身、履带不碰断梁，离开泵房后仍沿既定巷口和沟岸路线前进 |

## 维护

在 LastLight_012 根目录运行，生成脚本需要 NumPy 和 SciPy。只改其他脚本时直接运行开发试玩即可。

```powershell
python -X utf8 Tools/Ground45/build.py
python -X utf8 Tools/testpack.py
python -X utf8 Tools/regression40.py
```

- build.py 用原地图单元 13 至 37 生成替换网格和碰撞。若基础地图重新导出导致断言失败，请核对单元编号和几何顺序。
- layout40.gd 将 bank 第 42 至 63 号采样点的高度同步到导航，并在读取旧记录点时调整原路线上的高度。ravine43.gd 负责衔接巷口。art/road.gdshader 的材质 9 控制积雪覆盖。
- 完整回归报告位于 Study/Regression40/full.md。新增 snow45、roof45、return45 三项加速驾驶检查。滤水间通行由 handoff 和 trek 覆盖。
- 实机截图入口在 City012/qa45.gd，打包后使用 --map-check --ground45。加 --drive45 会把每三帧一张的预览序列写入 Study/Ep45/Reel。以固定 60 帧运行，按 20 帧每秒合成。取景使用日光和分段镜头，不写入玩家的天气设置。

