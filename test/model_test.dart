import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/models/place.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/services/open_meteo.dart';
import 'package:flutter_weather/state/app_model.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

const hereInParis = Place(
  id: Place.hereId,
  name: 'Paris',
  lat: 48.85,
  lon: 2.35,
);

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

  test('moving offline drops old weather across restarts', () async {
    final native = FakeNative(place: hereInParis);
    var offline = false;
    final web = fakeWeb(fail: (_) => offline);
    final m = await model(native: native, web: web);
    await m.locate();
    expect(m.forecastOf(hereInParis), isNotNull);

    offline = true;
    native.place = here;
    await m.resume();
    expect(m.selected!.name, here.name);
    expect(m.hasFailed(here), isTrue);
    expect(m.forecastOf(here), isNull);

    final reopened = await model(native: native, web: web);
    expect(reopened.selected!.name, here.name);
    expect(reopened.forecastOf(here), isNull);
    await reopened.resume();
    expect(reopened.hasFailed(here), isTrue);
    offline = false;
    await reopened.refresh(here);
    expect(reopened.forecastOf(here), isNotNull);
    expect(reopened.hasFailed(here), isFalse);
  });

  test('small location changes keep the offline forecast', () async {
    // The fixture has Paris grid coordinates, but we requested Lyon.
    final native = FakeNative(place: here);
    final first = await model(native: native);
    await first.locate();
    native.place = Place(
      id: Place.hereId,
      name: here.name,
      lat: here.lat + 0.001,
      lon: here.lon - 0.001,
    );
    final m = await model(
      native: native,
      web: fakeWeb(fail: (_) => true),
    );
    await m.resume();
    expect(m.forecastOf(m.selected!), isNotNull);
    expect(m.hasFailed(m.selected!), isFalse);
  });

  test('startup rejects old weather saved for a different location', () async {
    final cached = ForecastReply(
      body: jsonDecode(parisJson()) as Map<String, dynamic>,
      fetchedAt: DateTime.now(),
    );
    SharedPreferences.setMockInitialValues({
      'places': jsonEncode([here.toJson(), paris.toJson()]),
      'forecast.here': jsonEncode(cached.toJson()),
      'forecast.${paris.id}': jsonEncode(cached.toJson()),
    });
    final m = await model();
    expect(m.forecastOf(here), isNull);
    expect(m.forecastOf(paris), isNotNull);
    expect(m.prefs.containsKey('forecast.here'), isFalse);
  });

  test('several small moves are measured from the forecast location', () async {
    final native = FakeNative(place: hereInParis);
    var offline = false;
    final web = fakeWeb(fail: (_) => offline);
    final m = await model(native: native, web: web);
    await m.locate();
    offline = true;
    Place north(double distance) => Place(
      id: Place.hereId,
      name: hereInParis.name,
      lat: hereInParis.lat + distance,
      lon: hereInParis.lon,
    );
    native.place = north(0.015);
    await m.resume();
    expect(m.forecastOf(m.selected!), isNotNull);
    final reopened = await model(native: native, web: web);
    expect(reopened.forecastOf(reopened.selected!), isNotNull);
    native.place = north(0.03);
    await reopened.resume();
    expect(reopened.forecastOf(reopened.selected!), isNull);
  });

  test('a late forecast cannot replace the new location’s result', () async {
    final native = FakeNative(place: hereInParis);
    final started = Completer<void>();
    final old = Completer<http.Response>();
    final web = MockClient((request) async {
      if (request.url.host.startsWith('air-quality')) {
        return http.Response('{}', 200);
      }
      if (request.url.queryParameters['latitude'] == '48.85') {
        started.complete();
        return old.future;
      }
      return http.Response('offline', 500);
    });
    final m = await model(native: native, web: web);
    final locating = m.locate();
    await started.future;
    native.place = here;
    await m.resume();
    old.complete(http.Response.bytes(utf8.encode(parisJson()), 200));
    await locating;

    expect(m.selected!.name, here.name);
    expect(m.forecastOf(here), isNull);
    expect(m.hasFailed(here), isTrue);
    expect(m.isLoading(here), isFalse);
    expect((await model()).forecastOf(here), isNull);
  });

  test('removing the location cancels a pending automatic lookup', () async {
    final native = FakeNative(place: here);
    final m = await model(native: native);
    await m.locate();
    final resuming = m.resume();
    m.remove(here);
    await resuming;

    expect(m.places, isEmpty);
    expect(native.synced.last, isNull);
    expect((await model()).places, isEmpty);
    await m.locate();
    expect(m.places.single.isHere, isTrue);
  });

  test('a failed lookup does not refresh a removed location', () async {
    final native = FakeNative(place: here);
    final requests = <Uri>[];
    final m = await model(
      native: native,
      web: fakeWeb(log: requests),
    );
    await m.locate();
    requests.clear();
    native.place = null;
    final resuming = m.resume();
    m.remove(here);
    await resuming;
    expect(requests, isEmpty);
    expect(m.places, isEmpty);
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

  test('unreadable search replies are reported as weather errors', () async {
    for (final body in ['<html/>', '[]', '{"results":[{"id":1}]}']) {
      final m = await model(
        web: MockClient((_) async => http.Response(body, 200)),
      );
      await expectLater(m.search('Paris'), throwsA(isA<WeatherException>()));
      await expectLater(m.search('东京'), throwsA(isA<WeatherException>()));
    }
  });
}
