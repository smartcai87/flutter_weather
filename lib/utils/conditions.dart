import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, IconData;

import '../l10n/app_localizations.dart';

/// Groups of WMO weather codes that look and read the same to a person.
enum Condition {
  clear,
  partlyCloudy,
  cloudy,
  fog,
  drizzle,
  rain,
  heavyRain,
  freezingRain,
  snow,
  heavySnow,
  thunder;

  static Condition of(int code) => switch (code) {
    0 || 1 => clear,
    2 => partlyCloudy,
    3 => cloudy,
    45 || 48 => fog,
    51 || 53 || 55 => drizzle,
    61 || 63 || 80 || 81 => rain,
    65 || 82 => heavyRain,
    56 || 57 || 66 || 67 => freezingRain,
    71 || 73 || 77 || 85 => snow,
    75 || 86 => heavySnow,
    >= 95 && <= 99 => thunder,
    _ => cloudy,
  };

  bool get isSnow => this == snow || this == heavySnow;

  bool get isWet => index >= drizzle.index;

  String label(AppLocalizations l) => switch (this) {
    clear => l.clear,
    partlyCloudy => l.partlyCloudy,
    cloudy => l.cloudy,
    fog => l.fog,
    drizzle => l.drizzle,
    rain => l.rain,
    heavyRain => l.heavyRain,
    freezingRain => l.freezingRain,
    snow => l.snow,
    heavySnow => l.heavySnow,
    thunder => l.thunder,
  };

  /// Matches the widget's SF Symbols in Sky.symbol.
  IconData icon({bool night = false}) => switch (this) {
    clear =>
      night ? CupertinoIcons.moon_stars_fill : CupertinoIcons.sun_max_fill,
    partlyCloudy =>
      night ? CupertinoIcons.cloud_moon_fill : CupertinoIcons.cloud_sun_fill,
    cloudy => CupertinoIcons.cloud_fill,
    fog => CupertinoIcons.cloud_fog_fill,
    drizzle => CupertinoIcons.cloud_drizzle_fill,
    rain => CupertinoIcons.cloud_rain_fill,
    heavyRain => CupertinoIcons.cloud_heavyrain_fill,
    freezingRain => CupertinoIcons.cloud_sleet_fill,
    snow || heavySnow => CupertinoIcons.cloud_snow_fill,
    thunder => CupertinoIcons.cloud_bolt_rain_fill,
  };
}
