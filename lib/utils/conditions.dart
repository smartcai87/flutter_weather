import 'package:flutter/widgets.dart';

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

  /// Glyphs from the Weather Icons font the app has always used.
  IconData icon({bool night = false}) => switch (this) {
    clear => night ? _moon : _sun,
    partlyCloudy => night ? _moonCloud : _sunCloud,
    cloudy => _cloud,
    fog => _fog,
    drizzle => _sprinkle,
    rain => _rain,
    heavyRain => _rainWind,
    freezingRain => _sleet,
    snow || heavySnow => _snow,
    thunder => _storm,
  };
}

const _font = 'WeatherIcons';
const _sun = IconData(0xf00d, fontFamily: _font);
const _moon = IconData(0xf02e, fontFamily: _font);
const _sunCloud = IconData(0xf002, fontFamily: _font);
const _moonCloud = IconData(0xf031, fontFamily: _font);
const _cloud = IconData(0xf013, fontFamily: _font);
const _fog = IconData(0xf014, fontFamily: _font);
const _sprinkle = IconData(0xf01c, fontFamily: _font);
const _rain = IconData(0xf019, fontFamily: _font);
const _rainWind = IconData(0xf018, fontFamily: _font);
const _sleet = IconData(0xf017, fontFamily: _font);
const _snow = IconData(0xf01b, fontFamily: _font);
const _storm = IconData(0xf01e, fontFamily: _font);
