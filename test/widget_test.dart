import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/main.dart';
import 'package:flutter_weather/services/open_meteo.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:flutter_weather/widgets/stage.dart';
import 'package:flutter_weather/widgets/time_strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<AppModel> open(
    WidgetTester tester, {
    bool offline = false,
    bool empty = false,
    Size size = const Size(402, 874),
    double textScale = 1,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final model = AppModel(
      prefs: await SharedPreferences.getInstance(),
      api: OpenMeteo(client: fakeWeb(fail: offline ? (_) => true : null)),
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

  testWidgets('the presenter rests between blinks', (tester) async {
    await open(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('says so when the weather cannot load', (tester) async {
    await open(tester, offline: true);
    expect(find.textContaining('No signal'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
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
