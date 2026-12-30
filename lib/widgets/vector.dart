import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// Draws shapes written as SVG path data, so a drawing stays a few short
/// strings instead of an image per size and mood.
extension Vector on Canvas {
  void fill(String path, Color color) =>
      drawPath(svg(path), Paint()..color = color);

  void line(String path, Color color, double width) =>
      drawPath(svg(path), pen(color, width));

  void dot(double x, double y, double r, Color color) =>
      drawCircle(Offset(x, y), r, Paint()..color = color);

  void oval(double x, double y, double rx, double ry, Color color) => drawOval(
    Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    Paint()..color = color,
  );

  /// A drawn shape: colour running from [top] to [bottom], then its outline.
  void shape(
    Path path,
    Color top,
    Color bottom,
    Color ink, [
    double width = 1.05,
  ]) {
    final box = path.getBounds();
    drawPath(
      path,
      Paint()
        ..shader = ui.Gradient.linear(box.topCenter, box.bottomCenter, [
          top,
          bottom,
        ]),
    );
    if (width > 0) drawPath(path, pen(ink, width));
  }

  /// Lets [draw] mark only what is inside [path].
  void within(Path path, void Function() draw) {
    save();
    clipPath(path);
    draw();
    restore();
  }

  /// Pen strokes that thin out towards their ends; with [flick], only towards
  /// the last one, as a lock of hair does.
  void strand(String path, Color color, double width, {bool flick = false}) =>
      drawPath(
        _strands[(path, width, flick)] ??= _taper(svg(path), width, flick),
        Paint()..color = color,
      );

  static Paint pen(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
}

final _strands = <(String, double, bool), Path>{};

Path _taper(Path path, double width, bool flick) {
  final out = Path();
  for (final m in path.computeMetrics()) {
    final steps = math.max(12, m.length.ceil());
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final at = m.getTangentForOffset(m.length * t)!;
      final w = width / 2 * math.sqrt(flick ? 1 - t : 4 * t * (1 - t));
      final side = Offset(-at.vector.dy, at.vector.dx) * w;
      left.add(at.position + side);
      right.add(at.position - side);
    }
    out.addPolygon([...left, ...right.reversed], true);
  }
  return out;
}

final _cache = <String, Path>{};
final _token = RegExp(r'[MLHVCSQBZ]|-?\d*\.?\d+');

/// The shape [data] describes.
Path svg(String data) => _cache[data] ??= _parse(data);

/// The absolute commands only: M L H V C S Q Z. And one that SVG lacks: B goes
/// to a point by way of a round bump, for clouds and frills. The bump is on the
/// outside when the shape is drawn clockwise.
Path _parse(String data) {
  final tokens = [for (final m in _token.allMatches(data)) m[0]!];
  final path = Path();
  var i = 0;
  var x = 0.0, y = 0.0; // The pen.
  var cx = 0.0, cy = 0.0; // The last curve's second handle, for S.
  var command = '';
  double next() => double.parse(tokens[i++]);
  while (i < tokens.length) {
    if (tokens[i].contains(RegExp('[A-Z]'))) command = tokens[i++];
    switch (command) {
      case 'M':
        path.moveTo(x = next(), y = next());
        command = 'L'; // Further pairs are lines.
      case 'L':
        path.lineTo(x = next(), y = next());
      case 'H':
        path.lineTo(x = next(), y);
      case 'V':
        path.lineTo(x, y = next());
      case 'C' || 'S':
        final x1 = command == 'C' ? next() : 2 * x - cx;
        final y1 = command == 'C' ? next() : 2 * y - cy;
        path.cubicTo(x1, y1, cx = next(), cy = next(), x = next(), y = next());
        continue;
      case 'Q':
        path.quadraticBezierTo(next(), next(), x = next(), y = next());
      case 'B':
        final to = Offset(next(), next());
        path.arcToPoint(
          to,
          radius: Radius.circular((to - Offset(x, y)).distance * 0.58),
        );
        (x, y) = (to.dx, to.dy);
      case 'Z':
        path.close();
      default:
        throw FormatException('Unknown path command', data);
    }
    cx = x;
    cy = y;
  }
  return path;
}
