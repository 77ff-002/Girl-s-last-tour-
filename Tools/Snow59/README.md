# 固定积雪

正式试玩读取 City012/drifts59.citybin。地表几何在城市加载时建立，镜头飞行、天气切换和跨层不会重新生成雪块。人物与车辆沿原有碰撞面走，积雪只改变可见表面、压痕和脚步声。雪面压痕使用 marks24 的内存分页，离开并重新加载城市后清空。

## 取景依据

按 F 盘本地 2017 版原片抽帧，时间为该版本的近似播放位置。地点按现有路线对应，雪深为游戏美术取值。

| 集数及时间 | 放置区域 | 处理 |
|---|---|---|
| 01　10:37、11:40、12:22、14:28 | 桁桥外、靶场、飞机与战车残骸 | 路中薄雪，障碍背风侧堆积 |
| 02　03:18、04:10、04:39、13:28 | 暴雪道路、管道机房入口、仓库外 | 室内和水坝浅池不铺雪，沿用原天气触发 |
| 08　06:54、07:33、08:48 | 墓墙间的露天路段 | 局部露出混凝土，靠近井口收薄 |
| 11　18:55、20:10、20:55 | 板阵之后的高层雪原、潜艇舷侧与舱口 | 板阵区不加厚，避开黄梯与舱口 |
| 12　14:38、15:44、18:49 | 潜艇外雪地 | 延伸到相连的上层街区，保留舱内通道 |

## 修改与复测

- 修改覆盖范围、堆积、路中压实、门洞和风纹时，编辑 Tools/Snow59/build.py。原始采样在 Study/Snow59/*.raw。
- 碰撞或地形改变后，先运行下面的采样命令重新取得 0.5 米间距的高度和露天遮挡。采样参数在 City012/qa59.gd。重建后再打包。
- 跨层查询为 City012/drifts59.gd 的 depth_at，输入世界坐标的接地位置。积雪材质在 City012/art/drifts59.gdshader，接触与粒子在 City012/snow20.gd。
- 运行时按地点核对可查看 Study/Snow59/固定体积雪对比.html。回归测试和截图命令使用单独的测试存档。

```powershell
python -X utf8 Tools/testpack.py
$env:APPDATA="$PWD\Study\Snow59\profile"
Start-Process -FilePath "$PWD\CityTest\LastLight.exe" -ArgumentList "--headless --fixed-fps 60 --audio-driver Dummy -- --map-check --survey59" -Wait -WindowStyle Hidden
J:/ComfyUI/venv/Scripts/python.exe Tools/Snow59/build.py
python -X utf8 Tools/testpack.py
Start-Process -FilePath "$PWD\CityTest\LastLight.exe" -ArgumentList "--resolution 1360x768 --fixed-fps 60 --audio-driver Dummy --log-file $PWD\Study\Snow59\release.log -- --map-check --snow59" -Wait -WindowStyle Hidden
python -X utf8 Tools/regression40.py --changed
```

