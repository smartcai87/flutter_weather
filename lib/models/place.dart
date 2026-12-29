/// A city the user follows, or the device's own location ([isHere]).
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.region = '',
    this.country = '',
    this.population = 0,
  });

  static const hereId = 'here';

  final String id;
  final String name;
  final String region;
  final String country;
  final double lat;
  final double lon;

  /// Only known for search results, to rank them. Not saved.
  final int population;

  bool get isHere => id == hereId;

  Place renamed(String name, String region, String country) => Place(
    id: id,
    name: name,
    region: region,
    country: country,
    lat: lat,
    lon: lon,
    population: population,
  );

  /// "Bavaria, Germany": what tells two Springfields apart.
  String get detail =>
      [region, country].where((s) => s.isNotEmpty && s != name).join(', ');

  factory Place.fromJson(Map<String, dynamic> json) => Place(
    id: json['id'] as String,
    name: json['name'] as String,
    region: json['region'] as String? ?? '',
    country: json['country'] as String? ?? '',
    lat: (json['lat'] as num).toDouble(),
    lon: (json['lon'] as num).toDouble(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'region': region,
    'country': country,
    'lat': lat,
    'lon': lon,
  };
}
