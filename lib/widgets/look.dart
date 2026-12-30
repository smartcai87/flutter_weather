import 'package:flutter/widgets.dart';

import '../state/settings.dart';

/// One presenter's colours: a flat room by day, the same room by night, and
/// the desk in front of it, which never changes.
class Look {
  const Look({
    required this.room,
    required this.ink,
    required this.soft,
    required this.desk,
    required this.tint,
    required this.night,
  });

  final Color room;

  /// The speech, and quieter text, on [room].
  final Color ink;
  final Color soft;

  final Color desk;

  /// Quieter text and drawings on [desk], where the loud colour is white.
  final Color tint;

  /// 1 at night, 0 by day, in between while it changes.
  final double night;

  factory Look.of(Presenter who, {bool night = false}) {
    final (day, soft, desk, lit) = switch (who) {
      Presenter.nori => (
        const Color(0xFFB5D4F4),
        const Color(0xFF0C447C),
        const Color(0xFF042C53),
        const Color(0xFFE6F1FB),
      ),
      Presenter.paige => (
        const Color(0xFFF5C4B3),
        const Color(0xFF712B13),
        const Color(0xFF4A1B0C),
        const Color(0xFFFAECE7),
      ),
      Presenter.puff => (
        const Color(0xFFCECBF6),
        const Color(0xFF3C3489),
        const Color(0xFF26215C),
        const Color(0xFFEEEDFE),
      ),
      Presenter.none => (
        const Color(0xFF9FE1CB),
        const Color(0xFF085041),
        const Color(0xFF04342C),
        const Color(0xFFE1F5EE),
      ),
    };
    return night
        ? Look(room: soft, ink: lit, soft: day, desk: desk, tint: day, night: 1)
        : Look(
            room: day,
            ink: desk,
            soft: soft,
            desk: desk,
            tint: day,
            night: 0,
          );
  }

  static Look lerp(Look a, Look b, double t) => Look(
    room: Color.lerp(a.room, b.room, t)!,
    ink: Color.lerp(a.ink, b.ink, t)!,
    soft: Color.lerp(a.soft, b.soft, t)!,
    desk: Color.lerp(a.desk, b.desk, t)!,
    tint: Color.lerp(a.tint, b.tint, t)!,
    night: a.night + (b.night - a.night) * t,
  );

  @override
  bool operator ==(Object other) =>
      other is Look &&
      other.room == room &&
      other.ink == ink &&
      other.soft == soft &&
      other.desk == desk &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(room, ink, soft, desk, tint);
}

class LookTween extends Tween<Look> {
  LookTween({super.begin, super.end});

  @override
  Look lerp(double t) => Look.lerp(begin!, end!, t);
}

/// Text on the desk and on every sheet: white, with one dimmer step.
abstract final class Ink {
  static const strong = Color(0xFFFFFFFF);
  static const soft = Color(0xCCFFFFFF);
  static const line = Color(0x24FFFFFF);

  static const body = TextStyle(color: strong, fontSize: 17, height: 1.35);
  static const label = TextStyle(color: soft, fontSize: 14, height: 1.3);
  static const title = TextStyle(
    color: strong,
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );
  static const figures = [FontFeature.tabularFigures()];
}

class Hairline extends StatelessWidget {
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: double.infinity,
    height: 0.5,
    child: ColoredBox(color: Ink.line),
  );
}
