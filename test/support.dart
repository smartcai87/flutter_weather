import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_weather/models/forecast.dart';
import 'package:flutter_weather/models/place.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/state/settings.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// A real Open-Meteo reply for Paris, saved so tests never need the network.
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
  aqi: 45,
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

/// Answers like Open-Meteo. [fail] breaks one host at a time.
http.Client fakeWeb({bool Function(Uri)? fail, List<Uri>? log}) =>
    MockClient((request) async {
      log?.add(request.url);
      if (fail?.call(request.url) ?? false) return http.Response('no', 500);
      final body = switch (request.url.host) {
        'api.open-meteo.com' => parisJson(),
        'air-quality-api.open-meteo.com' => '{"current":{"us_aqi":45}}',
        _ when request.url.queryParameters['name'] == '东京' =>
          '{"results":[{"id":1,"name":"东京","country":"中国",'
              '"latitude":32.2,"longitude":119.6}]}',
        _
            when const {
              '東京',
              'Tokyo',
            }.contains(request.url.queryParameters['name']) =>
          '{"results":[{"id":2,"name":"東京","country":"日本",'
              '"population":9733276,"latitude":35.7,"longitude":139.7}]}',
        _ =>
          '{"results":[{"id":2988507,"name":"Paris","admin1":'
              '"Île-de-France","country":"France","country_code":"FR",'
              '"latitude":48.85341,"longitude":2.3488}]}',
      };
      return http.Response.bytes(utf8.encode(body), 200);
    });

class FakeNative extends Native {
  FakeNative({this.place});

  Place? place;
  final synced = <Place?>[];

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
  Future<void> openUrl(String url) async {}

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
