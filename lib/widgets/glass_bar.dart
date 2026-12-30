import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import 'look.dart';

/// Cities and settings, in the top corner.
///
/// On iOS this is a real SwiftUI view (`ios/Runner/GlassBar.swift`), so the
/// buttons are Apple's own Liquid Glass and follow the system's settings for
/// contrast and transparency. Elsewhere, and in tests, it is drawn here.
class GlassBar extends StatefulWidget {
  const GlassBar({
    super.key,
    required this.dark,
    required this.onCities,
    required this.onSettings,
  });

  static const size = Size(104, 48);

  /// Whether what is behind it is dark, so the icons should be light.
  final bool dark;
  final VoidCallback onCities;
  final VoidCallback onSettings;

  @override
  State<GlassBar> createState() => _GlassBarState();
}

class _GlassBarState extends State<GlassBar> {
  MethodChannel? _channel;
  String? _locale;

  Map<String, Object> _params(AppLocalizations l) => {
    'dark': widget.dark,
    'citiesLabel': l.cities,
    'settingsLabel': l.settings,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l = AppLocalizations.of(context);
    if (_locale != l.localeName) {
      _locale = l.localeName;
      _channel?.invokeMethod<void>('update', _params(l));
    }
  }

  @override
  void didUpdateWidget(GlassBar old) {
    super.didUpdateWidget(old);
    if (old.dark != widget.dark) {
      _channel?.invokeMethod<void>(
        'update',
        _params(AppLocalizations.of(context)),
      );
    }
  }

  void _created(int id) {
    _channel = MethodChannel('flutter_weather/glass_bar_$id')
      ..setMethodCallHandler((call) async {
        if (call.method == 'cities') widget.onCities();
        if (call.method == 'settings') widget.onSettings();
      });
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SizedBox.fromSize(
      size: GlassBar.size,
      child: defaultTargetPlatform == TargetPlatform.iOS
          ? UiKitView(
              viewType: 'flutter_weather/glass_bar',
              creationParams: _params(l),
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: _created,
            )
          : DecoratedBox(
              decoration: const ShapeDecoration(
                color: Color(0x33808080),
                shape: StadiumBorder(),
              ),
              child: Row(
                children: [
                  _button(
                    CupertinoIcons.list_bullet,
                    l.cities,
                    widget.onCities,
                  ),
                  _button(CupertinoIcons.gear, l.settings, widget.onSettings),
                ],
              ),
            ),
    );
  }

  Widget _button(IconData icon, String label, VoidCallback onPressed) =>
      Expanded(
        child: Semantics(
          label: label,
          child: CupertinoButton(
            padding: EdgeInsets.zero,
            onPressed: onPressed,
            child: Icon(
              icon,
              color: widget.dark ? Ink.strong : const Color(0xFF111111),
              size: 22,
            ),
          ),
        ),
      );
}
