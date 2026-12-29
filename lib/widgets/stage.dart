import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../state/settings.dart';
import 'look.dart';
import 'presenter_art.dart';
import 'sky_state.dart';
import 'vector.dart';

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

/// The presenter on the desk, with the sun or moon going past. Blinks now
/// and then, and talks for a moment whenever [line] changes. Nothing runs in
/// between, so an open screen costs no battery.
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

class _StageState extends State<Stage> with TickerProviderStateMixin {
  late final _blink = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 170),
  );
  late final _talk = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
    value: 1,
  );
  late final _flinch = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
    value: 1,
  );
  final _random = math.Random();
  Timer? _next;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
    _next?.cancel();
    if (!_still) _scheduleBlink();
  }

  void _scheduleBlink() {
    _next = Timer(Duration(milliseconds: 2600 + _random.nextInt(3600)), () {
      if (!mounted) return;
      // Off screen, or behind a sheet, nobody would see it.
      if (TickerMode.valuesOf(context).enabled) _blink.forward(from: 0);
      _scheduleBlink();
    });
  }

  @override
  void didUpdateWidget(Stage old) {
    super.didUpdateWidget(old);
    if (_still) return;
    if (old.presenter != widget.presenter) _enter.forward(from: 0);
    if (widget.poke != null && old.poke != widget.poke) {
      _flinch.forward(from: 0);
    }
    if (old.line != widget.line && !_talk.isAnimating) _talk.forward(from: 0);
  }

  @override
  void dispose() {
    _next?.cancel();
    _blink.dispose();
    _talk.dispose();
    _enter.dispose();
    _flinch.dispose();
    super.dispose();
  }

  void _tap(TapUpDetails tap) {
    final size = context.size!;
    final scale = _StagePainter.scaleIn(size);
    final figure = Rect.fromLTRB(
      size.width / 2 - PresenterArt.width / 2 * scale,
      size.height - PresenterArt.desk * scale,
      size.width / 2 + PresenterArt.width / 2 * scale,
      size.height,
    );
    if (figure.contains(tap.localPosition)) widget.onPoke!();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTapUp: widget.onPoke == null ? null : _tap,
    child: _picture(context),
  );

  Widget _picture(BuildContext context) => RepaintBoundary(
    child: ClipRect(
      child: TweenAnimationBuilder<SkyState>(
        tween: SkyTween(end: widget.sky ?? const SkyState()),
        duration: _still ? Duration.zero : const Duration(milliseconds: 160),
        builder: (context, sky, _) => CustomPaint(
          size: Size.infinite,
          painter: _StagePainter(
            presenter: widget.presenter,
            look: widget.look,
            mood: widget.mood,
            sky: widget.sky == null ? null : sky,
            blink: _blink,
            talk: _talk,
            enter: _enter,
            flinch: _flinch,
            poked: widget.poke != null,
          ),
        ),
      ),
    ),
  );
}

class _StagePainter extends CustomPainter {
  _StagePainter({
    required this.presenter,
    required this.look,
    required this.mood,
    required this.sky,
    required this.blink,
    required this.talk,
    required this.enter,
    required this.flinch,
    required this.poked,
  }) : super(repaint: Listenable.merge([blink, talk, enter, flinch]));

  final Presenter presenter;
  final Look look;
  final Mood mood;
  final SkyState? sky;
  final Animation<double> blink;
  final Animation<double> talk;
  final Animation<double> enter;
  final Animation<double> flinch;
  final bool poked;

  /// No bigger than this, so a shorter line doesn't make them grow.
  static double scaleIn(Size size) => math.min(
    1.25,
    math.min(
      size.height / PresenterArt.height,
      size.width / PresenterArt.width,
    ),
  );

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    if (sky case final sky?) _light(canvas, size, sky);
    if (presenter == Presenter.none) return;

    final scale = scaleIn(size);
    // Pops up on arrival, a little past the mark and back, and bobs along
    // with what is being said. The feet stay where they are.
    final pop = 0.6 + 0.4 * Curves.easeOutBack.transform(enter.value);
    final bob = talk.isAnimating
        ? 0.012 * math.sin(talk.value * math.pi * 9) * (1 - talk.value)
        : 0.0;
    // Squashed by a poke, then springs back.
    final t = flinch.value;
    final squash = 0.13 * math.cos(t * math.pi * 3) * math.pow(1 - t, 2) - bob;
    canvas.save();
    canvas.translate(size.width / 2, size.height);
    canvas.scale(scale * pop * (1 + squash * 0.7), scale * pop * (1 - squash));
    canvas.translate(-PresenterArt.width / 2, -PresenterArt.desk);
    PresenterArt.paint(
      canvas,
      presenter,
      mood: mood,
      open: blink.isAnimating ? (blink.value * 2 - 1).abs() : 1,
      talking: talk.isAnimating && math.sin(talk.value * math.pi * 9) > 0,
      poked: poked,
    );
    canvas.restore();
  }

  /// The sun or moon on its way across, and clouds coming in over it.
  void _light(Canvas canvas, Size size, SkyState sky) {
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
      canvas.fill(
        'M-32 14C-44 14 -44 -4 -31 -4C-30 -20 -8 -24 -2 -11'
        'C6 -20 23 -14 21 -2C38 -4 40 14 28 14Z',
        cloud.withValues(alpha: a),
      );
      canvas.restore();
    }

    final s = (size.shortestSide / 300).clamp(0.6, 1.3);
    drift(0.25, const Offset(0.17, 0.2), 1.1 * s);
    drift(0.6, const Offset(0.87, 0.06), 0.9 * s);
  }

  @override
  bool shouldRepaint(_StagePainter old) =>
      old.presenter != presenter ||
      old.look != look ||
      old.mood != mood ||
      old.poked != poked ||
      old.sky != sky;
}

/// A presenter's head in a round frame, for choosing between them.
class PresenterFace extends StatelessWidget {
  const PresenterFace(this.presenter, {super.key, required this.size});

  final Presenter presenter;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: CustomPaint(
      size: Size.square(size),
      painter: _FacePainter(presenter),
    ),
  );
}

class _FacePainter extends CustomPainter {
  _FacePainter(this.presenter);

  final Presenter presenter;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(Look.of(presenter).room, BlendMode.src);
    canvas.scale(size.width / 176);
    canvas.translate(-32, 6);
    PresenterArt.paint(canvas, presenter);
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.presenter != presenter;
}
