import 'dart:async';
import 'dart:convert';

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
  ForecastReply({required this.body, required this.fetchedAt});

  final Map<String, dynamic> body;
  final DateTime fetchedAt;

  late final Forecast forecast = Forecast.fromJson(body, fetchedAt: fetchedAt);

  Map<String, dynamic> toJson() => {
    'body': body,
    'fetchedAt': fetchedAt.millisecondsSinceEpoch,
  };

  factory ForecastReply.fromJson(Map<String, dynamic> json) => ForecastReply(
    body: json['body'] as Map<String, dynamic>,
    fetchedAt: DateTime.fromMillisecondsSinceEpoch(json['fetchedAt'] as int),
  );
}

class WeatherService {
  const WeatherService({this.native = const Native()});

  final Native native;
  static const _timeout = Duration(seconds: 15);

  Future<ForecastReply> forecast(Place place) async {
    try {
      final raw = await native
          .weatherKit(
            double.parse(place.lat.toStringAsFixed(2)),
            double.parse(place.lon.toStringAsFixed(2)),
          )
          .timeout(_timeout);
      final reply = ForecastReply(
        body: jsonDecode(raw!) as Map<String, dynamic>,
        fetchedAt: DateTime.now(),
      );
      reply.forecast;
      return reply;
    } catch (_) {
      throw const WeatherException('WeatherKit unavailable');
    }
  }

  Future<List<Place>> search(String query, String language) async {
    try {
      return await native.searchCities(query, language).timeout(_timeout);
    } catch (_) {
      throw const WeatherException('City search unavailable');
    }
  }

  Future<Place> localize(Place place, String language) async {
    try {
      final label = await native.cityName(place, language).timeout(_timeout);
      return place.renamed(label.name, label.region, label.country);
    } catch (_) {
      throw const WeatherException('City name unavailable');
    }
  }
}
