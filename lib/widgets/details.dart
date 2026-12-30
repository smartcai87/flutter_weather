import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/forecast.dart';
import '../utils/conditions.dart';
import '../utils/fmt.dart';
import '../utils/insights.dart';
import 'look.dart';

/// The days ahead, in words. Tapping one has the presenter read it out.
class DayList extends StatelessWidget {
  const DayList({
    super.key,
    required this.forecast,
    required this.days,
    required this.fmt,
    required this.tint,
    required this.selected,
    required this.onSelect,
  });

  final Forecast forecast;
  final List<Day> days;
  final Fmt fmt;
  final Color tint;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, day) in days.indexed) ...[
        if (i > 0) const Hairline(),
        _row(context, i, day),
      ],
    ],
  );

  Widget _row(BuildContext context, int i, Day day) {
    final l = AppLocalizations.of(context);
    final condition = Condition.of(forecast.typicalCode(day));
    final rainy = condition.isWet && day.precipChance >= 20;
    final name = i == 0
        ? l.today
        // Noon, so a clock change at midnight can't shift the weekday.
        : fmt.weekday(forecast.local(day.start.add(const Duration(hours: 12))));
    return Semantics(
      selected: i == selected,
      child: CupertinoButton(
        padding: const EdgeInsets.symmetric(vertical: 13),
        minimumSize: const Size(44, 44),
        onPressed: () => onSelect(i),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Text(
                name,
                style: Ink.body.copyWith(
                  fontWeight: i == selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Text(
                [
                  condition.label(l),
                  if (rainy) fmt.percent(day.precipChance),
                ].join(' '),
                style: Ink.body.copyWith(color: rainy ? tint : Ink.soft),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              l.range(fmt.temp(day.low), fmt.temp(day.high)),
              style: Ink.body.copyWith(fontFeatures: Ink.figures),
            ),
          ],
        ),
      ),
    );
  }
}

/// The best two hours outside, then six small facts, one to a line.
class Details extends StatelessWidget {
  const Details({
    super.key,
    required this.forecast,
    required this.now,
    required this.fmt,
  });

  final Forecast forecast;
  final DateTime now;
  final Fmt fmt;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final moment = forecast.now(now);
    final hour = forecast.at(now);
    final current = forecast.current;
    final day = forecast.today(now);
    final aqi = forecast.aqi;
    final apart = moment.feels - moment.temp;
    final upNext = _nextSun(l, day);

    final facts = [
      _Fact(label: l.outside, value: _outside(l)),
      _Fact(
        label: l.feelsLike,
        value: fmt.temp(moment.feels),
        note: apart.abs() < 1.5
            ? l.feelsSame
            : (apart > 0 ? l.feelsWarmer : l.feelsColder),
      ),
      _Fact(
        label: l.wind,
        value: fmt.wind(moment.wind),
        note: l.gusts(fmt.wind(math.max(current.gusts, moment.wind))),
        trailing: Transform.rotate(
          // The API says where wind comes from; the arrow shows where it goes.
          angle: (current.windDirection + 180) * math.pi / 180,
          child: const Icon(
            CupertinoIcons.arrow_up,
            color: Ink.strong,
            size: 17,
          ),
        ),
      ),
      _Fact(
        label: l.humidity,
        value: fmt.percent(current.humidity),
        note: hour.dewPoint == null ? '' : l.dewPoint(fmt.temp(hour.dewPoint!)),
      ),
      _Fact(
        label: l.uvIndex,
        value: '${hour.uv.round()}',
        note: l.uvPeak('${day.uvMax.round()}'),
      ),
      _Fact(
        label: l.airQuality,
        value: aqi == null ? '–' : '$aqi',
        note: aqi == null ? l.unavailable : _aqi(l, aqi),
      ),
      _Fact(label: upNext.$1, value: upNext.$2, note: upNext.$3),
    ];
    return Column(
      children: [
        for (final (i, fact) in facts.indexed) ...[
          if (i > 0) const Hairline(),
          fact,
        ],
      ],
    );
  }

  String _outside(AppLocalizations l) {
    final window = bestTimeOutside(forecast, now);
    if (window == null) return l.outsideNone;
    final range = fmt.hourRange(
      forecast.local(window.start),
      forecast.local(window.end),
    );
    return window.tomorrow ? l.outsideTomorrow(range) : range;
  }

  /// Whichever comes next; the other one is the note.
  (String, String, String) _nextSun(AppLocalizations l, Day day) {
    if (!day.hasSunCycle) return (l.sunset, '–', l.sunNever);
    final rise = fmt.clock(forecast.local(day.sunrise));
    final set = fmt.clock(forecast.local(day.sunset));
    if (now.isBefore(day.sunrise)) return (l.sunrise, rise, l.sunsetAt(set));
    if (now.isBefore(day.sunset)) return (l.sunset, set, l.sunriseAt(rise));
    final i = forecast.dayIndex(now) + 1;
    if (i >= forecast.days.length) return (l.sunrise, rise, l.sunsetAt(set));
    final next = fmt.clock(forecast.local(forecast.days[i].sunrise));
    return (l.sunrise, next, l.sunsetAt(set));
  }

  static String _aqi(AppLocalizations l, int aqi) => switch (aqi) {
    <= 50 => l.aqiGood,
    <= 100 => l.aqiModerate,
    <= 150 => l.aqiSensitive,
    <= 200 => l.aqiUnhealthy,
    <= 300 => l.aqiVeryUnhealthy,
    _ => l.aqiHazardous,
  };
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.label,
    required this.value,
    this.note = '',
    this.trailing,
  });

  final String label;
  final String value;
  final String note;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(label, style: Ink.body.copyWith(color: Ink.soft)),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 7,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        value,
                        style: Ink.body.copyWith(fontFeatures: Ink.figures),
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 6),
                      trailing!,
                    ],
                  ],
                ),
                if (note.isNotEmpty) Text(note, style: Ink.label),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
