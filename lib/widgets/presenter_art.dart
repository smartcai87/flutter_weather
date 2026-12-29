import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../models/forecast.dart';
import '../state/settings.dart';
import '../utils/conditions.dart';
import 'vector.dart';

part 'presenter_nori.dart';
part 'presenter_paige.dart';
part 'presenter_puff.dart';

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

/// The three presenters, all original: a large round head on a very small body,
/// standing on the desk at y = 230. The top leaves room for an umbrella.
abstract final class PresenterArt {
  static const width = 240.0;
  static const top = -50.0;
  static const desk = 230.0;
  static const height = desk - top;

  /// [open] is how far the eyes are open, [talking] opens the mouth. [poked]
  /// changes the face only: an umbrella stays where it is.
  static void paint(
    Canvas c,
    Presenter who, {
    Mood mood = Mood.calm,
    double open = 1,
    bool talking = false,
    bool poked = false,
  }) {
    if (who == Presenter.none) return;
    final face = poked ? Mood.alarmed : mood;
    c.save();
    c.translate(width / 2 - 100, 0); // Everything is drawn around x = 100.
    switch (who) {
      case Presenter.nori:
        _nori(c, mood, face, open, talking);
      case Presenter.paige:
        _paige(c, mood, face, open, talking);
      case Presenter.puff:
        _puff(c, mood, face, open, talking);
      case Presenter.none:
    }
    _head(c, () => _air(c, face));
    c.restore();
  }
}

const _white = Color(0xFFFFFFFF);
const _skin = Color(0xFFFFEFE6);
const _skinLow = Color(0xFFFFDDCF);
const _skinShade = Color(0xFFF3BFB2);
const _blush = Color(0xFFF79C98);
const _mouth = Color(0xFFB4474E);
const _tongue = Color(0xFFF58F8C);

/// Eye colours, from under the lid down to where the light collects.
typedef _Iris = ({Color dark, Color mid, Color light});

/// Both parts are drawn in one size, neck at y = 138, and then set here: the
/// body small and stout on the desk, the head large on top of it.
void _body(Canvas c, void Function() draw) =>
    _part(c, const Offset(100, 230), const Offset(100, 230), 0.84, 0.76, draw);

void _head(Canvas c, void Function() draw) =>
    _part(c, const Offset(100, 138), const Offset(100, 160), 1.18, 1.18, draw);

void _part(
  Canvas c,
  Offset from,
  Offset to,
  double x,
  double y,
  void Function() draw,
) {
  c.save();
  c.translate(to.dx, to.dy);
  c.scale(x, y);
  c.translate(-from.dx, -from.dy);
  draw();
  c.restore();
}

/// The same drawing on the other side of the middle.
void _mirrored(Canvas c, void Function() draw) {
  c.save();
  c.translate(200, 0);
  c.scale(-1, 1);
  draw();
  c.restore();
}

final _faceShape = svg(
  'M56 90C55 108 57 119 66 127C76 135 90 138.5 100 138.5C110 138.5 124 135 134 127'
  'C143 119 145 108 144 90C144 62 126 44 100 44S56 62 56 90Z',
);

/// Skin, and the shadow that the fringe [hair] throws on it.
void _face(Canvas c, Color ink, Path hair) {
  c.shape(_faceShape, _skin, _skinLow, ink, 1);
  c.within(_faceShape, () {
    c.drawPath(
      hair.shift(const Offset(0, 4.5)),
      Paint()..color = _skinShade.withValues(alpha: 0.75),
    );
  });
}

void _cheeks(Canvas c, [double strength = 1]) {
  for (final x in const [66.0, 134.0]) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, 125), width: 21, height: 12),
      Paint()
        ..color = _blush.withValues(alpha: 0.7 * strength)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4),
    );
    c.line(
      'M${x - 4} 126.5L${x - 2.6} 123.5M$x 127L${x + 1.4} 124'
      'M${x + 4} 126.5L${x + 5.4} 123.5',
      const Color(0xFFE77F80).withValues(alpha: 0.7 * strength),
      0.9,
    );
  }
}

