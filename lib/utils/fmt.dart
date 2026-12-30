import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../state/settings.dart';

/// Turns metric numbers and local times into the text this user expects.
class Fmt {
  Fmt(this.settings, this.locale, {required bool systemUses24Hours})
    : uses24Hours = switch (settings.clock) {
        ClockStyle.system => systemUses24Hours,
        ClockStyle.h12 => false,
        ClockStyle.h24 => true,
      };

  factory Fmt.of(BuildContext context, Settings settings) => Fmt(
    settings,
    AppLocalizations.of(context).localeName,
    systemUses24Hours: MediaQuery.alwaysUse24HourFormatOf(context),
  );

  final Settings settings;
  final String locale;
  final bool uses24Hours;

  bool get _zh => locale.startsWith('zh');

  // The `+ 0` turns -0 into 0.
  int degrees(double celsius) =>
      (settings.fahrenheit ? celsius * 9 / 5 + 32 : celsius).round() + 0;

  String temp(double celsius) => '${degrees(celsius)}°';

  /// A difference, so there is no 32 to add.
  int degreesApart(double celsius) =>
      (settings.fahrenheit ? celsius * 9 / 5 : celsius).round() + 0;

  String wind(double kmh) => switch (settings.wind) {
    WindUnit.kmh => '${kmh.round()} km/h',
    WindUnit.mph => '${(kmh / 1.609344).round()} mph',
    WindUnit.ms => '${(kmh / 3.6).round()} m/s',
  };

  String percent(double value) => '${value.round()}%';

  /// 14:05 or 2:05 PM.
  String clock(DateTime local) => DateFormat(
    uses24Hours ? 'HH:mm' : (_zh ? 'ah:mm' : 'h:mm a'),
    locale,
  ).format(local);

  /// 14:00 or 2 PM: for whole hours.
  String hour(DateTime local) => DateFormat(
    uses24Hours ? 'HH:mm' : (_zh ? 'ah点' : 'h a'),
    locale,
  ).format(local);

  /// 14 or 2 PM: as short as it can be, for the chart's axis.
  String hourTick(DateTime local) => DateFormat(
    uses24Hours ? 'HH' : (_zh ? 'ah点' : 'h a'),
    locale,
  ).format(local);

  /// "2 – 4 PM", or "11 AM – 1 PM" across noon.
  String hourRange(DateTime start, DateTime end) {
    final sameHalf = (start.hour < 12) == (end.hour < 12);
    if (uses24Hours || _zh || !sameHalf) return '${hour(start)} – ${hour(end)}';
    return '${DateFormat('h', locale).format(start)} – ${hour(end)}';
  }

  String weekday(DateTime local) => DateFormat.E(locale).format(local);

  String weekdayLong(DateTime local) => DateFormat.EEEE(locale).format(local);
}
