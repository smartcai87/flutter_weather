import '../models/forecast.dart';
import '../utils/conditions.dart';

/// What the weather does to whoever is standing in it.
enum Mood {
  calm,
  happy,
  rain,
  snow,
  hot,
  sleepy,
  alarmed;

  /// [sunHeight] is 0 at the horizon, -1 in the middle of the night.
  /// [hour] is the place's own: dark at half past four is no reason to yawn.
  static Mood of(Moment m, {required double sunHeight, required int hour}) {
    final c = Condition.of(m.code);
    if (c == Condition.thunder) return alarmed;
    if (c.isSnow) return snow;
    if (c.isWet) return rain;
    if (m.feels >= 30) return hot;
    if (sunHeight < 0 && (hour >= 22 || hour < 6)) return sleepy;
    return c == Condition.clear ? happy : calm;
  }
}
