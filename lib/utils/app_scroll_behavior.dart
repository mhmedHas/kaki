import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Keeps Flutter's platform scrolling behavior and enables mouse dragging
/// for scrollable content in the browser.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        ...super.dragDevices,
        if (kIsWeb) PointerDeviceKind.mouse,
      };
}