/// Large, round and low in the face.
void _eyes(Canvas c, Mood mood, double open, _Iris iris, Color ink) {
  final wide = mood == Mood.sleepy ? open * 0.5 : open;
  for (final side in const [1.0, -1.0]) {
    c.save();
    c.translate(100 - 20.8 * side, 109);
    c.scale(side * 1.08, 1.08); // The left eye: its outer corner is at -x.
    if (mood == Mood.alarmed) {
      c.strand('M-10.5 -8Q0 -5 8.5 1.5', ink, 5);
      c.strand('M8.5 0.5Q0 5 -10 9', ink, 5);
    } else if (mood == Mood.happy) {
      c.strand('M-12 6C-9 -10 8 -10 11.5 5.5', ink, 5.2);
    } else if (wide < 0.22) {
      c.strand('M-12 3C-8 12 8 12 11.5 3', ink, 4.4);
      c.strand('M-9.6 7L-14 9.4', ink, 2, flick: true);
    } else {
      _openEye(c, side, wide, iris, ink);
    }
    c.restore();
  }
}

final _eyeShape = svg(
  'M-11.6 0C-11.6 -12 -6.6 -15.6 0 -15.6C7 -15.6 11.6 -11 11.6 0'
  'C11.6 9.4 7 14.2 0 14.2C-7 14.2 -11.6 9.4 -11.6 0Z',
);

final _underLid = svg(
  'M-14.4 -2C-14 -15 -6 -19 1 -19C8 -19 12.6 -14 13 -6L16 90H-16Z',
);

void _openEye(Canvas c, double side, double wide, _Iris iris, Color ink) {
  final lid = (1 - wide) * 23;
  c.save();
  // The lid comes down: only what is below it shows.
  final flat = 0.35 + 0.65 * wide;
  c.translate(0, lid);
  c.scale(1, flat);
  c.clipPath(_underLid);
  c.scale(1, 1 / flat);
  c.translate(0, -lid);
  c.within(_eyeShape, () {
    c.drawColor(_white, BlendMode.srcOver);
    c.drawOval(
      const Rect.fromLTRB(-9.6, -15, 10.6, 14.4),
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, -14),
          const Offset(0, 14),
          [iris.dark, iris.dark, iris.mid, iris.light],
          const [0, 0.22, 0.6, 1],
        ),
    );
    c.oval(0.5, 0, 4.4, 6.2, Color.lerp(iris.dark, ink, 0.6)!);
    c.fill(
      'M-7 7.4C-4 12.6 5 12.6 8 7.4C7.6 14.6 -6.6 14.6 -7 7.4Z',
      Color.lerp(iris.light, _white, 0.5)!,
    );
    // The lid's own shadow.
    c.fill(
      'M-14 -18H14V-6C8 -13.4 -7 -13.4 -14 -5Z',
      ink.withValues(alpha: 0.24),
    );
    c.oval(0.5 - 4 * side, -5.4, 4, 4.9, _white);
    c.oval(0.5 + 4.6 * side, 5.6, 2.3, 2.5, const Color(0xF2FFFFFF));
    c.oval(0.5 - 5 * side, 6.4, 1.1, 1.2, const Color(0xCCFFFFFF));
  });
  c.restore();
  c.save();
  c.translate(0, lid);
  c.scale(1, flat);
  c.fill(
    'M-14.4 -2C-14 -15 -6 -19 1 -19C8 -19 12.6 -14 13 -6'
    'C10.4 -13 6.4 -15.4 0 -15.4C-6.4 -15.4 -10 -12 -11.4 -4'
    'C-12.2 -2.6 -13.2 -2 -14.4 -2Z',
    ink,
  );
  c.fill('M-12.6 -6.6L-16 -8.8L-10.8 -12Z', ink);
  c.restore();
}

/// An open smile, with its top at [y].
void _smile(Canvas c, Color ink, {double y = 123, double size = 1}) {
  final mouth = svg(
    'M-8 0C-4 1.8 4 1.8 8 0C8.4 7 4.5 11.5 0 11.5S-8.4 7 -8 0Z',
  );
  c.save();
  c.translate(100, y);
  c.scale(size);
  c.within(mouth, () {
    c.drawColor(_mouth, BlendMode.srcOver);
    c.oval(0, 11.5, 6, 4.6, _tongue);
  });
  c.drawPath(
    mouth,
    Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeJoin = StrokeJoin.round,
  );
  c.restore();
}

/// A yelp.
void _yelp(Canvas c, Color ink) {
  c.shape(
    svg(
      'M94 124C96 121 104 121 106 124C107.8 128 107.8 131 106 132'
      'C103 133.6 97 133.6 94 132C92.2 131 92.2 128 94 124Z',
    ),
    _mouth,
    _tongue,
    ink,
    1,
  );
}

