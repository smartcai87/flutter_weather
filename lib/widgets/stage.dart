import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../state/settings.dart';
import 'look.dart';
import 'presenter_art.dart';
import 'presenter_rive.dart';
import 'sky_state.dart';

/// Which poke the presenter is reacting to, or null once they are over it.
class Poke extends ValueNotifier<int?> {
  Poke() : super(null);

  static const lasts = Duration(milliseconds: 2400);

  var _count = 0;
  Presenter? _whom;
  Timer? _over;

  void poke(Presenter who) {
    HapticFeedback.lightImpact();
    // Everyone starts with their own first answer.
    if (who != _whom) _count = 0;
    _whom = who;
    value = _count++;
    _over?.cancel();
    _over = Timer(lasts, forget);
  }

  void forget() {
    _over?.cancel();
    value = null;
  }

  @override
  void dispose() {
    _over?.cancel();
    super.dispose();
  }
}

/// The stage handles the sky and the entrance. Each Rive artboard owns its
/// own speech, weather effects and reactions.
class Stage extends StatefulWidget {
  const Stage({
    super.key,
    required this.presenter,
    required this.look,
    required this.line,
    this.mood = Mood.calm,
    this.sky,
    this.poke,
    this.onPoke,
  });

  final Presenter presenter;
  final Look look;

  /// What is being said right now.
  final String line;
  final Mood mood;

  /// Null hides the sun and moon.
  final SkyState? sky;

  /// Set while they are reacting to a poke; a new number is a new poke.
  final int? poke;

  /// Called for a tap on the presenter, not on the wall around them.
  final VoidCallback? onPoke;

  @override
  State<Stage> createState() => _StageState();
}

class _StageState extends State<Stage> with SingleTickerProviderStateMixin {
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );
  late final _scale = _enter.drive(
    Tween(begin: .6, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack)),
  );

  @override
  void didUpdateWidget(Stage old) {
    super.didUpdateWidget(old);
    if (widget.presenter != old.presenter &&
        widget.presenter != Presenter.none &&
        !MediaQuery.disableAnimationsOf(context)) {
      _enter.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  void _tap(TapUpDetails tap) {
    final rig = widget.presenter.rig;
    if (rig == null) return;
    final frame = rig.frame(context.size!);
    final point = (tap.localPosition - frame.topLeft) / frame.width;
    if (rig.hitArea.contains(point)) widget.onPoke?.call();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final rig = widget.presenter.rig;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapUp: widget.onPoke == null || rig == null ? null : _tap,
      child: RepaintBoundary(
        child: ClipRect(
          child: TweenAnimationBuilder<SkyState>(
            tween: SkyTween(end: widget.sky ?? const SkyState()),
            duration: still ? Duration.zero : const Duration(milliseconds: 160),
            child: rig == null
                ? null
                : CustomSingleChildLayout(
                    delegate: PresenterLayout(rig),
                    child: ScaleTransition(
                      alignment: Alignment.bottomCenter,
                      scale: still ? const AlwaysStoppedAnimation(1.0) : _scale,
                      child: rig.display(
                        still: still,
                        line: widget.line,
                        mood: widget.mood,
                        poke: widget.poke,
                      ),
                    ),
                  ),
            builder: (context, sky, child) => CustomPaint(
              size: Size.infinite,
              painter: widget.sky == null
                  ? null
                  : _StagePainter(widget.look, sky),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  _StagePainter(this.look, this.sky);

  final Look look;
  final SkyState sky;
  static final _cloud = Path()
    ..moveTo(-32, 14)
    ..cubicTo(-44, 14, -44, -4, -31, -4)
    ..cubicTo(-30, -20, -8, -24, -2, -11)
    ..cubicTo(6, -20, 23, -14, 21, -2)
    ..cubicTo(38, -4, 40, 14, 28, 14)
    ..close();

  /// The sun or moon on its way across, and clouds coming in over it.
  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final up =
        (sky.sunHeight.abs() / 0.12).clamp(0.0, 1.0) *
        ((0.8 - sky.clouds) / 0.25).clamp(0.0, 1.0);
    final day = sky.sunHeight >= 0;
    final r = (size.shortestSide * (day ? 0.12 : 0.08)).clamp(14.0, 38.0);
    if (up > 0.01) {
      canvas.drawCircle(
        Offset(
          size.width * (0.1 + 0.8 * sky.sunPath),
          r + 4 + (1 - math.sin(sky.sunPath * math.pi)) * size.height * 0.5,
        ),
        r,
        Paint()
          ..color = (day ? const Color(0xFFFAC775) : const Color(0xFFFFF3D6))
              .withValues(alpha: up),
      );
    }

    final cloud = Color.lerp(const Color(0xFFFFFFFF), look.tint, look.night)!;
    final strength = 0.8 - 0.5 * look.night;
    void drift(double from, Offset at, double scale) {
      final a = ((sky.clouds - from) / 0.2).clamp(0.0, 1.0) * strength;
      if (a < 0.01) return;
      canvas.save();
      canvas.translate(at.dx * size.width, at.dy * size.height + 14 * scale);
      canvas.scale(scale);
      canvas.drawPath(_cloud, Paint()..color = cloud.withValues(alpha: a));
      canvas.restore();
    }

    final s = (size.shortestSide / 300).clamp(0.6, 1.3);
    drift(0.25, const Offset(0.17, 0.2), 1.1 * s);
    drift(0.6, const Offset(0.87, 0.06), 0.9 * s);
  }

  @override
  bool shouldRepaint(_StagePainter old) => old.look != look || old.sky != sky;
}

/// A presenter's head in a round frame, for choosing between them.
class PresenterFace extends StatelessWidget {
  const PresenterFace(this.presenter, {super.key, required this.size});

  final Presenter presenter;
  final double size;

  @override
  Widget build(BuildContext context) {
    final rig = presenter.rig;
    if (rig == null) return const SizedBox.shrink();
    return ClipOval(
      child: ColoredBox(
        color: Look.of(presenter).room,
        child: Image.asset(
          rig.portrait,
          width: size,
          height: size,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
