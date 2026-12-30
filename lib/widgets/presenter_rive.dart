import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:rive/rive.dart' as rive;

import '../state/settings.dart';
import 'presenter_art.dart';

/// Artboards share a 540 × 540 frame, with soles at y = 510. Nori's tail
/// extends to the right, so her face needs a small horizontal adjustment.
enum PresenterRig {
  nori(
    'Dafeiyu',
    'tool/dafeiyu_preview/dafeiyu.riv',
    hitArea: Rect.fromLTRB(.13, .05, .94, .95),
    offset: .055,
  ),
  paige(
    'Paige',
    'tool/paige_rive/paige.riv',
    hitArea: Rect.fromLTRB(.2, .05, .8, .95),
  ),
  puff(
    'Puff',
    'tool/puff_rive/puff.riv',
    hitArea: Rect.fromLTRB(.16, .06, .85, .95),
  );

  const PresenterRig(
    this.artboard,
    this.asset, {
    required this.hitArea,
    this.offset = 0,
  });

  final String artboard;
  final String asset;
  final Rect hitArea;
  final double offset;
  String get still => 'assets/${artboard.toLowerCase()}.png';
  String get portrait => 'assets/${artboard.toLowerCase()}_face.png';

  Rect frame(Size size) {
    final side = math.min(350.0, size.shortestSide);
    return Rect.fromLTWH(
      (size.width - side) / 2 + side * offset,
      size.height - side * .956,
      side,
      side,
    );
  }
}

extension PresenterAnimation on Presenter {
  PresenterRig? get rig => switch (this) {
    Presenter.nori => PresenterRig.nori,
    Presenter.paige => PresenterRig.paige,
    Presenter.puff => PresenterRig.puff,
    Presenter.none => null,
  };
}

/// Both the app and WidgetKit's image exporter use this controller.
final class PresenterController extends rive.RiveWidgetController {
  PresenterController(super.file, this.rig)
    : super(
        artboardSelector: rive.ArtboardNamed(rig.artboard),
        stateMachineSelector: const rive.StateMachineNamed('Weather'),
      );

  final PresenterRig rig;

  // The authored state machines use named inputs, with no bound view model.
  // ignore: deprecated_member_use
  late final _talk = stateMachine.trigger('Talk')!;
  // ignore: deprecated_member_use
  late final _poke = stateMachine.trigger('Poke')!;
  // ignore: deprecated_member_use
  late final _wake = stateMachine.trigger('Wake')!;
  late final _weather = {
    for (final name in [
      'Rain',
      'Sleepy',
      if (rig != PresenterRig.nori) ...['Snow', 'Hot', 'Clear', 'Storm'],
    ])
      // ignore: deprecated_member_use
      name: stateMachine.boolean(name)!,
  };

  // Count active animation time so a paused ticker cannot cut off speech.
  static const _awakeSeconds = 7.0;
  bool _night = false;
  double _remaining = 0;

  void talk() {
    if (_night) {
      _weather['Sleepy']!.value = false;
      _remaining = _awakeSeconds;
    }
    _talk.fire();
  }

  void poke() {
    if (!_night) {
      _poke.fire();
      return;
    }
    // The daytime reaction smiles with eyes shut. At night, open them wide.
    _wake.fire();
    talk();
  }

  @override
  bool advance(double elapsedSeconds) {
    if (_remaining > 0) {
      _remaining -= elapsedSeconds;
      if (_remaining <= 0) _weather['Sleepy']!.value = true;
    }
    return super.advance(elapsedSeconds);
  }

  void setWeather(Mood mood) {
    _weather['Rain']!.value = mood == Mood.rain || mood == Mood.alarmed;
    _weather['Storm']?.value = mood == Mood.alarmed;
    _weather['Snow']?.value = mood == Mood.snow;
    _weather['Hot']?.value = mood == Mood.hot;
    _weather['Clear']?.value = mood == Mood.happy;
    final night = mood == Mood.sleepy;
    if (_night != night) {
      _night = night;
      _remaining = 0;
      _weather['Sleepy']!.value = night;
    }
  }

  @override
  void dispose() {
    _talk.dispose();
    _poke.dispose();
    _wake.dispose();
    for (final input in _weather.values) {
      input.dispose();
    }
    super.dispose();
  }
}

class PresenterLayout extends SingleChildLayoutDelegate {
  const PresenterLayout(this.rig);
  final PresenterRig rig;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      BoxConstraints.tight(rig.frame(constraints.biggest).size);

  @override
  Offset getPositionForChild(Size size, Size childSize) =>
      rig.frame(size).topLeft;

  @override
  bool shouldRelayout(PresenterLayout oldDelegate) => rig != oldDelegate.rig;
}

class RivePresenter extends StatefulWidget {
  RivePresenter({
    required this.rig,
    required this.line,
    required this.mood,
    required this.poke,
  }) : super(key: ValueKey(rig));

  final PresenterRig rig;
  final String line;
  final Mood mood;
  final int? poke;

  @override
  State<RivePresenter> createState() => _RivePresenterState();
}

class _RivePresenterState extends State<RivePresenter> {
  PresenterController? _controller;
  rive.File? _file;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await rive.File.asset(
        widget.rig.asset,
        riveFactory: rive.Factory.flutter,
      );
      if (file == null) throw StateError('Failed to decode presenter');
      if (!mounted) {
        file.dispose();
        return;
      }
      _file = file;
      final controller = PresenterController(file, widget.rig)
        ..setWeather(widget.mood);
      if (widget.poke != null) {
        controller.poke();
      } else if (widget.line.isNotEmpty && widget.mood != Mood.sleepy) {
        controller.talk();
      }
      setState(() => _controller = controller);
    } catch (error) {
      debugPrint('Using the still presenter: $error');
    }
  }

  @override
  void didUpdateWidget(RivePresenter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mood != widget.mood) _controller?.setWeather(widget.mood);
    if (widget.poke != null && oldWidget.poke != widget.poke) {
      _controller?.poke();
    } else if (widget.line != oldWidget.line &&
        widget.line.isNotEmpty &&
        !(oldWidget.poke != null && widget.mood == Mood.sleepy)) {
      _controller?.talk();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _file?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return widget.rig.restingPose();
    }
    return IgnorePointer(
      child: rive.RiveWidget(controller: controller, keyboardFocus: false),
    );
  }
}

extension RigDisplay on PresenterRig {
  Widget restingPose() => Image.asset(still, excludeFromSemantics: true);

  Widget display({
    required String line,
    required Mood mood,
    required int? poke,
    required bool still,
  }) {
    if (still || !rive.RiveNative.isInitialized) return restingPose();
    return RivePresenter(rig: this, line: line, mood: mood, poke: poke);
  }
}
