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
  that is from yours. Units start from your region. English and Chinese.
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
WeatherWidget targets.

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

All three are original and drawn in code: `presenter_art.dart` has the moods and
what they share (face, eyes, scarf, umbrella), and each has a file of their own.
Their lines are written in advance:
the facts come from the same rules whoever is speaking, and nothing is sent to
an AI service. After changing a drawing, export the widget's pictures again:

```
flutter test tool/export_presenters.dart
```

Widget lines live in `ios/WeatherWidget/Localizable.xcstrings`.

## Data

Weather data by [Open-Meteo.com](https://open-meteo.com/), under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Its free service is
for non-commercial use: adding ads or subscriptions needs a paid plan. City
names come from GeoNames, air quality from Copernicus. Icons are
[Weather Icons](https://erikflowers.github.io/weather-icons/) (SIL OFL 1.1).
