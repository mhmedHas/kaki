import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uhf_gold_shop/pages/daily_transactions_page.dart';
import 'package:uhf_gold_shop/widgets/responsive_menu_grid.dart';

void main() {
  test('Desktop sizing applies only to wide web viewports', () {
    expect(ResponsiveMenuGrid.usesDesktopLayout(isWeb: true, width: 899), false);
    expect(ResponsiveMenuGrid.usesDesktopLayout(isWeb: false, width: 1440), false);
    expect(ResponsiveMenuGrid.usesDesktopLayout(isWeb: true, width: 1440), true);
    expect(ResponsiveMenuGrid.desktopColumns(840), 3);
    expect(ResponsiveMenuGrid.desktopColumns(1120), 4);
  });

  testWidgets('Daily menu remains scrollable on a phone', (tester) async {
    SharedPreferences.setMockInitialValues({'languageCode': 'ar'});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MaterialApp(home: DailyTransactionsPage()));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('المرتجعات'));
    await tester.pumpAndSettle();
    expect(find.text('المرتجعات').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
