import 'dart:async';
import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/forecast.dart';
import '../utils/conditions.dart';
import '../utils/fmt.dart';
import 'look.dart';
import 'sky_state.dart';

/// The front of the desk: a day as one line, bright while the sun is up, with
/// the rain standing on it. Drag along it and [onPeek] moves the whole screen,
/// presenter included, to that hour; let go and it returns to now.
class TimeStrip extends StatefulWidget {
  const TimeStrip({
    super.key,
    required this.forecast,
    required this.hours,
    required this.now,
    required this.fmt,
    required this.tint,
    required this.peek,
    required this.onPeek,
  });

  final Forecast forecast;
  final List<Moment> hours;
  final DateTime now;
  final Fmt fmt;
  final Color tint;
  final DateTime? peek;
  final ValueChanged<DateTime?> onPeek;

  static const height = 98.0;

  @override
  State<TimeStrip> createState() => _TimeStripState();
}

class _TimeStripState extends State<TimeStrip> {
  /// Always running while peeking, so no lost touch can strand the screen in
  /// another hour. iOS drops the end of a drag begun as the app opens.
  Timer? _release;
  int? _lastHour;

  @override
  void dispose() {
    if (_release?.isActive ?? false) {
      _release!.cancel();
      final onPeek = widget.onPeek;
      scheduleMicrotask(() => onPeek(null));
    }
    super.dispose();
  }

  void _releaseAfter(Duration wait) {
    _release?.cancel();
    _release = Timer(wait, () => widget.onPeek(null));
  }

  void _touch(double dx, double width) {
    _releaseAfter(const Duration(seconds: 10));
    final first = widget.hours.first.time;
    final span = widget.hours.last.time.difference(first);
    final part = ((dx - _Strip.inset) / (width - _Strip.inset * 2)).clamp(
      0.0,
      1.0,
    );
    var time = first.add(span * part);
    if (time.isBefore(widget.now) && first.isBefore(widget.now)) {
      time = widget.now;
    }
    final hour = widget.forecast.local(time).hour;
    if (_lastHour != null && _lastHour != hour) HapticFeedback.selectionClick();
    _lastHour = hour;
    widget.onPeek(time);
  }

  void _letGo() {
    _lastHour = null;
    if (_release?.isActive ?? false) {
      _releaseAfter(const Duration(milliseconds: 900));
    }
  }

  /// VoiceOver steps an hour at a time and stays there.
  void _step(int by) {
    _release?.cancel();
    final hours = widget.hours;
    final at = widget.peek ?? hours.first.time;
    var i = hours.lastIndexWhere((h) => !h.time.isAfter(at));
    i = (i + by).clamp(0, hours.length - 1);
    widget.onPeek(
      i == 0 && !hours.first.time.isAfter(widget.now) ? null : hours[i].time,
    );
  }

