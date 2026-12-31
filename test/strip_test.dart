import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/main.dart';
import 'package:flutter_weather/services/weather_service.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/widgets/time_strip.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

void main() {
  Future<AppModel> open(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final model = AppModel(
      prefs: await SharedPreferences.getInstance(),
      api: WeatherService(native: FakeApple()),
      native: FakeNative(place: here),
      clock: parisNow,
    );
    model.add(paris);
    await tester.pumpWidget(
      WeatherApp(model: model, locale: const Locale('en')),
    );
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
    return model;
  }

  bool peeking(WidgetTester tester) =>
      tester.widget<TimeStrip>(find.byType(TimeStrip)).peek != null;

  Future<TestGesture> hold(WidgetTester tester) async {
    final g = await tester.startGesture(
      tester.getCenter(find.byType(TimeStrip)),
    );
    await g.moveBy(const Offset(40, 0));
    await g.moveBy(const Offset(40, 0));
    await tester.pump();
    expect(peeking(tester), isTrue);
    return g;
  }

  testWidgets('returns to now when the page changes under the finger', (
    tester,
  ) async {
    final model = await open(tester);
    final g = await hold(tester);
    // Location answers mid-drag and slots a new page in front.
    await model.locate();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await g.up();
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(peeking(tester), isFalse);
  });

  testWidgets('returns to now when the system takes the touch away', (
    tester,
  ) async {
    await open(tester);
    final g = await hold(tester);
    await g.cancel();
    await tester.pump(const Duration(seconds: 2));
    expect(peeking(tester), isFalse);
  });

  testWidgets('a finger the system forgot does not block the next one', (
    tester,
  ) async {
    await open(tester);
    await hold(tester); // Never lifted.
    final second = await tester.startGesture(
      tester.getCenter(find.byType(TimeStrip)),
      pointer: 9,
    );
    await second.moveBy(const Offset(50, 0));
    await second.up();
    await tester.pump(const Duration(seconds: 2));
    expect(peeking(tester), isFalse);
  });

  testWidgets('a touch that never ends is let go anyway', (tester) async {
    await open(tester);
    await hold(tester);
    await tester.pump(const Duration(seconds: 11));
    expect(peeking(tester), isFalse);
  });

  testWidgets('returns to now when the forecast reloads mid-drag', (
    tester,
  ) async {
    final model = await open(tester);
    final g = await hold(tester);
    await model.refresh(paris, force: true);
    await tester.pump();
    await g.up();
    await tester.pump(const Duration(seconds: 2));
    expect(peeking(tester), isFalse);
  });
}
