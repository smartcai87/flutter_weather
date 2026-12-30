import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../models/forecast.dart';
import '../models/place.dart';
import 'native.dart';

class WeatherException implements Exception {
  const WeatherException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// What came back, kept as raw JSON so the cache can replay the same parser.
class ForecastReply {
  ForecastReply({required this.body, required this.fetchedAt, this.aqi});

  final Map<String, dynamic> body;
  final DateTime fetchedAt;
  final int? aqi;

  late final Forecast forecast = Forecast.fromJson(
    body,
    fetchedAt: fetchedAt,
    aqi: aqi,
  );

  Map<String, dynamic> toJson() => {
    'body': body,
    'fetchedAt': fetchedAt.millisecondsSinceEpoch,
    'aqi': aqi,
  };

  factory ForecastReply.fromJson(Map<String, dynamic> json) => ForecastReply(
    body: json['body'] as Map<String, dynamic>,
    fetchedAt: DateTime.fromMillisecondsSinceEpoch(json['fetchedAt'] as int),
    aqi: json['aqi'] as int?,
  );
}

/// Open-Meteo supplies search, air quality and the fallback forecast.
class OpenMeteo {
  OpenMeteo({http.Client? client, this.weatherKit})
    : _client = client ?? http.Client();

  final Native? weatherKit;

  static const _timeout = Duration(seconds: 15);

  final http.Client _client;

  Future<ForecastReply> forecast(Place place) async {
    final spot = _spot(place);
    final air = _aqi(spot);
    if (weatherKit case final native?) {
      try {
        final raw = await native
            .weatherKit(
              double.parse(spot['latitude']!),
              double.parse(spot['longitude']!),
            )
            .timeout(_timeout);
        if (raw != null) {
          final body = jsonDecode(raw) as Map<String, dynamic>;
          final reply = ForecastReply(
            body: body,
            fetchedAt: DateTime.now(),
            aqi: await air,
          );
          reply.forecast;
          return reply;
        }
      } on PlatformException catch (e) {
        debugPrint('WeatherKit unavailable: ${e.code}');
      } on MissingPluginException {
        // The native bridge is optional.
      } on TimeoutException {
        debugPrint('WeatherKit timed out');
      } on FormatException {
        debugPrint('Invalid WeatherKit forecast');
      } on TypeError {
        debugPrint('Unexpected WeatherKit response');
      }
    }
    final weather = _get(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        ...spot,
        'timezone': 'auto',
        'timeformat': 'unixtime',
        'past_days': '1',
        'forecast_days': '10',
        'forecast_minutely_15': '13',
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'precipitation,weather_code,wind_speed_10m,wind_direction_10m,'
            'wind_gusts_10m,pressure_msl',
        'hourly':
            'temperature_2m,apparent_temperature,'
            'precipitation_probability,precipitation,weather_code,uv_index,'
            'visibility,dew_point_2m,wind_speed_10m',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,sunrise,'
            'sunset,uv_index_max,precipitation_sum,'
            'precipitation_probability_max',
        'minutely_15': 'precipitation',
      }),
    );
    final reply = ForecastReply(
      body: await weather,
      fetchedAt: DateTime.now(),
      aqi: await air,
    );
    try {
      reply.forecast; // Parse now, so a bad reply never reaches the cache.
    } catch (_) {
      throw const WeatherException('Unreadable forecast');
    }
    return reply;
  }

  /// Air quality is a bonus: losing it must not cost the user the forecast.
  Future<int?> _aqi(Map<String, String> spot) async {
    try {
      final json = await _get(
        Uri.https('air-quality-api.open-meteo.com', '/v1/air-quality', {
          ...spot,
          'current': 'us_aqi',
        }),
      );
      final current = json['current'] as Map<String, dynamic>?;
      return (current?['us_aqi'] as num?)?.round();
    } catch (_) {
      return null;
    }
  }

  /// Reuse the saved GeoNames ID. Looking up a name could match a different
  /// town, and a change of language should never change the forecast location.
  Future<Place> localize(Place place, String language) async {
    final json = await _get(
      Uri.https('geocoding-api.open-meteo.com', '/v1/get', {
        'id': place.id,
        'language': language,
      }),
    );
    final name = json['name'];
    if (json['id'].toString() != place.id ||
        name is! String ||
        name.trim().isEmpty) {
      throw const WeatherException('Unreadable place name');
    }
    try {
      return place.renamed(
        name,
        json['admin1'] as String? ?? '',
        json['country'] as String? ?? '',
      );
    } on TypeError {
      throw const WeatherException('Unreadable place name');
    }
  }

  Future<List<Place>> search(String query, String language) async {
    final json = await _get(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': query,
        'count': '12',
        'language': language,
      }),
    );
    try {
      final results = (json['results'] as List? ?? const [])
          .cast<Map<String, dynamic>>();
      return [
        for (final r in results)
          Place(
            id: (r['id'] as int).toString(),
            name: r['name'] as String,
            region: r['admin1'] as String? ?? '',
            country: r['country'] as String? ?? '',
            population: (r['population'] as num?)?.toInt() ?? 0,
            lat: (r['latitude'] as num).toDouble(),
            lon: (r['longitude'] as num).toDouble(),
          ),
      ];
    } on TypeError {
      throw const WeatherException('Unreadable search results');
    }
  }

  /// Two decimals is about 1 km: enough for weather, too coarse for an address.
  static Map<String, String> _spot(Place place) => {
    'latitude': place.lat.toStringAsFixed(2),
    'longitude': place.lon.toStringAsFixed(2),
  };

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } catch (_) {
      throw const WeatherException('Network unavailable');
    }
    if (response.statusCode != 200) {
      throw WeatherException('Service replied ${response.statusCode}');
    }
    try {
      final json = jsonDecode(utf8.decode(response.bodyBytes));
      if (json is Map<String, dynamic>) return json;
    } on FormatException {
      // A captive portal can return an HTML page with status 200.
    }
    throw const WeatherException('Unreadable response');
  }
}
