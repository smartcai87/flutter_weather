import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_weather/models/forecast.dart';
import 'package:flutter_weather/models/place.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/state/settings.dart';

/// A synthetic Paris forecast in the native bridge format.
String parisJson() => File('test/fixtures/paris.json').readAsStringSync();

DateTime parisNow() {
  final json = jsonDecode(parisJson()) as Map<String, dynamic>;
  final seconds = (json['current'] as Map<String, dynamic>)['time'] as int;
  return DateTime.fromMillisecondsSinceEpoch(
    seconds * 1000,
    isUtc: true,
  ).add(const Duration(minutes: 4));
}

Forecast parisForecast() => Forecast.fromJson(
  jsonDecode(parisJson()) as Map<String, dynamic>,
  fetchedAt: parisNow(),
);

const paris = Place(
  id: '2988507',
  name: 'Paris',
  region: 'Île-de-France',
  country: 'France',
  lat: 48.85,
  lon: 2.35,
);
const tokyo = Place(
  id: '1850147',
  name: 'Tokyo',
  country: 'Japan',
  lat: 35.69,
  lon: 139.69,
);
const here = Place(
  id: Place.hereId,
  name: 'Lyon',
  country: 'France',
  lat: 45.76,
  lon: 4.84,
);

class FakeApple extends Native {
  FakeApple({this.offline, this.forecast, this.translate, this.failSearch});
  final bool Function()? offline;
  final Future<String> Function(double lat, double lon)? forecast;
  final Future<Place> Function(Place, String)? translate;
  final bool Function(String)? failSearch;
  final positions = <(double, double)>[];
  final languages = <String>[];

  @override
  Future<String> weatherKit(double lat, double lon) async {
    positions.add((lat, lon));
    if (offline?.call() ?? false) throw StateError('offline');
    if (forecast != null) return forecast!(lat, lon);
    return parisJson();
  }

  @override
  Future<Place> cityName(Place place, String language) async {
    if (offline?.call() ?? false) throw StateError('offline');
    return translate == null ? place : await translate!(place, language);
  }

  @override
  Future<List<Place>> searchCities(String query, String language) async {
    languages.add(language);
    if ((offline?.call() ?? false) || (failSearch?.call(query) ?? false)) {
      throw StateError('offline');
    }
    return switch (query) {
      '东京' || '東京' || 'Tokyo' => [tokyo.renamed('東京', '', '日本')],
      _ => [paris],
    };
  }
}

class FakeNative extends Native {
  FakeNative({this.place});

  Place? place;
  final synced = <Place?>[];
  final openedUrls = <String>[];

  @override
  Future<Place> locate(String language) async =>
      place ?? (throw const LocationException(LocationFailure.denied));

  @override
  Future<List<String>> convertHan(
    List<String> texts, {
    required bool simplified,
  }) async => [
    for (final t in texts)
      simplified ? t.replaceAll('東', '东') : t.replaceAll('东', '東'),
  ];

  @override
  Future<void> syncWidget(Place? place, Settings settings) async =>
      synced.add(place);

  @override
  Future<void> openUrl(String url) async => openedUrls.add(url);

  @override
  Future<void> openSettings() async {}
}

/// Two dry, mild days (yesterday and today) plus tomorrow, all in UTC.
/// [change] edits the hours; the index counts from yesterday's midnight.
class Weather {
  Weather({this.change, this.rain = const [], this.offset = Duration.zero});

  final Moment Function(int i, Moment m)? change;
  final List<double> rain;
  final Duration offset;

  static final midnight = DateTime.utc(2026, 6, 10);
  static final noon = midnight.add(const Duration(hours: 12));

  Forecast at(DateTime now) {
    final first = midnight.subtract(const Duration(days: 1));
    final hours = [
      for (var i = 0; i < 72; i++)
        () {
          final temp = 18 + 5 * math.sin((i % 24 - 9) / 24 * 2 * math.pi);
          final m = Moment(
            time: first.add(Duration(hours: i)),
            temp: temp,
            feels: temp,
            code: 0,
          );
          return change?.call(i, m) ?? m;
        }(),
    ];
    return Forecast(
      utcOffset: offset,
      fetchedAt: now,
      current: Current(
        moment: hours[now.difference(first).inHours],
        humidity: 50,
        windDirection: 90,
        gusts: 10,
        pressure: 1015,
      ),
      hours: hours,
      days: [
        for (var d = 0; d < 3; d++)
          () {
            final start = first.add(Duration(days: d));
            return Day(
              start: start,
              code: 0,
              high: 23,
              low: 13,
              sunrise: start.add(const Duration(hours: 6)),
              sunset: start.add(const Duration(hours: 20)),
              uvMax: 5,
              precip: 0,
              precipChance: 0,
            );
          }(),
      ],
      quarters: [
        for (final (i, mm) in rain.indexed)
          Quarter(now.add(Duration(minutes: 15 * i)), mm),
      ],
    );
  }
}

Moment edit(
  Moment m, {
  double? temp,
  double? feels,
  int? code,
  double? precip,
  double? chance,
  double? uv,
}) => Moment(
  time: m.time,
  temp: temp ?? m.temp,
  feels: feels ?? temp ?? m.feels,
  code: code ?? m.code,
  precip: precip ?? m.precip,
  precipChance: chance ?? m.precipChance,
  uv: uv ?? m.uv,
  wind: m.wind,
);
