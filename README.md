# Flutter Weather

Flutter Weather is a free, independently maintained weather app with open-source
code. It is a personal project with no profit motive, ads, in-app purchases,
accounts or tracking.

Flutter 天气是个人开发的免费天气应用，代码开源，项目不以盈利为目的。无广告、内购、账号或追踪。

[MIT code licence](LICENSE) · [角色素材与许可](#角色素材与许可) ·
[隐私政策](https://smartcai87.github.io/flutter_weather/privacy.html) ·
[Privacy policy](https://smartcai87.github.io/flutter_weather/privacy-en.html)

- **Someone tells you.** Three presenters read the forecast in their own
  words: Nori (阿浪) is slow and hungry, Paige (小笺) checks everything twice,
  Puff (云团) can't wait to go out. Tap the name plate to switch, poke them and
  they answer back, or turn them off and keep the words.
- **The desk is the day.** Drag along its front and the sentence, the light and
  the presenter all move to that hour. Tap a day to have it read out.
- **Answers, not only numbers.** Rain in the next three hours, today compared
  with yesterday, what to wear, and the best two hours to be outside.
- **Made for elsewhere.** Every city is shown on its own clock, with how far
  that is from yours. Units start from your region. Settings → Language
  lets you follow the system or choose English or Simplified Chinese.
  The choice also applies to the iOS widget. Saved cities keep their last
  name until a translation is available, and cache both names for offline use.
- **Widgets.** Home Screen (small, medium) and Lock Screen. They refresh by
  themselves and show the first city in your list.

iOS 17 or later. The Android project is from the 2019 version and has not been
updated or tested with this Flutter.

## Run it

Needs Flutter 3.50 or later and Xcode 27. There is no API key to set up.

```
flutter run
flutter test
```

To run on a device, open `ios/Runner.xcworkspace` once and let Xcode register
the App Group `group.com.cxjwin.FlutterWeather` for both the Runner and
WeatherWidget targets. Enable WeatherKit under both Capabilities and App
Services for each App ID, then renew the development profiles.

## Where things are

| Path | What |
| --- | --- |
| `lib/state/app_model.dart` | Everything the app remembers and does |
| `lib/services/weather_service.dart` | WeatherKit forecasts and Apple city lookup |
| `lib/utils/insights.dart` | Rain, clothes and time-outside rules |
| `lib/utils/script.dart`, `lib/l10n/*.arb` | What the presenters say |
| `lib/widgets/presenter_*.dart`, `stage.dart` | How they look and move |
| `lib/widgets/look.dart` | Everyone's colours, day and night |
| `ios/Runner/GlassBar.swift` | The two corner buttons, in native Liquid Glass |
| `ios/Runner/NativeBridge.swift` | Location, links, widget settings |
| `ios/WeatherWidget/` | The widgets |

## The presenters

Nori, Paige and Puff use Rive on the welcome and forecast screens.
Enabling Reduce Motion shows a still pose. All three have
scripted lines based on the same forecast rules. Nothing goes to an AI service.

See [Code and artwork licences](#code-and-artwork-licences) before reusing the
characters. Settings → About includes the MIT text, software licences
grouped by package and the three artwork notices. All are available offline.

After editing a drawing, regenerate its artboard with Node.js. The
native checks and image exporter use the host Rive library. On macOS run
the setup command once if needed.

```
node tool/dafeiyu_preview/dafeiyu.mjs
node tool/paige_rive/paige.mjs
node tool/puff_rive/puff.mjs
dart run rive_native:setup --platform macos
flutter test tool/presenter_test.dart
flutter test tool/export_presenters.dart
```

Widget lines live in `ios/WeatherWidget/Localizable.xcstrings`.

## Data

On iOS, the app and widget use [Apple Weather](https://weatherkit.apple.com/legal-attribution.html)
via native WeatherKit. The widget reuses a matching app forecast for 15 minutes,
then fetches its own. Minute forecasts depend on regional availability.

MapKit handles city search and Core Location localizes saved places. If regional
search has no results, a bundled index covers 418 time zone locations. The TSV
contains the zone ID, English and Chinese place and country names, and decimal
coordinates (public-domain IANA tzdb 2026f zone.tab and Foundation locale labels).
Only WeatherKit forecasts within their hourly coverage are used offline.

The city list uses filled Cupertino Icons matching the widget's SF Symbols.

## Code and artwork licences

The [MIT licence](LICENSE) covers original software the contributors have the
right to license, including the Flutter app, native iOS code, widget code,
tests and general-purpose tools. It permits commercial reuse of that code.
Keep the copyright and permission notices with copies or substantial portions.
Third-party software and data remain subject to their respective terms.

The code licence excludes artwork, app icons, trademarks and character designs.
This includes the drawings encoded in character-specific `.mjs` files, Rive
animations, portraits, stills and widget images. These unofficial fan adaptations
are independent of DeepSeek, Anthropic and OpenAI. Credit implies no endorsement.

- **[Nori · Dafeiyu](tool/dafeiyu_preview/NOTICE.en.txt)** draws on work by
  上善无形, ZipZipPipe, [YunYueSama](https://github.com/YunYueSama/codex-deepseek-pet)
  and [xiaoweigen](https://github.com/xiaoweigen/deepseek-dafeiyu-assets).
  The adaptation is shared under [CC BY-NC-SA 4.0](tool/dafeiyu_preview/licenses/CC-BY-NC-SA-4.0.txt).
  Use it only for noncommercial purposes, retain credits and notices, identify
  changes and share adaptations alike. Keep [YunYueSama’s licence](tool/dafeiyu_preview/licenses/YunYueSama/LICENSE)
  and [scope notes](tool/dafeiyu_preview/licenses/YunYueSama/ASSET_LICENSE.md).
  These terms grant no additional rights to underlying third-party designs.
- **[Paige · Claude](tool/paige_rive/NOTICE.en.txt)** is based on ZipZipPipe’s
  design and a chibi reference credited to 不愧是刘秀敏 (@BKSLXM). The invitation
  to make fan works does not specify app distribution or commercial rights.
- **[Puff · GPT](tool/puff_rive/NOTICE.en.txt)** follows ZipZipPipe’s character
  concept. The chibi illustrator is unidentified. Permission for adaptation,
  app distribution and commercial use remains unconfirmed.

Before distributing a build with these assets, verify the necessary rights or
replace the affected artwork. This project grants no separate permission to
reuse the Claude or GPT designs.

## 角色素材与许可

贡献者有权授权的原创代码采用 [MIT 许可](LICENSE)，包括 Flutter 主应用、iOS 原生代码、小组件代码、测试和通用工具。允许商用，复制或分发代码或其实质性部分时须保留版权和许可声明。第三方软件和数据各自遵循原有条款。

MIT 许可不涵盖美术、应用图标、商标或角色设计，包括角色绘制脚本中的矢量图形、Rive 动画、头像、静态图和小组件图片。三位播报员均为非官方同人改编，与 DeepSeek、Anthropic 和 OpenAI 无隶属或代言关系。

- **[阿浪 · 大肥鱼](tool/dafeiyu_preview/NOTICE.txt)** 参考了上善无形、ZipZipPipe、[YunYueSama](https://github.com/YunYueSama/codex-deepseek-pet) 和 [xiaoweigen](https://github.com/xiaoweigen/deepseek-dafeiyu-assets) 的作品。改编美术采用 [CC BY-NC-SA 4.0](tool/dafeiyu_preview/licenses/CC-BY-NC-SA-4.0.txt)，限非商业使用。请保留署名、来源及许可，注明修改，并以相同或兼容许可分享再改编作品。随附的 [YunYueSama 许可](tool/dafeiyu_preview/licenses/YunYueSama/LICENSE) 仅覆盖[其有权授权的部分](tool/dafeiyu_preview/licenses/YunYueSama/ASSET_LICENSE.md)，不扩大底层角色设计的授权范围。
- **[小笺 · Claude](tool/paige_rive/NOTICE.txt)** 的原始角色由 ZipZipPipe 设计，Q 版参考图署名不愧是刘秀敏（@BKSLXM）。原帖欢迎二创，未明确应用分发或商用范围。
- **[云团 · GPT](tool/puff_rive/NOTICE.txt)** 的角色原案来自 ZipZipPipe。Q 版参考图作者尚未确认，改编、应用分发及商用许可均待核实。

本项目未授予 Claude 和 GPT 角色的额外使用权。分发含这些素材的版本前，请核实所需授权或替换相关素材。应用内可在「设置 → 关于」离线查看 MIT 原文、按软件包归类的第三方许可，以及各角色的署名与许可。
