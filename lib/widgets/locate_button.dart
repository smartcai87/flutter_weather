import 'package:cupertino_ui/cupertino_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/native.dart';
import '../state/app_model.dart';
import 'look.dart';

/// "Use my location", with its waiting state and its two ways to fail.
class LocateButton extends StatefulWidget {
  const LocateButton({super.key, required this.model, this.fill, this.onFound});

  final AppModel model;

  /// The button's colour; without one it is plain text.
  final Color? fill;
  final VoidCallback? onFound;

  @override
  State<LocateButton> createState() => _LocateButtonState();
}

class _LocateButtonState extends State<LocateButton> {
  bool _busy = false;

  Future<void> _locate() async {
    setState(() => _busy = true);
    try {
      await widget.model.locate();
      if (mounted) widget.onFound?.call();
    } on LocationException catch (e) {
      if (mounted) _explain(e.reason);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _explain(LocationFailure reason) {
    final l = AppLocalizations.of(context);
    final denied = reason == LocationFailure.denied;
    showCupertinoDialog<void>(
      context: context,
      builder: (dialog) => CupertinoAlertDialog(
        content: Text(denied ? l.locationDenied : l.locationFailed),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.pop(dialog),
            child: Text(l.cancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.pop(dialog);
              denied ? widget.model.native.openSettings() : _locate();
            },
            child: Text(denied ? l.openSettings : l.retry),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fill = widget.fill;
    final color = fill == null
        ? CupertinoTheme.of(context).primaryColor
        : Ink.strong;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox.square(
          dimension: 22,
          child: _busy
              ? CupertinoActivityIndicator(color: color)
              : Icon(CupertinoIcons.location_fill, size: 19, color: color),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(l.useMyLocation, style: Ink.title.copyWith(color: color)),
        ),
      ],
    );
    final onPressed = _busy ? null : _locate;
    return fill != null
        ? CupertinoButton(
            color: fill,
            disabledColor: fill,
            borderRadius: BorderRadius.circular(100),
            onPressed: onPressed,
            child: child,
          )
        : CupertinoButton(onPressed: onPressed, child: child);
  }
}
