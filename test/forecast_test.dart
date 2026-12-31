import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/models/forecast.dart';

import 'support.dart';

void main() {
  test('reads native forecast columns', () {
    final f = parisForecast();
    expect(f.utcOffset, const Duration(hours: 1));
    expect(f.days.length, 11);
    expect(f.hours.length, 264);
    expect(f.daysFrom(parisNow()).length, 10);
    expect(f.today(parisNow()).hasSunCycle, isTrue);
  });

  test('local time is the city\'s, whatever the phone is set to', () {
    final f = parisForecast();
    expect(
      f.local(DateTime.utc(2026, 12, 29, 23, 30)),
      DateTime.utc(2026, 12, 30, 0, 30),
    );
    for (final day in f.days) {
      expect(f.local(day.start).hour, 0);
    }
  });

  test('blends neighbouring hours', () {
    final f = Weather(change: (i, m) => edit(m, temp: i.toDouble()))
        .at(Weather.noon);
    final half = f.at(Weather.noon.add(const Duration(minutes: 30)));
    expect(half.temp, closeTo(36.5, 0.001));
    expect(f.at(DateTime.utc(2000)).temp, 0);
    expect(f.at(DateTime.utc(2100)).temp, 71);
  });

  test('an old reading gives way to the hourly forecast', () {
    final f = Weather(change: (i, m) => edit(m, temp: i.toDouble()))
        .at(Weather.noon);
    expect(f.now(Weather.noon.add(const Duration(minutes: 40))).temp, 36);
    expect(f.now(Weather.noon.add(const Duration(hours: 5))).temp, 41);
  });

  test('survives nulls at the end of the forecast', () {
    final json = jsonDecode(parisJson()) as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    for (final key in hourly.keys.where((k) => k != 'time')) {
      (hourly[key] as List).fillRange(200, 264, null);
    }
    expect(Forecast.fromJson(json, fetchedAt: parisNow()).hours.length, 200);
  });

  test('one unlikely wet hour does not make a rainy day', () {
    final f = Weather(change: (i, m) => i == 26 ? edit(m, code: 61) : m)
        .at(Weather.noon);
    Day day(double chance) => Day(
      start: f.days[1].start,
      code: 61,
      high: 23,
      low: 13,
      sunrise: f.days[1].sunrise,
      sunset: f.days[1].sunset,
      uvMax: 5,
      precip: 0.2,
      precipChance: chance,
    );
    expect(f.typicalCode(day(10)), 0);
    expect(f.typicalCode(day(80)), 61);
  });

  test('refuses a reply with nothing in it', () {
    final json = jsonDecode(parisJson()) as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>;
    (daily['temperature_2m_max'] as List).fillRange(0, 11, null);
    expect(
      () => Forecast.fromJson(json, fetchedAt: parisNow()),
      throwsFormatException,
    );
  });

  test('hourly rain starts at its stamp and quarters end at theirs', () {
    final json = jsonDecode(parisJson()) as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    for (final key in ['precipitation', 'precipitation_probability']) {
      hourly[key] = List<num>.filled((hourly[key] as List).length, 0);
    }
    hourly['weather_code'] = List<num>.filled(
      (hourly['weather_code'] as List).length,
      3,
    );
    (hourly['precipitation'] as List)[30] = 2.0;
    (hourly['precipitation_probability'] as List)[30] = 90;
    (hourly['weather_code'] as List)[30] = 63;
    final stamp = (hourly['time'] as List)[30] as int;
    json['minutely_15'] = {
      'time': [stamp],
      'precipitation': [0.5],
    };

    final f = Forecast.fromJson(json, fetchedAt: parisNow());
    final end = DateTime.fromMillisecondsSinceEpoch(stamp * 1000, isUtc: true);
    final during = f.at(end.add(const Duration(minutes: 5)));
    expect((during.precip, during.precipChance, during.code), (2.0, 90, 63));
    final after = f.at(end.subtract(const Duration(minutes: 5)));
    expect((after.precip, after.precipChance, after.code), (0, 0, 3));
    expect(f.quarters.single.time, end.subtract(const Duration(minutes: 15)));
  });
}
