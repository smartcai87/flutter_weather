# 阿浪 · Rive 样板

这份早期独立样板沿用了 Flutter Weather 里阿浪的鲸鱼雨衣设定，重新绘制了角色和云朵。没有使用网上的角色图片或品牌标志。当前 App 和小组件使用[大肥鱼裙装版](../dafeiyu_preview/README.md)。三个播报员的 Rive 源文件共用本目录的 `vector.mjs`。小笺和云团还共用 `weather.mjs` 中的天气和播报动画。

## 动画

`nori.riv` 是供 Rive 运行时加载的透明矢量动画。画板为 `Nori`，尺寸为 640 × 640，状态机名为 `Weather`。眨眼、视线、呼吸和摆尾自动循环，其他动作可同时触发。

| 输入 | 类型 | 效果 |
| --- | --- | --- |
| `Talk` | Trigger | 播放约 2.4 秒的模拟口型，无音轨 |
| `Poke` | Trigger | 跳起、眯眼、举起云朵，约 1.5 秒后复位 |
| `Rain` | Boolean | 默认为晴天，开启后出现雨滴和水珠，云朵旁的星星消失 |

海边背景和控件由预览页绘制，字幕为演示文案，未接入实时天气数据。点击角色也可以触发 `Poke`。

## 生成与预览

在项目根目录用 Node.js 运行。角色和关键帧源文件为 [nori.mjs](nori.mjs)，[vector.mjs](vector.mjs) 负责写入 Rive 二进制文件。修改后重新执行下面的命令即可，无需 Rive 编辑器工程或 Flutter 依赖。

```sh
node tool/nori_rive/nori.mjs
```

要生成可离线打开的单文件预览，先下载一次 Rive 网页运行时。以下命令会将运行时和 HTML 保存在临时目录中。

```sh
preview_dir="$(mktemp -d)"
npm pack @rive-app/canvas-advanced@2.61.0 --pack-destination "$preview_dir"
tar -xzf "$preview_dir"/rive-app-canvas-advanced-2.61.0.tgz -C "$preview_dir"
node tool/nori_rive/pack.mjs "$preview_dir/package" "$preview_dir/nori.html"
echo "$preview_dir/nori.html"
```

用浏览器打开输出的 `nori.html`。可在断网后测试切换天气、播报时点击角色，以及暂停和恢复动画。预览文件内嵌 Rive Web 运行时及其 [MIT 许可](LICENSE-rive.txt)。

在页面地址末尾加上 `?movie=1` 可隐藏界面并暂停自动走帧，方便录制。在这个模式下，`demo.weather(true)` 切换到小雨，`demo.talk()` 和 `demo.poke()` 触发动作，`demo.step(1/60)` 将状态机和场景一起推进一帧。
