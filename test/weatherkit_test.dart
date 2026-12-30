import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_weather/services/native.dart';
import 'package:flutter_weather/services/open_meteo.dart';

import 'support.dart';

class _WeatherKit extends Native {
  const _WeatherKit(this.payload);
  final String? payload;

  @override
  Future<String?> weatherKit(double lat, double lon) async {
    expect(lat, paris.lat);
    expect(lon, paris.lon);
    if (payload == null) throw PlatformException(code: 'weatherKit');
    return payload;
  }
}

void main() {
  test(
    'WeatherKit keeps start-stamped rain and attribution through cache',
    () async {
      final body = jsonDecode(parisJson()) as Map<String, dynamic>;
      body['source'] = 'weatherkit';
      body['legal'] = 'https://weatherkit.apple.com/legal-attribution.html';
      body['mark'] = 'https://example.org/mark.png';
      body.remove('minutely_15');
      body['hourly']['weather_code'][0] = 61;
      body['hourly']['weather_code'][1] = 0;
      body['hourly']['precipitation_probability'][0] = 88;
      body['hourly']['precipitation_probability'][1] = 0;
      final log = <Uri>[];
      final api = OpenMeteo(
        client: fakeWeb(log: log),
        weatherKit: _WeatherKit(jsonEncode(body)),
      );
      final result = await api.forecast(paris);
      final f = ForecastReply.fromJson(result.toJson()).forecast;
      expect(f.appleLegal, body['legal']);
      expect(f.hours.first.code, 61);
      expect(f.hours.first.precipChance, 88);
      expect(f.quarters, isEmpty);
      expect(f.aqi, 45);
      expect(log.single.host, 'air-quality-api.open-meteo.com');
    },
  );

  for (final payload in [null, '{}', 'invalid']) {
    test(
      'WeatherKit fallback for $payload preserves Open-Meteo semantics',
      () async {
        final api = OpenMeteo(
          client: fakeWeb(),
          weatherKit: _WeatherKit(payload),
        );
        final f = (await api.forecast(paris)).forecast;
        expect(f.appleLegal, isNull);
        expect(f.hours.first.code, parisForecast().hours.first.code);
        expect(f.aqi, 45);
      },
    );
  }
}
