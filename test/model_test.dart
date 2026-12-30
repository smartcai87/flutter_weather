import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/services/open_meteo.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

Future<AppModel> model({
  http.Client? web,
  FakeNative? native,
  String? country,
}) async => AppModel(
  prefs: await SharedPreferences.getInstance(),
  api: OpenMeteo(client: web ?? fakeWeb()),
  native: native ?? FakeNative(),
  countryCode: country,
);

Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('units follow the country', () {
    Settings s(String c) => Settings.forCountry(c);
    expect((s('US').fahrenheit, s('US').wind), (true, WindUnit.mph));
    expect((s('GB').fahrenheit, s('GB').wind), (false, WindUnit.mph));
    expect((s('DE').fahrenheit, s('DE').wind), (false, WindUnit.kmh));
  });

  test('losing air quality does not lose the forecast', () async {
    final m = await model(
      web: fakeWeb(fail: (u) => u.host.startsWith('air-quality')),
    );
    m.add(paris);
    await settle();
    expect(m.forecastOf(paris), isNotNull);
    expect(m.forecastOf(paris)!.aqi, isNull);
    expect(m.hasFailed(paris), isFalse);
  });

  test('cities, settings and forecasts survive a restart offline', () async {
    final first = await model();
    first.add(paris);
    first.add(tokyo);
    first.updateSettings(first.settings.copyWith(fahrenheit: true));
    await settle();

    final second = await model(web: fakeWeb(fail: (_) => true));
    expect(second.places.map((p) => p.name), ['Paris', 'Tokyo']);
    expect(second.selected!.name, 'Tokyo');
    expect(second.settings.fahrenheit, isTrue);
    expect(second.forecastOf(paris), isNotNull);

    await second.refresh(paris, force: true);
    expect(second.hasFailed(paris), isTrue);
    expect(second.forecastOf(paris), isNotNull);
  });

  test('damaged storage starts clean instead of crashing', () async {
    SharedPreferences.setMockInitialValues({
      'places': '{oops',
      'settings': '[]',
    });
    expect((await model()).places, isEmpty);
  });

  test('sends a position no finer than about 1 km', () async {
    final log = <Uri>[];
    final m = await model(web: fakeWeb(log: log));
    m.add(paris);
    await settle();
    for (final uri in log) {
      expect(uri.queryParameters['latitude'], '48.85');
    }
  });

  test('location goes first and is never duplicated', () async {
    final m = await model(native: FakeNative(place: here));
    m.add(paris);
    await m.locate();
    await m.locate();
    expect(m.places.map((p) => p.name), ['Lyon', 'Paris']);
    expect(m.index, 0);
  });

  test('a refused permission is reported', () async {
    final m = await model();
    expect(m.locate, throwsA(isA<LocationException>()));
  });

  test('moving and removing keep the same city selected', () async {
    final m = await model(native: FakeNative(place: here));
    m.add(paris);
    m.add(tokyo);
    await m.locate();
    m.select(2);
    m.move(2, 1);
    expect((m.selected!.name, m.index), ('Tokyo', 1));
    m.remove(here);
    expect((m.selected!.name, m.index), ('Tokyo', 0));
    m.remove(tokyo);
    m.remove(paris);
    expect(m.selected, isNull);
  });

  test('widgets follow the first city', () async {
    final native = FakeNative();
    final m = await model(native: native);
    m.add(paris);
    m.add(tokyo);
    expect(native.synced.last!.name, 'Paris');
    m.move(1, 0);
    expect(native.synced.last!.name, 'Tokyo');
  });

  test('Chinese names find the big city, in the reader\'s script', () async {
    final m = AppModel(
      prefs: await SharedPreferences.getInstance(),
      api: OpenMeteo(client: fakeWeb()),
      native: FakeNative(),
      language: 'zh',
      simplifiedChinese: true,
    );
    final found = await m.search('东京');
    expect(found.map((p) => (p.name, p.country)), [('东京', '日本'), ('东京', '中国')]);
    expect((await m.search('Tokyo')).single.name, '东京');
  });

  test('search fails out loud only when nothing answered', () async {
    final down = await model(web: fakeWeb(fail: (_) => true));
    expect(() => down.search('x'), throwsA(isA<WeatherException>()));
    expect(() => down.search('东京'), throwsA(isA<WeatherException>()));
    final half = await model(
      web: fakeWeb(fail: (u) => u.queryParameters['name'] == '东京'),
    );
    expect((await half.search('东京')).single.country, '日本');
  });
}
