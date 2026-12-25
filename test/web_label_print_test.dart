import 'package:flutter_test/flutter_test.dart';
import 'package:uhf_gold_shop/pages/label_layout_model.dart';
import 'package:uhf_gold_shop/services/web_label_print.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final layout in [DefaultLayouts.goldLabel(), DefaultLayouts.bullionLabel(), DefaultLayouts.gemLabel()]) {
    test('Generates ${layout.labelType} label PDF', () async {
      final bytes = await WebLabelPrint.buildPdf(layout: layout, values: {
        'weight': '3.50', 'carat': '21', 'size': '7', 'gemType': 'Diamond',
        'note1': 'ذهب', 'note2': '21', 'qr': '1234567', 'qrCode_text': '1234567',
      });
      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });
  }
}
