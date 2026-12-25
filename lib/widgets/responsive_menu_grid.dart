import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Preserves the phone grid while keeping desktop web buttons a practical size.
/// Place inside a vertical scroll view when the available height is limited.
class ResponsiveMenuGrid extends StatelessWidget {
  const ResponsiveMenuGrid({
    super.key,
    required this.children,
    this.mobileColumns = 2,
    this.mobileAspectRatio = 1,
    this.spacing = 12,
    this.desktopExtent = 100,
  });

  final List<Widget> children;
  final int mobileColumns;
  final double mobileAspectRatio;
  final double spacing;
  final double desktopExtent;

  @visibleForTesting
  static bool usesDesktopLayout({required bool isWeb, required double width}) =>
      isWeb && width >= 900;

  @visibleForTesting
  static int desktopColumns(double availableWidth) =>
      (availableWidth / 260).floor().clamp(2, 4);

  @override
  Widget build(BuildContext context) {
    final desktop = usesDesktopLayout(
      isWeb: kIsWeb,
      width: MediaQuery.sizeOf(context).width,
    );
    if (!desktop) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: mobileColumns,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: mobileAspectRatio,
        children: children,
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1120),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = desktopColumns(constraints.maxWidth);
            return GridView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                mainAxisExtent: desktopExtent,
              ),
              children: children,
            );
          },
        ),
      ),
    );
  }
}