/// Two rings of wool and a loose end.
void _scarf(Canvas c, Color ink, Color top, Color low) {
  c.save();
  c.translate(0, -5);
  c.shape(svg('M112 160L127 157L135 187L119 191Z'), top, low, ink);
  c.strand(
    'M116 184L132 180M115 178L130.6 174M121 191L122 196M126 190L127.4 195'
    'M131 188.6L132.6 193.4',
    ink.withValues(alpha: 0.6),
    1.2,
  );
  c.shape(
    svg(
      'M68 143C82 149 118 149 132 143C139 148 140 158 133 162'
      'C117 172 83 172 67 162C60 158 61 148 68 143Z',
    ),
    top,
    low,
    ink,
  );
  c.strand(
    'M66 153C84 164 112 165 134 152M78 151L74 164M88 153L86 167M100 154V168'
    'M112 153L114 167M122 151L126 164',
    ink.withValues(alpha: 0.45),
    1.1,
  );
  c.restore();
}

/// Rests on the shoulder: the pole runs from [hand] up behind the head.
void _umbrella(Canvas c, Offset hand, Color ink, Color top, Color low) {
  const crown = Offset(104, 4);
  final pole = crown - hand;
  for (final (color, width) in [(ink, 5.4), (const Color(0xFFD9A06B), 3.4)]) {
    c.drawLine(hand + const Offset(2, 14), crown, Vector.pen(color, width));
  }
  c.save();
  c.translate(crown.dx, crown.dy);
  c.rotate(math.atan2(pole.dx, -pole.dy) * 0.3);
  c.scale(1.2);
  c.shape(svg('M-2.4 -34L-1.4 -43H1.4L2.4 -34Z'), low, low, ink);
  c.shape(
    svg('M-92 36B-46 36 0 36 46 36 92 36C88 -16 44 -37 0 -37S-88 -16 -92 36Z'),
    Color.lerp(low, ink, 0.25)!,
    low,
    ink,
  );
  final cover = svg(
    'M-92 36C-90 -16 -44 -37 0 -37S90 -16 92 36Q69 20 46 34Q23 18 0 34'
    'Q-23 18 -46 34Q-69 20 -92 36Z',
  );
  c.shape(cover, top, low, ink, 1.2);
  c.within(cover, () {
    c.fill(
      'M-46 40C-44 0 -24 -30 0 -37C24 -30 44 0 46 40Z',
      const Color(0x2EFFFFFF),
    );
    c.strand(
      'M-46 34C-44 2 -24 -28 0 -37M46 34C44 2 24 -28 0 -37M0 34V-37',
      ink.withValues(alpha: 0.6),
      1.1,
    );
    c.strand('M-76 10C-68 -8 -52 -20 -34 -27', const Color(0x99FFFFFF), 3.4);
  });
  c.restore();
}

void _hand(Canvas c, double x, double y, Color ink, [double r = 6.2]) {
  c.shape(
    Path()..addOval(Rect.fromCircle(center: Offset(x, y), radius: r)),
    _skin,
    _skinLow,
    ink,
    1,
  );
}

/// Sweat, breath or sleep, whichever hangs in the air.
void _air(Canvas c, Mood mood) {
  switch (mood) {
    case Mood.hot:
      const ink = Color(0xFF4A86C8);
      for (final d in const [
        'M150 98C157 108 160 114 155 119C149 123 143 118 145 111Z',
        'M48 104C52 111 54 115 50 118C46 120 42 117 44 112Z',
      ]) {
        c.shape(svg(d), _white, const Color(0xFF9CCBF5), ink, 1.1);
      }
    case Mood.snow:
      const breath = Color(0xD9FFFFFF);
      c.dot(118, 136, 4, breath);
      c.dot(126, 133, 5.5, breath);
      c.dot(134, 136, 3.8, breath);
    case Mood.sleepy:
      const sleep = Color(0xE6FFFFFF);
      c.line('M169 14H182L169 29H182', sleep, 3);
      c.line('M188 -9H197L188 1H197', sleep, 2.4);
    case Mood.alarmed:
      for (final d in const [
        'M59 112C61 116 62 119 59.6 121C57 122.6 54.4 120.6 55 117.6Z',
        'M141 112C139 116 138 119 140.4 121C143 122.6 145.6 120.6 145 117.6Z',
      ]) {
        c.shape(
          svg(d),
          _white,
          const Color(0xFF9CCBF5),
          const Color(0xFF4A86C8),
          0.9,
        );
      }
    case Mood.calm || Mood.happy || Mood.rain:
  }
}
