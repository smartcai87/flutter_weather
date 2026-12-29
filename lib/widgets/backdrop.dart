import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import 'look.dart';
import 'sky_state.dart';

/// The room's wall, with whatever is falling outside drawn on it. Only asks
/// for frames while something is actually falling.
class Backdrop extends StatefulWidget {
  const Backdrop({super.key, required this.look, required this.sky});

  final Look look;
  final SkyState sky;

  @override
  State<Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<Backdrop>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((t) {
    _seconds.value = t.inMicroseconds / Duration.microsecondsPerSecond;
  });
  final _seconds = ValueNotifier<double>(0);
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(Backdrop old) {
    super.didUpdateWidget(old);
    _sync();
  }

  void _sync() {
    final run = widget.sky.isMoving && !_still;
    if (run && !_ticker.isActive) _ticker.start();
    if (!run && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder<SkyState>(
      tween: SkyTween(end: widget.sky),
      duration: _still ? Duration.zero : const Duration(milliseconds: 400),
      builder: (context, sky, _) => CustomPaint(
        size: Size.infinite,
        painter: _Falling(widget.look, sky, _seconds),
      ),
    ),
  );
}

class _Falling extends CustomPainter {
  _Falling(this.look, this.sky, this.seconds) : super(repaint: seconds);

  final Look look;
  final SkyState sky;
  final ValueNotifier<double> seconds;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    canvas.drawColor(look.room, BlendMode.src);
    if (sky.rain > 0.01) _rain(canvas, size);
    if (sky.snow > 0.01) _snow(canvas, size);
  }

  void _rain(Canvas canvas, Size size) {
    final random = math.Random(3);
    final count = (90 * sky.rain).round();
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.6;
    for (var i = 0; i < count; i++) {
      final depth = 0.5 + random.nextDouble() * 0.5;
      final length = 14.0 * depth + 8 * sky.rain;
      final span = size.height + length * 2;
      final y =
          (random.nextDouble() * span +
                  seconds.value * 700 * depth * (0.7 + 0.3 * sky.rain)) %
              span -
          length;
      final x = random.nextDouble() * (size.width + 60) - y * 0.06;
      paint.color = look.soft.withValues(alpha: 0.22 * depth);
      canvas.drawLine(
        Offset(x, y),
        Offset(x - length * 0.06, y + length),
        paint,
      );
    }
  }

  void _snow(Canvas canvas, Size size) {
    final random = math.Random(5);
    final count = (80 * sky.snow).round();
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final depth = 0.35 + random.nextDouble() * 0.65;
      final phase = random.nextDouble() * math.pi * 2;
      final span = size.height + 20;
      final y =
          (random.nextDouble() * span + seconds.value * 46 * depth) % span - 10;
      final x =
          random.nextDouble() * size.width +
          math.sin(seconds.value * 0.6 + phase) * 14 * depth;
      // White reads as snow by day; at night it must not fight white text.
      paint.color = Color.fromRGBO(
        255,
        255,
        255,
        (0.85 - 0.5 * look.night) * depth,
      );
      canvas.drawCircle(Offset(x, y), 3.4 * depth, paint);
    }
  }

  @override
  bool shouldRepaint(_Falling old) => old.look != look || old.sky != sky;
}
