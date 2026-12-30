import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/main.dart';
import 'package:flutter_weather/services/open_meteo.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:flutter_weather/widgets/presenter_rive.dart';
import 'package:flutter_weather/widgets/stage.dart';
import 'package:flutter_weather/widgets/time_strip.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppModel> open(
    WidgetTester tester, {
    http.Client? web,
    bool empty = false,
    Size size = const Size(402, 874),
    double textScale = 1,
    Locale? locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final model = AppModel(
      prefs: await SharedPreferences.getInstance(),
      api: OpenMeteo(client: web ?? fakeWeb()),
      native: FakeNative(),
      clock: parisNow,
    );
    if (!empty) model.add(paris);
    await tester.pumpWidget(WeatherApp(model: model, locale: locale));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    return model;
  }

  testWidgets('first launch offers location or search', (tester) async {
    await open(tester, empty: true);
    expect(find.text('Use my location'), findsOneWidget);
    await tester.tap(find.text('Use my location'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Location is off'), findsOneWidget);
  });

  testWidgets('reduced motion keeps the new portraits, stills and replies', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    final model = await open(tester, empty: true, locale: const Locale('zh'));
    Finder asset(String name) => find.image(AssetImage(name));
    expect(asset('assets/dafeiyu_face.png'), findsOneWidget);
    expect(asset('assets/paige_face.png'), findsOneWidget);
    expect(asset('assets/puff_face.png'), findsOneWidget);
    expect(asset('assets/dafeiyu.png'), findsOneWidget);
    await tester.tap(find.text('小笺'));
    await tester.pumpAndSettle();
    expect(model.settings.presenter, Presenter.paige);
    expect(asset('assets/dafeiyu.png'), findsNothing);
    expect(asset('assets/paige.png'), findsOneWidget);
    expect(find.byType(RivePresenter), findsNothing);
    await tester.tap(asset('assets/paige.png'));
    await tester.pump();
    await tester.tap(asset('assets/paige.png'));
    await tester.pump();
    expect(find.text('发带歪了……请稍等。'), findsOneWidget);
    await tester.tap(find.text('云团'));
    await tester.pumpAndSettle();
    expect(asset('assets/paige.png'), findsNothing);
    expect(find.text('发带歪了……请稍等。'), findsNothing);
    expect(asset('assets/puff.png'), findsOneWidget);
    expect(find.byType(RivePresenter), findsNothing);
    await tester.tap(asset('assets/puff.png'));
    await tester.pump();
    expect(find.text('哇！吓我一跳！'), findsOneWidget);
  });

  testWidgets('language is selectable before choosing a city', (tester) async {
    final model = await open(tester, empty: true, size: const Size(320, 568));
    await tester.tap(find.bySemanticsLabel('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文'));
    await tester.pumpAndSettle();
    expect(find.text('语言'), findsOneWidget);
    expect(find.text('播报员'), findsOneWidget);
    await tester.tap(find.text('云团').hitTestable());
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('完成').last);
    await tester.pumpAndSettle();
    expect(find.text('嗨，我是云团！今天去哪里？'), findsOneWidget);
    expect(find.text('搜索城市'), findsOneWidget);
    expect(model.settings.language, AppLanguage.zh);
    await tester.tap(find.bySemanticsLabel('设置').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Done').last);
    await tester.pumpAndSettle();
    expect(
      find.text('Hey, I’m Puff! Where are we going today?'),
      findsOneWidget,
    );
    expect(model.settings.presenter, Presenter.puff);
  });

  testWidgets('the forecast follows system languages until overridden', (
    tester,
  ) async {
    final device = tester.platformDispatcher;
    device.localesTestValue = const [Locale('fr'), Locale('zh', 'CN')];
    final model = await open(tester, locale: null);
    expect(find.text('播报员 阿浪'), findsOneWidget);
    expect(model.language, 'zh');
    device.localesTestValue = const [Locale('fr')];
    await tester.pumpAndSettle();
    expect(find.text('Presented by Nori'), findsOneWidget);
    expect(model.language, 'en');
    await tester.tap(find.bySemanticsLabel('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    device.localesTestValue = const [Locale('zh')];
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    await tester.tap(find.text('Use system'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
    expect(model.settings.language, AppLanguage.system);
    await tester.tap(find.bySemanticsLabel('完成').last);
    await tester.pumpAndSettle();
    expect(find.text('播报员 阿浪'), findsOneWidget);
    expect(find.bySemanticsLabel('城市'), findsWidgets);
  });

  for (final (language, title, path, credit) in [
    (
      'en',
      'GPT artwork and credits',
      'tool/puff_rive',
      'GPT dragon girl · Puff',
    ),
    ('en', 'Claude artwork and credits', 'tool/paige_rive', 'Claude · Paige'),
    (
      'en',
      'Dafeiyu artwork and licences',
      'tool/dafeiyu_preview',
      'Dafeiyu · Seaside Weather Desk',
    ),
    ('zh', 'GPT 娘 · 署名与说明', 'tool/puff_rive', 'GPT 娘 · 云团'),
    ('zh', 'Claude 娘 · 署名与说明', 'tool/paige_rive', 'Claude 娘 · 小笺'),
    ('zh', '大肥鱼 · 署名与许可', 'tool/dafeiyu_preview', '大肥鱼 · 海边天气台'),
  ]) {
    testWidgets('$title opens the correct bundled notice', (tester) async {
      // A previous language's asset futures belong to a different fake clock.
      rootBundle.clear();
      await open(tester, size: const Size(430, 1120), locale: Locale(language));
      await tester.tap(
        find.bySemanticsLabel(language == 'zh' ? '设置' : 'Settings').last,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(title));
      await tester.tap(find.text(title));
      // Asset reads leave the fake clock. Await the same cached futures as
      // the sheet before advancing the route transition.
      final notice = await tester.runAsync(() async {
        if (path == 'tool/dafeiyu_preview') {
          await rootBundle.loadString('$path/licenses/YunYueSama/LICENSE');
          await rootBundle.loadString(
            '$path/licenses/YunYueSama/ASSET_LICENSE.md',
          );
          await rootBundle.loadString('$path/licenses/CC-BY-NC-SA-4.0.txt');
        }
        final zh = await rootBundle.loadString('$path/NOTICE.txt');
        final en = await rootBundle.loadString('$path/NOTICE.en.txt');
        return language == 'zh' ? zh : en;
      });
      expect(notice, contains(credit));
      expect(notice, contains('ZipZipPipe'));
      await tester.pumpAndSettle();
      expect(find.text(notice!.trim()), findsOneWidget);
    });
  }

  testWidgets('shows the forecast and its credit', (tester) async {
    await open(tester);
    expect(find.text('Paris'), findsOneWidget);
    expect(find.text('Presented by Nori'), findsOneWidget);
    expect(find.textContaining(' now, '), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Weather data by Open-Meteo.com'),
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
  });

  testWidgets('dragging the strip looks ahead, letting go returns', (
    tester,
  ) async {
    await open(tester);
    final insight = find.byType(AnimatedOpacity).first;
    double shown() => tester.widget<AnimatedOpacity>(insight).opacity;
    expect(shown(), 1);

    final strip = find.byType(TimeStrip);
    final drag = await tester.startGesture(tester.getCenter(strip));
    await drag.moveBy(const Offset(60, 0));
    await drag.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(shown(), 0);

    await drag.up();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(shown(), 1);
  });

  testWidgets('the name plate calls the next presenter, who stays', (
    tester,
  ) async {
    final model = await open(tester);
    Presenter shown() => tester.widget<Stage>(find.byType(Stage)).presenter;
    String said() => tester.widget<Stage>(find.byType(Stage)).line;
    expect(shown(), Presenter.nori);
    final first = said();

    await tester.tap(find.text('Presented by Nori'));
    await tester.pump(const Duration(seconds: 1));
    expect(shown(), Presenter.paige);
    expect(find.text('Presented by Paige'), findsOneWidget);
    expect(said(), isNot(first));

    await tester.tap(find.text('Presented by Paige'));
    await tester.pump(const Duration(seconds: 1));
    expect(shown(), Presenter.puff);

    final reopened = AppModel(
      prefs: await SharedPreferences.getInstance(),
      api: OpenMeteo(client: fakeWeb()),
      native: FakeNative(),
      clock: parisNow,
    );
    expect(reopened.settings.presenter, Presenter.puff);
    expect(model.settings.presenter, Presenter.puff);
  });

  testWidgets('a poked presenter answers, then goes on with the weather', (
    tester,
  ) async {
    await open(tester);
    Stage stage() => tester.widget<Stage>(find.byType(Stage));
    final weather = stage().line;
    final place = tester.getRect(find.byType(Stage));

    // The wall is not the presenter.
    await tester.tapAt(place.topLeft + const Offset(8, 8));
    await tester.pump();
    expect(stage().poke, isNull);

    await tester.tap(find.byType(Stage));
    await tester.pump();
    final first = stage().line;
    expect(first, 'Ow… I nearly dropped my snack.');
    expect(find.text(first), findsOneWidget);
    expect(stage().poke, isNotNull);
    expect(stage().presenter, Presenter.nori);
    // The numbers stay up, and nothing moves.
    expect(find.textContaining(' now, '), findsOneWidget);
    expect(tester.getRect(find.byType(Stage)), place);

    await tester.tap(find.byType(Stage));
    await tester.pump();
    expect(stage().line, isNot(anyOf(first, weather)));

    await tester.pump(Poke.lasts);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(stage().line, weather);
    expect(stage().poke, isNull);

    // The next one has nothing to complain about.
    await tester.tap(find.byType(Stage));
    await tester.pump();
    await tester.tap(find.text('Presented by Nori'));
    await tester.pump(const Duration(seconds: 1));
    expect(stage().presenter, Presenter.paige);
    expect(stage().poke, isNull);
    await tester.tap(find.byType(Stage));
    await tester.pump();
    expect(stage().line, 'Please don’t poke the observer.');
  });

  testWidgets('works with words only', (tester) async {
    final model = await open(tester);
    model.updateSettings(model.settings.copyWith(presenter: Presenter.none));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Presented by'), findsNothing);
    expect(find.text('Next 24 hours'), findsOneWidget);
    expect(find.textContaining(' now, '), findsOneWidget);
  });

  testWidgets('a later day is read out, then today again', (tester) async {
    final model = await open(tester);
    final f = model.forecastOf(paris)!;
    final day = f.daysFrom(parisNow())[2];
    Stage stage() => tester.widget<Stage>(find.byType(Stage));
    final today = stage().line;
    final row = find.byWidgetPredicate(
      (w) =>
          w is Text && w.data == '${day.low.round()}° to ${day.high.round()}°',
    );
    await Scrollable.ensureVisible(tester.element(row.last), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(row.last);
    // Not "settle": it rains that day, and rain never does.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(stage().line, isNot(today));
    expect(stage().line, contains('${day.high.round()}°'));

    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(stage().line, today);
  });

  testWidgets('the presenter is there after the phone is turned', (
    tester,
  ) async {
    final model = await open(tester);
    model.add(tokyo);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    void visible() {
      final stage = find.byType(Stage).hitTestable();
      expect(stage, findsOneWidget);
      final opacity = tester.widget<Opacity>(
        find.ancestor(of: stage, matching: find.byType(Opacity)).first,
      );
      expect(opacity.opacity, 1);
      final box = tester.getRect(stage);
      expect(box.height, greaterThanOrEqualTo(150));
      expect(box.right, lessThanOrEqualTo(tester.view.physicalSize.width / 3));
    }

    visible();
    tester.view.physicalSize = const Size(874, 402) * 3;
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    visible();
  });

  testWidgets('settings picks the presenter', (tester) async {
    final model = await open(tester);
    await tester.tap(find.bySemanticsLabel('Settings').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Puff'));
    await tester.pumpAndSettle();
    expect(model.settings.presenter, Presenter.puff);
    await tester.tap(find.text('Words only'));
    await tester.pumpAndSettle();
    expect(model.settings.presenter, Presenter.none);
  });

  testWidgets('Puff stays still when Rive is unavailable', (tester) async {
    final model = await open(tester);
    model.updateSettings(model.settings.copyWith(presenter: Presenter.puff));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.image(const AssetImage('assets/puff.png')), findsOneWidget);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('says so when the weather cannot load', (tester) async {
    await open(tester, web: fakeWeb(fail: (_) => true));
    expect(find.textContaining('No signal'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('a non-JSON forecast offers a working retry', (tester) async {
    var broken = true;
    final web = fakeWeb();
    final model = await open(
      tester,
      web: MockClient((request) async {
        if (broken) return http.Response('<html/>', 200);
        return web.get(request.url);
      }),
    );
    expect(model.hasFailed(paris), isTrue);
    expect(model.isLoading(paris), isFalse);
    expect(find.text('Try again'), findsOneWidget);

    broken = false;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(model.hasFailed(paris), isFalse);
    expect(find.textContaining(' now, '), findsOneWidget);
  });

  testWidgets('changing to Fahrenheit changes the numbers', (tester) async {
    final model = await open(tester);
    final celsius = model.forecastOf(paris)!.now(parisNow()).temp;
    expect(find.textContaining('${celsius.round()}° now'), findsOneWidget);
    model.updateSettings(model.settings.copyWith(fahrenheit: true));
    await tester.pump();
    expect(
      find.textContaining('${(celsius * 9 / 5 + 32).round()}° now'),
      findsOneWidget,
    );
  });

  testWidgets('searches and adds a city', (tester) async {
    final model = await open(tester, empty: true);
    await tester.tap(find.text('Search for a city'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(CupertinoSearchTextField), 'par');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Île-de-France, France'));
    await tester.pumpAndSettle();
    expect(model.places.single.name, 'Paris');
  });

  testWidgets(
    'a non-JSON city search stops loading and allows another search',
    (tester) async {
      final web = fakeWeb();
      await open(
        tester,
        empty: true,
        web: MockClient((request) async {
          if (request.url.queryParameters['name'] == 'par') {
            return http.Response('<html/>', 200);
          }
          return web.get(request.url);
        }),
      );
      await tester.tap(find.text('Search for a city'));
      await tester.pumpAndSettle();
      final search = find.byType(CupertinoSearchTextField);
      await tester.enterText(search, 'par');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.textContaining('Search needs a connection'), findsOneWidget);
      expect(find.byType(CupertinoActivityIndicator), findsNothing);

      await tester.enterText(search, 'Paris');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Île-de-France, France'), findsOneWidget);
    },
  );

  testWidgets('searches a word the input method leaves as typed', (
    tester,
  ) async {
    await open(tester, empty: true);
    await tester.tap(find.text('Search for a city'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(CupertinoSearchTextField));
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'Paris',
        composing: TextRange(start: 0, end: 5),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Île-de-France, France'), findsNothing);
    // Return: the same letters, no longer underlined.
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(text: 'Paris'),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Île-de-France, France'), findsOneWidget);
  });

  testWidgets('waits for the input method before searching', (tester) async {
    await open(tester, empty: true);
    await tester.tap(find.text('Search for a city'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byType(CupertinoSearchTextField));
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'dong jing',
        composing: TextRange(start: 0, end: 9),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Île-de-France, France'), findsNothing);
    tester.testTextInput.updateEditingValue(const TextEditingValue(text: '东京'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('日本'), findsOneWidget);
  });

  for (final (name, size, scale, locale) in [
    ('a small phone', const Size(320, 568), 1.0, const Locale('en')),
    ('very large text', const Size(402, 874), 2.0, const Locale('en')),
    ('landscape', const Size(874, 402), 1.0, const Locale('en')),
    ('an unfolded screen', const Size(840, 900), 1.0, const Locale('zh')),
    ('Chinese', const Size(402, 874), 1.3, const Locale('zh')),
  ]) {
    testWidgets('nothing overflows on $name', (tester) async {
      await open(tester, size: size, textScale: scale, locale: locale);
      for (var i = 0; i < 6; i++) {
        await tester.drag(
          find.byType(CustomScrollView).first,
          const Offset(0, -300),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('the welcome fits on $name', (tester) async {
      await open(
        tester,
        size: size,
        textScale: scale,
        locale: locale,
        empty: true,
      );
      expect(tester.takeException(), isNull);
    });
  }
}
