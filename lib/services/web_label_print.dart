import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:barcode/barcode.dart' as barcode;
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../pages/label_layout_model.dart';

/// Opens the browser's print flow using the saved label dimensions.
class WebLabelPrint {
  static Future<bool> printLabel({
    required LabelLayout layout,
    required Map<String, String> values,
    String? logoBase64,
  }) {
    return Printing.layoutPdf(
      name: 'KAKI ${layout.labelType}',
      dynamicLayout: false,
      onLayout: (_) => buildPdf(layout: layout, values: values, logoBase64: logoBase64),
    );
  }

  static Future<Uint8List> buildPdf({
    required LabelLayout layout,
    required Map<String, String> values,
    String? logoBase64,
  }) async {
    final font = pw.Font.ttf(await rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'));
    pw.MemoryImage? logo;
    if (logoBase64 != null && logoBase64.isNotEmpty) {
      try {
        logo = pw.MemoryImage(base64Decode(logoBase64.split(',').last));
      } on FormatException {
        logo = null;
      }
    }
    final document = pw.Document();
    final width = layout.stickerW * PdfPageFormat.mm;
    final height = layout.stickerH * PdfPageFormat.mm;
    document.addPage(pw.Page(
      pageFormat: PdfPageFormat(width, height),
      margin: pw.EdgeInsets.zero,
      build: (_) => pw.SizedBox(
        width: width,
        height: height,
        child: pw.Stack(children: [
          for (final element in layout.elements)
            if (element.visible && element.w > 0 && element.h > 0)
              _positioned(element, values, font, logo),
        ]),
      ),
    ));
    return document.save();
  }

  static pw.Widget _positioned(LabelElement element, Map<String, String> values,
      pw.Font font, pw.MemoryImage? logo) {
    final width = element.w * PdfPageFormat.mm;
    final height = element.h * PdfPageFormat.mm;
    final rotated = element.rotation % 180 != 0;
    pw.Widget content = pw.SizedBox();
    final value = values[element.id] ?? '';
    if (element.id == 'logo' && logo != null) {
      content = pw.Image(logo, fit: pw.BoxFit.contain);
    } else if ((element.id == 'qr' || element.id == 'barcode') &&
        (values['qr'] ?? '').isNotEmpty) {
      content = pw.BarcodeWidget(
        barcode: element.id == 'qr' ? barcode.Barcode.qrCode() : barcode.Barcode.code128(),
        data: values['qr']!,
        drawText: false,
      );
    } else if (value.isNotEmpty) {
      content = pw.FittedBox(
        fit: pw.BoxFit.scaleDown,
        child: pw.Text(value,
          textDirection: pw.TextDirection.rtl,
          style: pw.TextStyle(font: font, fontSize: element.fontSize * PdfPageFormat.mm),
        ),
      );
    }
    return pw.Positioned(
      left: element.x * PdfPageFormat.mm,
      top: element.y * PdfPageFormat.mm,
      child: pw.Transform.rotateBox(
        angle: element.rotation * math.pi / 180,
        child: pw.SizedBox(
          width: rotated ? height : width,
          height: rotated ? width : height,
          child: content,
        ),
      ),
    );
  }
}
