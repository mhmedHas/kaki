import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart' as zip;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as xls;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';
import '../services/firestore_service.dart';

class ExclInventoryPage extends StatefulWidget {
  const ExclInventoryPage({super.key});

  @override
  State<ExclInventoryPage> createState() => _ExclInventoryPageState();
}

class _ExclInventoryPageState extends State<ExclInventoryPage> {
  static const MethodChannel _downloadChannel =
      MethodChannel('gold/inventory_export');

  static const String _sheetName = 'المخزون';
  static const String _relationshipNamespace =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  static const String _packageRelationshipsNamespace =
      'http://schemas.openxmlformats.org/package/2006/relationships';
  static const String _contentTypesNamespace =
      'http://schemas.openxmlformats.org/package/2006/content-types';

  String _lang = 'ar';
  bool _isExportingInventory = false;
  String _t(String ar, String en) => _lang == 'ar' ? ar : en;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: AppBar(
          title: Text(_t('المخزون', 'Inventory')),
          backgroundColor: const Color(0xFFD4AF37),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 64,
                        color: Color(0xFFD4AF37),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _t(
                          'تصدير المخزون الحالي',
                          'Export Current Inventory',
                        ),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _t(
                          'يشمل الأصناف الموجودة حاليًا، مع روابط لفتح صورها.',
                          'Includes items currently in stock with links to their photos.',
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _t(
                          'لفتح رابط الصورة من Excel على الكمبيوتر اضغط Ctrl أثناء النقر.',
                          'In desktop Excel, hold Ctrl while clicking a photo link.',
                        ),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isExportingInventory
                              ? null
                              : () =>
                                  _exportCurrentInventory(saveToDevice: true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFD4AF37),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          icon: _isExportingInventory
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.download),
                          label: Text(
                            _isExportingInventory
                                ? _t('جاري تجهيز الملف...', 'Preparing file...')
                                : _t('تنزيل الملف على الجهاز',
                                    'Download file to device'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _isExportingInventory
                              ? null
                              : () =>
                                  _exportCurrentInventory(saveToDevice: false),
                          icon: const Icon(Icons.share),
                          label: Text(_t('مشاركة الملف', 'Share file')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF9C7B16),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _excelSafeValue(dynamic value) {
    if (value == null) return '';
    if (value is Timestamp) {
      return DateFormat('yyyy/MM/dd HH:mm').format(value.toDate());
    }
    if (value is DateTime) return DateFormat('yyyy/MM/dd HH:mm').format(value);
    if (value is GeoPoint) return '${value.latitude}, ${value.longitude}';
    if (value is DocumentReference) return value.path;
    if (value is Map) {
      return value.entries
          .map((entry) => '${_inventoryFieldLabel(entry.key.toString())}: '
              '${_excelSafeValue(entry.value)}')
          .join(' | ');
    }
    if (value is List) {
      return value.map(_excelSafeValue).where((v) => v.isNotEmpty).join('، ');
    }
    return value.toString();
  }

  xls.CellValue _excelCellValue(dynamic value,
      {bool parseNumberString = false}) {
    // Store dates as readable text: excel 4.0.6 otherwise assigns its default
    // numeric format, which cannot be serialized for DateTimeCellValue.
    if (value is Timestamp || value is DateTime) {
      return xls.TextCellValue(_excelSafeValue(value));
    }
    if (value is int) return xls.IntCellValue(value);
    if (value is num) return xls.DoubleCellValue(value.toDouble());
    if (value is bool) return xls.BoolCellValue(value);
    if (parseNumberString && value is String) {
      final number = num.tryParse(value.trim());
      if (number is int) return xls.IntCellValue(number);
      if (number != null) return xls.DoubleCellValue(number.toDouble());
    }
    return xls.TextCellValue(_excelSafeValue(value));
  }

  String _inventoryFieldLabel(String key) {
    const labels = <String, String>{
      'documentId': 'معرف المستند',
      'sourceCollection': 'مصدر البيانات',
      'epcHex': 'كود الشريحة',
      'code': 'الكود',
      'category': 'القسم',
      'date': 'التاريخ',
      'updatedAt': 'تاريخ آخر تعديل',
      'createdAt': 'تاريخ الإضافة',
      'weight': 'الوزن (جم)',
      'wage': 'الأجر',
      'carat': 'العيار',
      'type': 'النوع',
      'kind': 'الصنف',
      'qrCode': 'كود QR',
      'setComponents': 'مكونات الطقم',
      'cost': 'التكلفة',
      'notes': 'ملاحظات',
      'images': 'الصور',
      'imageUrls': 'روابط الصور',
      'payload': 'بيانات الصنف',
      'gold': 'ذهب',
      'gem': 'أحجار',
      'bullion': 'سبائك',
    };
    if (key.startsWith('payload.')) {
      final payloadKey = key.substring('payload.'.length);
      return 'بيانات الصنف - ${labels[payloadKey] ?? payloadKey}';
    }
    return labels[key] ?? key;
  }

  List<String> _inventoryImageUrls(Map<String, dynamic> row) {
    final payload = row['payload'] is Map
        ? Map<String, dynamic>.from(row['payload'] as Map)
        : <String, dynamic>{};
    final urls = <String>[];
    void collect(dynamic value) {
      if (value is String) {
        final url = value.trim();
        if ((url.startsWith('https://') || url.startsWith('http://')) &&
            !urls.contains(url)) {
          urls.add(url);
        }
      } else if (value is Iterable) {
        for (final item in value) {
          collect(item);
        }
      } else if (value is Map) {
        for (final item in value.values) {
          collect(item);
        }
      }
    }

    collect(row['images']);
    collect(row['imageUrls']);
    collect(payload['images']);
    collect(payload['imageUrls']);
    return urls;
  }

  String _excelColumnName(int columnIndex) {
    var number = columnIndex + 1;
    var name = '';
    while (number > 0) {
      final remainder = (number - 1) % 26;
      name = String.fromCharCode(65 + remainder) + name;
      number = (number - remainder - 1) ~/ 26;
    }
    return name;
  }

  /// Finds the real worksheet part for [sheetName] through workbook.xml and
  /// workbook.xml.rels instead of assuming it is always sheet1.xml.
  String _resolveWorksheetPath(zip.Archive archive, String sheetName) {
    const fallback = 'xl/worksheets/sheet1.xml';
    try {
      final workbookFile = archive.findFile('xl/workbook.xml');
      final workbookRelsFile = archive.findFile('xl/_rels/workbook.xml.rels');
      if (workbookFile == null || workbookRelsFile == null) return fallback;

      final workbook =
          XmlDocument.parse(utf8.decode(workbookFile.content as List<int>));
      String? relationId;
      String? firstRelationId;
      for (final sheet in workbook.findAllElements('sheet')) {
        final id =
            sheet.getAttribute('id', namespace: _relationshipNamespace) ??
                sheet.getAttribute('r:id');
        firstRelationId ??= id;
        if (sheet.getAttribute('name') == sheetName) {
          relationId = id;
          break;
        }
      }
      relationId ??= firstRelationId;
      if (relationId == null) return fallback;

      final workbookRels =
          XmlDocument.parse(utf8.decode(workbookRelsFile.content as List<int>));
      for (final relation in workbookRels.findAllElements('Relationship')) {
        if (relation.getAttribute('Id') != relationId) continue;
        final target = relation.getAttribute('Target');
        if (target == null || target.isEmpty) return fallback;
        final path = target.startsWith('/')
            ? target.substring(1)
            : 'xl/${target.startsWith('./') ? target.substring(2) : target}';
        return archive.findFile(path) != null ? path : fallback;
      }
    } catch (_) {
      // Fall back to the default path below.
    }
    return fallback;
  }

  /// Makes sure [Content_Types].xml declares the "rels" extension.
  String? _ensureRelsContentType(zip.Archive archive) {
    final file = archive.findFile('[Content_Types].xml');
    if (file == null) return null;
    final document = XmlDocument.parse(utf8.decode(file.content as List<int>));
    final root = document.rootElement;
    final hasRels = root.findElements('Default').any((element) =>
        (element.getAttribute('Extension') ?? '').toLowerCase() == 'rels');
    if (hasRels) return null;
    root.children.insert(
      0,
      XmlElement(XmlName('Default'), [
        XmlAttribute(XmlName('Extension'), 'rels'),
        XmlAttribute(XmlName('ContentType'),
            'application/vnd.openxmlformats-package.relationships+xml'),
      ]),
    );
    return document.toXmlString();
  }

  List<int> _addExcelHyperlinks(List<int> bytes, Map<String, String> links) {
    if (links.isEmpty) return bytes;

    final archive = zip.ZipDecoder().decodeBytes(bytes);
    final worksheetPath = _resolveWorksheetPath(archive, _sheetName);
    final slash = worksheetPath.lastIndexOf('/');
    final worksheetDir = worksheetPath.substring(0, slash);
    final worksheetName = worksheetPath.substring(slash + 1);
    final relationshipsPath = '$worksheetDir/_rels/$worksheetName.rels';

    final worksheetFile = archive.findFile(worksheetPath);
    if (worksheetFile == null) throw Exception('تعذر إضافة روابط الصور');
    final worksheet =
        XmlDocument.parse(utf8.decode(worksheetFile.content as List<int>));
    final root = worksheet.rootElement;

    // Reuse an existing prefix bound to the relationships namespace if there
    // is one, otherwise declare "r" (or a free alternative).
    String? relPrefix;
    final usedPrefixes = <String>{};
    for (final attribute in root.attributes) {
      if (attribute.name.prefix == 'xmlns') {
        usedPrefixes.add(attribute.name.local);
        if (attribute.value == _relationshipNamespace) {
          relPrefix = attribute.name.local;
        }
      }
    }
    if (relPrefix == null) {
      relPrefix = 'r';
      var counter = 1;
      while (usedPrefixes.contains(relPrefix)) {
        relPrefix = 'r${counter++}';
      }
      root.attributes.add(XmlAttribute(
          XmlName.fromString('xmlns:$relPrefix'), _relationshipNamespace));
    }

    final existingRelationships = archive.findFile(relationshipsPath);
    final relationships = existingRelationships == null
        ? XmlDocument([
            XmlDeclaration([
              XmlAttribute(XmlName('version'), '1.0'),
              XmlAttribute(XmlName('encoding'), 'UTF-8'),
              XmlAttribute(XmlName('standalone'), 'yes'),
            ]),
            XmlElement(XmlName('Relationships'), [
              XmlAttribute(XmlName('xmlns'), _packageRelationshipsNamespace),
            ]),
          ])
        : XmlDocument.parse(
            utf8.decode(existingRelationships.content as List<int>));
    final relationshipRoot = relationships.rootElement;
    var nextId = 1;
    for (final relation in relationshipRoot.findElements('Relationship')) {
      final id = relation.getAttribute('Id') ?? '';
      final parsed = int.tryParse(id.replaceFirst('rId', ''));
      if (parsed != null && parsed >= nextId) nextId = parsed + 1;
    }

    final hyperlinkElements = <XmlElement>[];
    for (final link in links.entries) {
      final relationshipId = 'rId${nextId++}';
      relationshipRoot.children.add(XmlElement(XmlName('Relationship'), [
        XmlAttribute(XmlName('Id'), relationshipId),
        XmlAttribute(XmlName('Type'), '$_relationshipNamespace/hyperlink'),
        XmlAttribute(XmlName('Target'), link.value),
        XmlAttribute(XmlName('TargetMode'), 'External'),
      ]));
      hyperlinkElements.add(XmlElement(
        XmlName('hyperlink'),
        [
          XmlAttribute(XmlName('ref'), link.key),
          XmlAttribute(XmlName('id', relPrefix), relationshipId),
        ],
      ));
    }

    // <hyperlink> elements must live inside a single <hyperlinks> element,
    // placed after mergeCells / conditionalFormatting / dataValidations and
    // before printOptions / pageMargins / pageSetup / drawing / ... .
    XmlElement? hyperlinksElement;
    for (final element in root.findElements('hyperlinks')) {
      hyperlinksElement = element;
      break;
    }
    if (hyperlinksElement != null) {
      hyperlinksElement.children.addAll(hyperlinkElements);
    } else {
      const elementsAfterHyperlinks = <String>{
        'printOptions',
        'pageMargins',
        'pageSetup',
        'headerFooter',
        'rowBreaks',
        'colBreaks',
        'customProperties',
        'cellWatches',
        'ignoredErrors',
        'smartTags',
        'drawing',
        'legacyDrawing',
        'legacyDrawingHF',
        'drawingHF',
        'picture',
        'oleObjects',
        'controls',
        'webPublishItems',
        'tableParts',
        'extLst',
      };
      var insertIndex = root.children.length;
      for (var i = 0; i < root.children.length; i++) {
        final node = root.children[i];
        if (node is XmlElement &&
            elementsAfterHyperlinks.contains(node.name.local)) {
          insertIndex = i;
          break;
        }
      }
      root.children.insert(
        insertIndex,
        XmlElement(XmlName('hyperlinks'), [], hyperlinkElements),
      );
    }

    final worksheetBytes = utf8.encode(worksheet.toXmlString());
    final relationshipBytes = utf8.encode(relationships.toXmlString());
    final contentTypes = _ensureRelsContentType(archive);
    final contentTypesBytes =
        contentTypes == null ? null : utf8.encode(contentTypes);

    // Build a fresh archive so no entry ends up duplicated inside the zip.
    final output = zip.Archive();
    for (final file in archive.files) {
      if (file.name == worksheetPath ||
          file.name == relationshipsPath ||
          (contentTypesBytes != null && file.name == '[Content_Types].xml')) {
        continue;
      }
      output.addFile(file);
    }
    output.addFile(
        zip.ArchiveFile(worksheetPath, worksheetBytes.length, worksheetBytes));
    output.addFile(zip.ArchiveFile(
        relationshipsPath, relationshipBytes.length, relationshipBytes));
    if (contentTypesBytes != null) {
      output.addFile(zip.ArchiveFile(
          '[Content_Types].xml', contentTypesBytes.length, contentTypesBytes));
    }
    return zip.ZipEncoder().encode(output) ??
        (throw Exception('تعذر حفظ روابط الصور داخل Excel'));
  }

  void _styleInventorySheet(
    xls.Sheet sheet, {
    required List<String> headers,
    required int rowCount,
    required List<double> widths,
  }) {
    sheet.isRTL = true;
    final headerStyle = xls.CellStyle(
      bold: true,
      fontSize: 11,
      fontColorHex: xls.ExcelColor.fromHexString('FFFFFFFF'),
      backgroundColorHex: xls.ExcelColor.fromHexString('FFD4AF37'),
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
      textWrapping: xls.TextWrapping.WrapText,
    );
    final bodyStyle = xls.CellStyle(
      fontSize: 10,
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
      textWrapping: xls.TextWrapping.WrapText,
    );
    final alternateBodyStyle = xls.CellStyle(
      fontSize: 10,
      backgroundColorHex: xls.ExcelColor.fromHexString('FFFFF9E8'),
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
      textWrapping: xls.TextWrapping.WrapText,
    );
    for (var column = 0; column < headers.length; column++) {
      sheet.setColumnWidth(column, widths[column]);
      sheet
          .cell(
              xls.CellIndex.indexByColumnRow(columnIndex: column, rowIndex: 3))
          .cellStyle = headerStyle;
      for (var row = 4; row < rowCount; row++) {
        sheet
            .cell(xls.CellIndex.indexByColumnRow(
                columnIndex: column, rowIndex: row))
            .cellStyle = row.isOdd ? alternateBodyStyle : bodyStyle;
      }
    }
    sheet.setRowHeight(3, 30);
    sheet.merge(
      xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0),
      xls.CellIndex.indexByColumnRow(
          columnIndex: headers.length - 1, rowIndex: 0),
      customValue: xls.TextCellValue('تقرير المخزون الحالي'),
    );
    sheet.merge(
      xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1),
      xls.CellIndex.indexByColumnRow(
          columnIndex: headers.length - 1, rowIndex: 1),
      customValue: xls.TextCellValue('عدد الأصناف: ${rowCount - 4}'),
    );
    final titleStyle = xls.CellStyle(
      bold: true,
      fontSize: 15,
      fontColorHex: xls.ExcelColor.fromHexString('FFFFFFFF'),
      backgroundColorHex: xls.ExcelColor.fromHexString('FF9C7B16'),
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
    );
    sheet
        .cell(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0))
        .cellStyle = titleStyle;
    sheet
        .cell(xls.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 1))
        .cellStyle = xls.CellStyle(
      fontSize: 10,
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
    );
    sheet.setRowHeight(0, 28);
    sheet.setRowHeight(1, 22);
  }

  Future<void> _exportCurrentInventory({required bool saveToDevice}) async {
    if (_isExportingInventory) return;
    setState(() => _isExportingInventory = true);
    try {
      final snapshots = await Future.wait([
        FS.itemsCol().get(),
        FS.balancesCol().get(),
      ]);
      final rows = <Map<String, dynamic>>[];
      for (var i = 0; i < snapshots.length; i++) {
        for (final doc in snapshots[i].docs) {
          final data = doc.data() as Map?;
          if (data == null) continue;
          final row = Map<String, dynamic>.from(data);
          row['documentId'] = doc.id;
          row['sourceCollection'] = i == 0 ? 'الأصناف' : 'الأرصدة';
          rows.add(row);
        }
      }

      // Compute every row's image URLs only once.
      final imageUrlsByRow =
          rows.map(_inventoryImageUrls).toList(growable: false);

      final excel = xls.Excel.createExcel();
      excel.rename('Sheet1', _sheetName);
      final summary = excel[_sheetName];
      final imageHyperlinks = <String, String>{};
      final maxImageCount = imageUrlsByRow.fold<int>(
        0,
        (maxCount, urls) => urls.length > maxCount ? urls.length : maxCount,
      );
      final imageColumnCount = maxImageCount == 0 ? 1 : maxImageCount;
      final summaryHeaders = <String>[
        'م',
        'QR',
        'كود الشريحة',
        'القسم',
        'التاريخ',
        'الوزن (جم)',
        'الأجر',
        'العيار',
        'النوع / القطعة',
        'مكونات الطقم',
        'الصور',
        for (var i = 1; i < maxImageCount; i++) 'صور إضافية ${i + 1}',
      ];
      summary.appendRow(
          List.generate(summaryHeaders.length, (_) => xls.TextCellValue('')));
      summary.appendRow(
          List.generate(summaryHeaders.length, (_) => xls.TextCellValue('')));
      summary.appendRow(
          List.generate(summaryHeaders.length, (_) => xls.TextCellValue('')));
      summary.appendRow(
          summaryHeaders.map((header) => xls.TextCellValue(header)).toList());
      for (var i = 0; i < rows.length; i++) {
        final row = rows[i];
        final payload = row['payload'] is Map
            ? Map<String, dynamic>.from(row['payload'] as Map)
            : <String, dynamic>{};
        final date = row['date'] is Timestamp
            ? (row['date'] as Timestamp).toDate()
            : row['date'];
        final itemType = payload['type']?.toString().trim().isNotEmpty == true
            ? payload['type']
            : payload['kind'];
        final imageUrls = imageUrlsByRow[i];
        final excelRow = <xls.CellValue?>[
          xls.TextCellValue('${i + 1}'),
          xls.TextCellValue(
              _excelSafeValue(payload['qrCode'] ?? row['epcHex'])),
          xls.TextCellValue(_excelSafeValue(row['epcHex'] ?? row['code'])),
          xls.TextCellValue(
              _inventoryFieldLabel(row['category']?.toString() ?? '')),
          _excelCellValue(date),
          _excelCellValue(payload['weight'], parseNumberString: true),
          _excelCellValue(payload['wage'], parseNumberString: true),
          _excelCellValue(payload['carat'], parseNumberString: true),
          xls.TextCellValue(_excelSafeValue(itemType)),
          xls.TextCellValue(_excelSafeValue(payload['setComponents'])),
        ];
        for (var imageIndex = 0; imageIndex < imageColumnCount; imageIndex++) {
          if (imageIndex >= imageUrls.length) {
            excelRow.add(xls.TextCellValue('—'));
          } else {
            final column = _excelColumnName(10 + imageIndex);
            final cellReference = '$column${5 + i}';
            imageHyperlinks[cellReference] = imageUrls[imageIndex];
            excelRow.add(xls.TextCellValue('عرض الصورة'));
          }
        }
        summary.appendRow(excelRow);
      }
      final summaryWidths = <double>[
        8,
        18,
        24,
        14,
        18,
        14,
        14,
        12,
        22,
        32,
        ...List<double>.filled(imageColumnCount, 22),
      ];
      _styleInventorySheet(
        summary,
        headers: summaryHeaders,
        rowCount: rows.length + 4,
        widths: summaryWidths,
      );
      if (maxImageCount > 0) {
        final imageStyle = xls.CellStyle(
          fontColorHex: xls.ExcelColor.fromHexString('FF0563C1'),
          underline: xls.Underline.Single,
          horizontalAlign: xls.HorizontalAlign.Center,
          verticalAlign: xls.VerticalAlign.Center,
        );
        for (var rowIndex = 0; rowIndex < rows.length; rowIndex++) {
          final imageUrls = imageUrlsByRow[rowIndex];
          for (var imageIndex = 0;
              imageIndex < imageUrls.length;
              imageIndex++) {
            summary
                .cell(xls.CellIndex.indexByColumnRow(
                    columnIndex: 10 + imageIndex, rowIndex: 4 + rowIndex))
                .cellStyle = imageStyle;
          }
        }
      }

      final bytes = excel.save();
      if (bytes == null) throw Exception('تعذر إنشاء ملف Excel');
      final finalBytes = _addExcelHyperlinks(bytes, imageHyperlinks);
      final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final fileName = 'inventory_$stamp.xlsx';
      if (saveToDevice && !kIsWeb && Platform.isAndroid) {
        final saved = await _downloadChannel.invokeMethod<bool>(
          'saveFileToDevice',
          {'fileName': fileName, 'bytes': Uint8List.fromList(finalBytes)},
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(saved == true
                ? _t('تم تنزيل الملف على الجهاز', 'File saved to device')
                : _t('تم إلغاء تنزيل الملف', 'File download was cancelled')),
          ));
        }
      } else {
        String? savedPath;
        if (saveToDevice && !kIsWeb) {
          // Desktop: save straight into the Downloads folder when available.
          try {
            final downloads = await getDownloadsDirectory();
            if (downloads != null) {
              final target = File('${downloads.path}/$fileName');
              await target.writeAsBytes(finalBytes, flush: true);
              savedPath = target.path;
            }
          } catch (_) {
            savedPath = null;
          }
        }
        if (savedPath != null) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text(_t(
                  'تم حفظ الملف في: $savedPath', 'File saved to: $savedPath')),
            ));
          }
        } else {
          await SharePlus.instance.share(ShareParams(
            files: [
              XFile.fromData(
                Uint8List.fromList(finalBytes),
                name: fileName,
                mimeType:
                    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
              ),
            ],
            text: _t('تقرير المخزون الحالي (${rows.length} صنف)',
                'Current inventory report (${rows.length} items)'),
            downloadFallbackEnabled: true,
          ));
        }
      }
    } on MissingPluginException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_t(
            'نسخة التطبيق الحالية قديمة. أوقف التطبيق وأعد تشغيله بالكامل لتفعيل التنزيل.',
            'This app build is outdated. Stop and rebuild the app to enable downloads.',
          )),
          backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text(_t('فشل تصدير المخزون: $e', 'Inventory export failed: $e')),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _isExportingInventory = false);
    }
  }
}