  String _spoken(AppLocalizations l, DateTime? time) {
    final m = time == null
        ? widget.forecast.now(widget.now)
        : widget.forecast.at(time);
    final when = time == null
        ? l.now
        : widget.fmt.hour(widget.forecast.local(time));
    return '$when, ${widget.fmt.temp(m.temp)}, '
        '${Condition.of(m.code).label(l)}';
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        return Semantics(
          slider: true,
          label: l.next24Hours,
          value: _spoken(l, widget.peek),
          increasedValue: _spoken(l, widget.peek),
          decreasedValue: _spoken(l, widget.peek),
          onIncrease: () => _step(1),
          onDecrease: () => _step(-1),
          // The recogniser decides who owns a drag, the listener when it is over:
          // a recogniser waits for every finger it has seen, even a lost one.
          child: Listener(
            onPointerUp: (_) => _letGo(),
            onPointerCancel: (_) => _letGo(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => _touch(d.localPosition.dx, width),
              onTapCancel: _letGo,
              onHorizontalDragStart: (d) => _touch(d.localPosition.dx, width),
              onHorizontalDragUpdate: (d) => _touch(d.localPosition.dx, width),
              child: CustomPaint(
                size: Size(width, TimeStrip.height),
                painter: _Strip(
                  forecast: widget.forecast,
                  hours: widget.hours,
                  fmt: widget.fmt,
                  tint: widget.tint,
                  handle: widget.peek ?? widget.now,
                  held: widget.peek != null,
                  scaler: MediaQuery.textScalerOf(context)
                      .clamp(maxScaleFactor: 1.3),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Strip extends CustomPainter {
  _Strip({
    required this.forecast,
    required this.hours,
    required this.fmt,
    required this.tint,
    required this.handle,
    required this.held,
    required this.scaler,
  });

  static const inset = 10.0;
  static const _line = 44.0;
  static const _rainHeight = 28.0;

  final Forecast forecast;
  final List<Moment> hours;
  final Fmt fmt;
  final Color tint;
  final DateTime handle;
  final bool held;
  final TextScaler scaler;

  @override
  void paint(Canvas canvas, Size size) {
    final start = hours.first.time;
    final total = hours.last.time.difference(start).inSeconds;
    final usable = size.width - inset * 2;
    double x(DateTime t) =>
        inset + usable * (t.difference(start).inSeconds / total);

    // Rain: height is the amount, opacity the chance. Each bar fills the hour
    // it falls in.
    final slot = usable / (hours.length - 1);
    for (final h in hours.take(hours.length - 1)) {
      if (h.precip < 0.05) continue;
      final amount = math.sqrt((h.precip / 5).clamp(0.0, 1.0));
      final bar = math.max(3.0, amount * _rainHeight);
      canvas.drawRect(
        Rect.fromLTWH(
          x(h.time) + slot * 0.15,
          _line - 5 - bar,
          slot * 0.7,
          bar,
        ),
        Paint()
          ..color = tint.withValues(alpha: 0.3 + 0.7 * (h.precipChance / 100)),
      );
    }

    // Day and night, in steps fine enough to put sunrise where it belongs.
    const step = Duration(minutes: 10);
    bool light(DateTime t) => SkyState.sunAt(forecast, t).$1 >= 0;
    var from = start;
    for (
      var t = start.add(step);
      from.isBefore(hours.last.time);
      t = t.add(step)
    ) {
      final ends = !t.isBefore(hours.last.time);
      if (!ends && light(t) == light(from)) continue;
      final to = ends ? hours.last.time : t;
      canvas.drawRect(
        Rect.fromLTRB(x(from), _line - 1.5, x(to), _line + 1.5),
        Paint()..color = light(from) ? tint : tint.withValues(alpha: 0.32),
      );
      from = to;
    }

    // The clock underneath, on the local 6-hour marks, with the temperature.
    for (final h in hours) {
      final local = forecast.local(h.time);
      if (local.hour % 6 != 0 || local.minute != 0) continue;
      final at = _text(
        canvas,
        size,
        fmt.hourTick(local),
        Offset(x(h.time), _line + 13),
        tint,
      );
      _text(canvas, size, fmt.temp(h.temp), Offset(x(h.time), at), Ink.strong);
    }

    final hx = x(handle).clamp(inset, size.width - inset);
    if (held) {
      canvas.drawLine(
        Offset(hx, 4),
        Offset(hx, _line),
        Paint()
          ..color = Ink.strong
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(
      Offset(hx, _line),
      held ? 11 : 8,
      Paint()..color = Ink.strong,
    );
  }

  /// Returns where the next line starts.
  double _text(Canvas canvas, Size size, String text, Offset at, Color color) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: Ink.label.copyWith(fontSize: 13, height: 1.2, color: color),
      ),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final dx = (at.dx - painter.width / 2).clamp(
      0.0,
      math.max(0.0, size.width - painter.width),
    );
    painter.paint(canvas, Offset(dx.toDouble(), at.dy));
    final bottom = at.dy + painter.height;
    painter.dispose();
    return bottom + 2;
  }

  @override
  bool shouldRepaint(_Strip old) =>
      old.handle != handle ||
      old.held != held ||
      old.hours != hours ||
      old.forecast != forecast ||
      old.tint != tint ||
      old.scaler != scaler ||
      old.fmt.settings != fmt.settings ||
      old.fmt.uses24Hours != fmt.uses24Hours;
}
