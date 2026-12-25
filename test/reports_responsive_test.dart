import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uhf_gold_shop/pages/reports_page.dart';

void main() {
  for (final size in const [Size(320, 568), Size(768, 600), Size(1440, 900)]) {
    testWidgets('Reports remain accessible at ${size.width} pixels',
        (tester) async {
      SharedPreferences.setMockInitialValues({'languageCode': 'ar'});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: ReportsPage()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('الرصيد العام'));
      await tester.pumpAndSettle();
      expect(find.text('الرصيد العام').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
