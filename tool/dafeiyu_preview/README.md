# 大肥鱼 · 海边天气台

[Rive 动画](dafeiyu.riv) · [角色与动画源码](dafeiyu.mjs) · [裙装绘制源码](dress.mjs) · [动画署名与改编声明](NOTICE.txt)

## Rive 样板

这份样板以用户提供的基础六视图上排中间的左前 45° 形象为参考，手绘矢量轮廓、渐变和高光。角色本身使用透明背景，海滩、天气字幕和按钮在网页预览层。没有品牌标志和视角文字。Flutter 主应用在欢迎页和天气页使用本动画。选择器头像、静态形象和 iOS 小组件图片由 [Flutter 导出工具](../export_presenters.dart) 从同一画板生成。

六视图原本是白色连体衣。裙装版另绘了蓝白女仆裙、荷叶边发箍、缎带和配套袖口。外裙、白围裙和衬裙分别绑定在腰部，跳起时裙摆展开，落地后依次回落。

修订版按原图调整了左右眼的透视、睫毛、刘海和待机嘴形。上下眼皮合拢时裁切虹膜，瞳孔与高光保持原有比例。两只手分别绘制，手腕在抬手时独立转动。黑色皮鞋沿用设定图的圆头、低跟造型，搭配白袜。

角色的左手在画面右侧。触发 `Poke` 时，左手五指随抬腕逐渐舒展，落地后放松。指尖、指缝阴影和轮廓共用一组位移，手腕始终藏在袖口下。画面左侧的右手保留原有动作，修整了食指外沿和拇指遮住的几处指尖。

画板 `Dafeiyu` 的尺寸为 540 × 540，运行时选择 `Weather` 状态机。待机层负责呼吸、眨眼、视线和头发，鲸尾单独循环，尾鳍与腹部条纹随同一组曲线摆动。其余动作可分别控制。

| 输入 | 类型 | 动作 |
| --- | --- | --- |
| `Talk` | Trigger | 2.4 秒的模拟播报口型，无音轨 |
| `Poke` | Trigger | 跳起、眯眼、伸手和甩尾，约 1.5 秒后复位 |
| `Rain` | Boolean | 默认关闭。开启时出现飘落的雨滴和发梢水珠 |
| `Sleepy` | Boolean | 开启时慢慢低头闭眼，关闭时睁眼 |
| `Wake` | Trigger | 夜间轻触后抬头、睁大眼睛，与关闭 `Sleepy` 和触发 `Talk` 配合使用 |

打开离线网页后，点击人物或“戳一戳”可触发互动。切换天气和播放口型时也能触发。页面中的天气是演示数据。左上角“署名与许可”内嵌作者信息、历次改动和完整许可，断网可读。

### 重新生成

在 Flutter Weather 根目录用 Node.js 运行。`dafeiyu.mjs` 调用 `dress.mjs` 绘制服装，导出供运行时加载的 `.riv`。导出器和预览页面与阿浪样板共用。

```sh
node tool/dafeiyu_preview/dafeiyu.mjs
preview_dir="$(mktemp -d)"
npm pack @rive-app/canvas-advanced@2.61.0 --pack-destination "$preview_dir"
tar -xzf "$preview_dir"/rive-app-canvas-advanced-2.61.0.tgz -C "$preview_dir"
node tool/nori_rive/pack.mjs "$preview_dir/package" "$preview_dir/dafeiyu.html" dafeiyu
echo "$preview_dir/dafeiyu.html"
```

如需生成带“对照原图”的版本，在上面打包命令的 `dafeiyu` 后面再加上本地 `base-six-views.png` 的路径。使用原始尺寸 1536 × 1024 的基础六视图。生成的 HTML 中会包含原图，地址末尾加 `#compare` 可直接查看与待机首帧的同尺寸对照。

可以在网页地址末尾加 `?movie=1` 隐藏界面并关闭自动播放。在浏览器控制台调用 `demo.talk()`、`demo.poke()` 或 `demo.weather(true)` 设置动作，再用 `demo.step(1/60)` 逐帧推进预览。

分发样板时请随附 [NOTICE.txt](NOTICE.txt)、[CC 协议](licenses/CC-BY-NC-SA-4.0.txt)、[YunYueSama 许可](licenses/YunYueSama/LICENSE)和[素材范围说明](licenses/YunYueSama/ASSET_LICENSE.md)。离线预览另含 [Rive Web 的 MIT 许可](../nori_rive/LICENSE-rive.txt)。

## 早期静态插画（白色基础造型）

[查看静态插画原图](weather.png) · [设定图来源](https://github.com/xiaoweigen/deepseek-dafeiyu-assets/blob/main/images/base-six-views.png) · [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/deed.zh-hans)

## 署名与来源

| 创作者 | 贡献 |
| --- | --- |
| [上善无形（上善）](https://space.bilibili.com/4456176) | 鲸鱼娘的原始角色设计 |
| [ZipZipPipe](https://www.pixiv.net/artworks/148186519) | 以鲸鱼娘为原型的 DeepSeek 女仆版二次设计 |
| [YunYueSama](https://github.com/YunYueSama/codex-deepseek-pet) | Q 版人物设定参考及其项目新增贡献，仓库地址为 <https://github.com/YunYueSama/codex-deepseek-pet> |
| [xiaoweigen](https://github.com/xiaoweigen/deepseek-dafeiyu-assets) | 结合前述设计和 Q 版参考图，用 AI 辅助改编并整理了基础造型六视图 |

本图取材于 xiaoweigen 的 [Q 版基础六视图](https://github.com/xiaoweigen/deepseek-dafeiyu-assets/blob/main/images/base-six-views.png)（`images/base-six-views.png`，1536 × 1024）。前序创作记录见[上游署名说明](https://github.com/xiaoweigen/deepseek-dafeiyu-assets/blob/main/NOTICE.md)和[角色设定页](https://github.com/xiaoweigen/deepseek-dafeiyu-assets/blob/main/characters/whale-girl/README.md)。

## 本次改编

Flutter Weather 参考左前 45° 视图制作了独立的 Rive 角色与动作。此前使用内置 imagegen 辅助重绘的静态插画增加了掌中的云、雨滴和海滩背景，详见[重绘提示词](prompt.txt)。静态插画未嵌入动画。

## 许可与声明

本目录的 `weather.png`、`dafeiyu.riv`、`dress.mjs` 和 `dafeiyu.mjs` 中可授权的美术及动画改编贡献按 [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/) 共享。仅限非商业用途。分享时请保留署名、来源、许可和历次修改记录，注明新的改动。公开分享再改编作品时按相同或兼容许可共享，不得额外限制接收者行使协议授予的权利。详见[完整许可](licenses/CC-BY-NC-SA-4.0.txt)及[中文法律文本](https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode.zh-hans)。

Copyright (c) 2026 YunYueSama。其可授权的项目贡献另受[大肥鱼项目署名许可 1.0](licenses/YunYueSama/LICENSE)约束。分发时请随附完整许可与版权声明，保留作者姓名和仓库地址。[素材范围说明](licenses/YunYueSama/ASSET_LICENSE.md)中的相对引用指向[原仓库对应版本](https://github.com/YunYueSama/codex-deepseek-pet/tree/7661c8b304c5400701f91da01b1a643a207331de)。

本样板为非官方同人创作。署名不表示原作者或 DeepSeek 认可或赞助本项目。原角色、设计和商标等权利归各自权利人所有，第三方素材按其适用许可使用。本说明涵盖本目录的插画、角色动画及导出的阿浪图片，未变更 Flutter 应用代码或其他角色的许可。
