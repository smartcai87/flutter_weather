# Flutter Weather

A small, quiet weather app for anywhere in the world. No account, no ads, no
tracking.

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
| `lib/services/open_meteo.dart` | Forecast, air quality and city search |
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

- Nori uses the [Dafeiyu adaptation](tool/dafeiyu_preview/README.md).
  Credits go to 上善无形, ZipZipPipe, YunYueSama and xiaoweigen. Keep the
  [notice and licences](tool/dafeiyu_preview/NOTICE.txt) with the artwork and
  exports, including the CC BY-NC-SA 4.0 terms.
- Paige uses a vector adaptation of the supplied Claude character sheet.
  The [separate artwork notice](tool/paige_rive/NOTICE.txt) lists the character
  and Q-version references. Confirm app redistribution rights before release.
- Puff uses a vector adaptation of the supplied GPT white dragon character
  sheet, with snowflake ornaments. The [artwork notice](tool/puff_rive/NOTICE.txt)
  distinguishes ZipZipPipe's concept from the chibi illustration. The illustrator
  and app redistribution rights still need confirmation before release.

All three notices are available offline in English and Chinese under
Settings → About. The original licence documents are included unchanged.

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

Fallback weather and air quality data by [Open-Meteo.com](https://open-meteo.com/), under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Its free service is
for non-commercial use: adding ads or subscriptions needs a paid plan. City
names come from GeoNames, air quality from Copernicus. Icons are
[Weather Icons](https://erikflowers.github.io/weather-icons/) (SIL OFL 1.1).
