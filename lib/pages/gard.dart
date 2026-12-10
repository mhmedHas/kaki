// // // import 'dart:ui' as ui;
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:fl_chart/fl_chart.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:firebase_storage/firebase_storage.dart';
// // // import 'package:firebase_auth/firebase_auth.dart';
// // // import 'package:qr_flutter/qr_flutter.dart';
// // // import 'package:barcode_widget/barcode_widget.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'package:pdf/pdf.dart';
// // // import 'package:pdf/widgets.dart' as pw;
// // // import 'package:printing/printing.dart';
// // // import '../services/firestore_service.dart';

// // // class GardPage extends StatefulWidget {
// // //   const GardPage();
// // //   @override
// // //   State<GardPage> createState() => _GardPageState();
// // // }

// // // class _GardPageState extends State<GardPage> {
// // //   DateTimeRange? _selectedRange;
// // //   final Set<String> _selectedCategories = {};
// // //   final Set<String> _selectedKinds = {};
// // //   final Set<String> _selectedTypes = {};
// // //   bool _isTypeExpanded = false;

// // //   String _lang = 'ar';
// // //   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
// // //   List<QueryDocumentSnapshot> _currentDocs = [];

// // //   // ✅ كاش
// // //   Map<String, dynamic>? _cachedTotals;
// // //   String _cachedTotalsKey = '';
// // //   String _searchQuery = '';
// // //   final TextEditingController _searchCtrl = TextEditingController();

// // //   // ✅ بيانات المفقود
// // //   List<Map<String, dynamic>> _allTags = [];
// // //   bool _isLoadingTags = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadLanguage();
// // //     _fetchAllTags(); // جلب كل الشرائح للحساب
// // //     final now = DateTime.now();
// // //     final startOfDay = DateTime(now.year, now.month, now.day);
// // //     final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
// // //     _selectedRange = DateTimeRange(start: startOfDay, end: endOfDay);
// // //   }

// // //   Future<void> _fetchAllTags() async {
// // //     setState(() => _isLoadingTags = true);
// // //     try {
// // //       final tags = await FS.getAllEpcAndQr();
// // //       if (mounted) {
// // //         setState(() {
// // //           _allTags = tags;
// // //           _isLoadingTags = false;
// // //         });
// // //       }
// // //     } catch (e) {
// // //       if (mounted) setState(() => _isLoadingTags = false);
// // //     }
// // //   }

// // //   Future<void> _loadLanguage() async {
// // //     final prefs = await SharedPreferences.getInstance();
// // //     setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _searchCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   static String translateCategory(String? category) {
// // //     switch (category) {
// // //       case 'bullion':
// // //         return "سبائك";
// // //       case 'gem':
// // //         return "أحجار";
// // //       case 'gold':
// // //         return "ذهب";
// // //       default:
// // //         return "غير محدد";
// // //     }
// // //   }

// // //   // ✅ نحسب الإجماليات مرة واحدة ونعمل cache
// // //   Map<String, dynamic> _getTotals(List<QueryDocumentSnapshot> docs) {
// // //     final key = '${docs.length}_${identityHashCode(docs)}';
// // //     if (_cachedTotals != null && _cachedTotalsKey == key) {
// // //       return _cachedTotals!;
// // //     }
// // //     _cachedTotals = _calcTotalsFromDocs(docs);
// // //     _cachedTotalsKey = key;
// // //     return _cachedTotals!;
// // //   }

// // //   // ================= المفقود =================
// // //   Future<void> _calculateAndShowMissing() async {
// // //     if (_allTags.isEmpty) {
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //         const SnackBar(content: Text('جاري تحميل البيانات... حاول بعد قليل')),
// // //       );
// // //       return;
// // //     }

// // //     setState(() => _isLoadingTags = true);

// // //     try {
// // //       final invSnap = await FS.invCol().get();
// // //       final scannedSet = <String>{};

// // //       for (var doc in invSnap.docs) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final payload = data['payload'] as Map<String, dynamic>? ?? {};
// // //         final epc = (data['epcHex'] ?? '').toString().trim().toUpperCase();
// // //         final qr = (payload['qrCode'] ?? '').toString().trim().toUpperCase();
// // //         if (epc.isNotEmpty) scannedSet.add(epc);
// // //         if (qr.isNotEmpty) scannedSet.add(qr);
// // //       }

// // //       final missingByDepartment = <String, List<Map<String, dynamic>>>{};

// // //       for (var item in _allTags) {
// // //         final epc = item['epcHex']?.toString().trim().toUpperCase();
// // //         final payload = item['payload'] as Map<String, dynamic>? ?? {};
// // //         final qr = (payload['qrCode'] ?? item['qrCode'])
// // //             ?.toString()
// // //             .trim()
// // //             .toUpperCase();

// // //         bool isScanned = false;
// // //         if (epc != null && epc.isNotEmpty && scannedSet.contains(epc))
// // //           isScanned = true;
// // //         if (qr != null && qr.isNotEmpty && scannedSet.contains(qr))
// // //           isScanned = true;

// // //         if (!isScanned) {
// // //           final kind = payload['kind']?.toString();
// // //           final type = payload['type']?.toString();
// // //           final category = item['category']?.toString().toLowerCase();

// // //           String department = 'غير محدد';
// // //           if (category == 'bullion') {
// // //             department = 'سبائك';
// // //           } else if (category == 'gem') {
// // //             department = 'أحجار';
// // //           } else if (kind != null && kind.trim().isNotEmpty) {
// // //             department = kind;
// // //           } else if (type != null && type.trim().isNotEmpty) {
// // //             department = type;
// // //           }

// // //           missingByDepartment.putIfAbsent(department, () => []);
// // //           missingByDepartment[department]!.add(item);
// // //         }
// // //       }

// // //       if (mounted) setState(() => _isLoadingTags = false);

// // //       if (missingByDepartment.isEmpty) {
// // //         _showNoMissingDialog();
// // //       } else {
// // //         _showMissingDialog(missingByDepartment);
// // //       }
// // //     } catch (e) {
// // //       if (mounted) {
// // //         setState(() => _isLoadingTags = false);
// // //         ScaffoldMessenger.of(context)
// // //             .showSnackBar(SnackBar(content: Text('خطأ: $e')));
// // //       }
// // //     }
// // //   }

// // //   void _showNoMissingDialog() {
// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => AlertDialog(
// // //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// // //         content: Column(
// // //           mainAxisSize: MainAxisSize.min,
// // //           children: const [
// // //             Icon(Icons.verified, color: Colors.green, size: 60),
// // //             SizedBox(height: 12),
// // //             Text("لا يوجد عناصر مفقودة",
// // //                 textAlign: TextAlign.center,
// // //                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // //             SizedBox(height: 6),
// // //             Text("تم جرد جميع العناصر بنجاح", textAlign: TextAlign.center),
// // //           ],
// // //         ),
// // //         actions: [
// // //           TextButton(
// // //               onPressed: () => Navigator.pop(context),
// // //               child: const Text("حسناً"))
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   void _showMissingDialog(
// // //       Map<String, List<Map<String, dynamic>>> missingByDept) {
// // //     final flatList = <Map<String, dynamic>>[];

// // //     final entries = missingByDept.entries.toList();
// // //     entries.sort((a, b) {
// // //       if (a.key == 'غير محدد' && b.key != 'غير محدد') return 1;
// // //       if (a.key != 'غير محدد' && b.key == 'غير محدد') return -1;
// // //       return 0;
// // //     });

// // //     for (final entry in entries) {
// // //       flatList.add(
// // //           {'type': 'header', 'dept': entry.key, 'count': entry.value.length});
// // //       for (final item in entry.value) {
// // //         flatList.add({'type': 'item', 'data': item});
// // //       }
// // //     }

// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => Directionality(
// // //         textDirection: ui.TextDirection.rtl,
// // //         child: Dialog(
// // //           insetPadding: const EdgeInsets.all(12),
// // //           shape:
// // //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// // //           child: SizedBox(
// // //             height: MediaQuery.of(context).size.height * 0.85,
// // //             child: Column(
// // //               children: [
// // //                 Container(
// // //                   padding: const EdgeInsets.all(14),
// // //                   decoration: const BoxDecoration(
// // //                       color: Color(0xFFD4AF37),
// // //                       borderRadius:
// // //                           BorderRadius.vertical(top: Radius.circular(16))),
// // //                   child: Row(
// // //                     children: [
// // //                       const Icon(Icons.warning_amber_rounded,
// // //                           color: Colors.white),
// // //                       const SizedBox(width: 8),
// // //                       Expanded(
// // //                           child: Text(
// // //                               'العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
// // //                               style: const TextStyle(
// // //                                   color: Colors.white,
// // //                                   fontWeight: FontWeight.bold,
// // //                                   fontSize: 16))),
// // //                       IconButton(
// // //                           icon: const Icon(Icons.close, color: Colors.white),
// // //                           onPressed: () => Navigator.pop(context)),
// // //                     ],
// // //                   ),
// // //                 ),
// // //                 Expanded(
// // //                   child: ListView.builder(
// // //                     padding: const EdgeInsets.symmetric(vertical: 8),
// // //                     itemCount: flatList.length,
// // //                     itemBuilder: (ctx, i) {
// // //                       final row = flatList[i];
// // //                       if (row['type'] == 'header') {
// // //                         return Padding(
// // //                           padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
// // //                           child: Row(
// // //                             children: [
// // //                               const Icon(Icons.folder,
// // //                                   color: Colors.red, size: 20),
// // //                               const SizedBox(width: 6),
// // //                               Text('${row['dept']} (${row['count']})',
// // //                                   style: const TextStyle(
// // //                                       fontSize: 15,
// // //                                       fontWeight: FontWeight.bold,
// // //                                       color: Colors.red)),
// // //                             ],
// // //                           ),
// // //                         );
// // //                       }
// // //                       return _buildMissingItemTile(
// // //                           row['data'] as Map<String, dynamic>);
// // //                     },
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildMissingItemTile(Map<String, dynamic> item) {
// // //     final payload = item['payload'] as Map<String, dynamic>? ?? {};
// // //     return Card(
// // //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
// // //       elevation: 1,
// // //       child: ListTile(
// // //         dense: true,
// // //         leading: const Icon(Icons.qr_code, color: Color(0xFFD4AF37)),
// // //         title: Text(item['epcHex']?.toString() ?? '-',
// // //             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // //         subtitle: Text(
// // //           [
// // //             if (payload['carat'] != null) "عيار: ${payload['carat']}",
// // //             if (payload['weight'] != null) "وزن: ${payload['weight']}",
// // //             if (payload['type'] != null) "نوع: ${payload['type']}",
// // //             if (payload['kind'] != null) "صنف: ${payload['kind']}",
// // //           ].join(' • '),
// // //           style: const TextStyle(fontSize: 11),
// // //         ),
// // //         trailing: IconButton(
// // //           icon: const Icon(Icons.image, color: Colors.blue, size: 20),
// // //           onPressed: () => _showItemImages(item['epcHex']?.toString()),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _showItemImages(String? epcHex) async {
// // //     if (epcHex == null || epcHex.isEmpty) return;
// // //     final uid = FirebaseAuth.instance.currentUser!.uid;
// // //     final storageRef = FirebaseStorage.instance
// // //         .ref()
// // //         .child('images')
// // //         .child('users')
// // //         .child(uid)
// // //         .child(epcHex);

// // //     try {
// // //       final result = await storageRef.listAll();
// // //       if (result.items.isEmpty) {
// // //         if (!mounted) return;
// // //         ScaffoldMessenger.of(context)
// // //             .showSnackBar(const SnackBar(content: Text('لا يوجد صور محفوظة')));
// // //         return;
// // //       }
// // //       final urls =
// // //           await Future.wait(result.items.map((ref) => ref.getDownloadURL()));
// // //       if (!mounted) return;
// // //       showDialog(
// // //         context: context,
// // //         builder: (_) => Dialog(
// // //           child: Container(
// // //             padding: const EdgeInsets.all(8),
// // //             width: double.maxFinite,
// // //             child: Column(
// // //               mainAxisSize: MainAxisSize.min,
// // //               children: [
// // //                 const Text("صور الشريحة",
// // //                     style:
// // //                         TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // //                 const SizedBox(height: 8),
// // //                 SizedBox(
// // //                     height: 400,
// // //                     child: ListView.builder(
// // //                         scrollDirection: Axis.horizontal,
// // //                         itemCount: urls.length,
// // //                         itemBuilder: (_, i) => Padding(
// // //                             padding: const EdgeInsets.all(4),
// // //                             child: Image.network(urls[i])))),
// // //                 TextButton(
// // //                     onPressed: () => Navigator.pop(context),
// // //                     child: const Text("إغلاق")),
// // //               ],
// // //             ),
// // //           ),
// // //         ),
// // //       );
// // //     } catch (_) {}
// // //   }
// // //   // ================= نهاية المفقود =================

// // //   Future<void> _printReport() async {
// // //     if (_currentDocs.isEmpty) return;
// // //     final arabicFont = pw.Font.ttf(
// // //         await rootBundle.load("assets/fonts/NotoSansArabic-Regular.ttf"));
// // //     final arabicFontBold = pw.Font.ttf(
// // //         await rootBundle.load("assets/fonts/NotoSansArabic-Bold.ttf"));
// // //     final pdf = pw.Document();
// // //     final items =
// // //         _currentDocs.map((e) => e.data() as Map<String, dynamic>).toList();

// // //     double totalWeight = 0, totalWage = 0, totalCost = 0;
// // //     int totalCount = 0;
// // //     int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
// // //     double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;

// // //     for (var doc in _currentDocs) {
// // //       final item = doc.data() as Map<String, dynamic>;
// // //       final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
// // //       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// // //       final wage = double.tryParse(payload['wage']?.toString() ?? "0") ?? 0;
// // //       final cost = double.tryParse(payload['cost']?.toString() ?? "0") ?? 0;
// // //       final carat = payload['carat']?.toString();
// // //       final category = item['category']?.toString();
// // //       totalCount++;
// // //       totalWeight += weight;
// // //       totalWage += wage;
// // //       totalCost += cost;
// // //       if (carat == "18") {
// // //         count18++;
// // //         weight18 += weight;
// // //       }
// // //       if (carat == "21") {
// // //         count21++;
// // //         weight21 += weight;
// // //       }
// // //       if (carat == "22") {
// // //         count22++;
// // //         weight22 += weight;
// // //       }
// // //       if (category == "bullion") {
// // //         countBullion++;
// // //         weightBullion += weight;
// // //       }
// // //       if (category == "gem") {
// // //         countGem++;
// // //       }
// // //     }

// // //     pdf.addPage(
// // //       pw.MultiPage(
// // //         pageFormat: PdfPageFormat.a4,
// // //         textDirection: pw.TextDirection.rtl,
// // //         theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
// // //         build: (context) => [
// // //           pw.Text("تقارير الجرد",
// // //               style:
// // //                   pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
// // //           pw.SizedBox(height: 10),
// // //           pw.Table(
// // //             border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
// // //             columnWidths: const {
// // //               0: pw.FlexColumnWidth(3.5),
// // //               1: pw.FlexColumnWidth(1),
// // //               2: pw.FlexColumnWidth(1.5),
// // //               3: pw.FlexColumnWidth(1),
// // //               4: pw.FlexColumnWidth(1),
// // //               5: pw.FlexColumnWidth(0.8),
// // //               6: pw.FlexColumnWidth(1.2),
// // //               7: pw.FlexColumnWidth(1.2),
// // //               8: pw.FlexColumnWidth(1.5),
// // //               9: pw.FlexColumnWidth(1.5)
// // //             },
// // //             children: [
// // //               pw.TableRow(
// // //                 decoration: pw.BoxDecoration(color: PdfColors.grey300),
// // //                 children: [
// // //                   "كود",
// // //                   "قسم",
// // //                   "تاريخ",
// // //                   "وزن",
// // //                   "أجر",
// // //                   "عيار",
// // //                   "نوع",
// // //                   "تكلفة",
// // //                   "مكونات",
// // //                   "ملاحظات"
// // //                 ]
// // //                     .map((e) => pw.Padding(
// // //                           padding: const pw.EdgeInsets.all(4),
// // //                           child: pw.Text(e,
// // //                               textAlign: pw.TextAlign.center,
// // //                               style: pw.TextStyle(
// // //                                   fontSize: 10,
// // //                                   fontWeight: pw.FontWeight.bold)),
// // //                         ))
// // //                     .toList(),
// // //               ),
// // //               ...items.map((item) {
// // //                 final date = (item['lastSeenAt'] as Timestamp?)?.toDate();
// // //                 final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
// // //                 final epc = item['epcHex']?.toString() ?? '';
// // //                 final codeFontSize = epc.length > 28 ? 6.0 : 8.0;
// // //                 final codeWidget = pw.Row(
// // //                   mainAxisSize: pw.MainAxisSize.min,
// // //                   mainAxisAlignment: pw.MainAxisAlignment.center,
// // //                   children: epc.isEmpty
// // //                       ? [
// // //                           pw.Text("—",
// // //                               style: pw.TextStyle(fontSize: codeFontSize))
// // //                         ]
// // //                       : epc.runes
// // //                           .map((digit) => pw.Text(String.fromCharCode(digit),
// // //                               style: pw.TextStyle(fontSize: codeFontSize)))
// // //                           .toList(),
// // //                 );
// // //                 return pw.TableRow(
// // //                   children: [
// // //                     pw.Padding(
// // //                         padding: const pw.EdgeInsets.all(2), child: codeWidget),
// // //                     pw.Text(translateCategory(item['category']),
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(
// // //                         date != null
// // //                             ? DateFormat('yyyy/MM/dd').format(date)
// // //                             : "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['weight']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['wage']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['carat']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(
// // //                         payload['type']?.toString().isNotEmpty == true
// // //                             ? payload['type'].toString()
// // //                             : (payload['kind']?.toString() ?? "—"),
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['cost']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['setComponents']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['notes']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                   ],
// // //                 );
// // //               }),
// // //             ],
// // //           ),
// // //           pw.SizedBox(height: 15),
// // //           pw.Container(
// // //             padding: const pw.EdgeInsets.all(8),
// // //             decoration: pw.BoxDecoration(
// // //                 border: pw.Border.all(color: PdfColors.grey400)),
// // //             child: pw.Column(
// // //               crossAxisAlignment: pw.CrossAxisAlignment.start,
// // //               children: [
// // //                 pw.Text("إجماليات التقرير",
// // //                     style: pw.TextStyle(
// // //                         fontSize: 12, fontWeight: pw.FontWeight.bold)),
// // //                 pw.SizedBox(height: 8),
// // //                 pw.Bullet(
// // //                     text: "إجمالي عدد الشرائح: $totalCount",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد شرائح عيار 18: $count18 (وزن: ${weight18.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد شرائح عيار 21: $count21 (وزن: ${weight21.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد شرائح عيار 22: $count22 (وزن: ${weight22.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد السبائك: $countBullion (وزن: ${weightBullion.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "عدد الأحجار الكريمة: $countGem",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "إجمالي الوزن: ${totalWeight.toStringAsFixed(2)}",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "إجمالي الأجر: ${totalWage.toStringAsFixed(2)}",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "إجمالي التكلفة: ${totalCost.toStringAsFixed(2)}",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
// // //   }

// // //   List<QueryDocumentSnapshot> _applyClientFilters(
// // //       List<QueryDocumentSnapshot> docs) {
// // //     var filtered = docs;
// // //     if (_selectedKinds.isNotEmpty) {
// // //       filtered = filtered.where((doc) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final kind = data['payload']?['kind'];
// // //         return _selectedKinds.contains(kind);
// // //       }).toList();
// // //     }
// // //     if (_selectedTypes.isNotEmpty) {
// // //       filtered = filtered.where((doc) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final type = data['payload']?['type'];
// // //         return _selectedTypes.contains(type);
// // //       }).toList();
// // //     }
// // //     if (_searchQuery.isNotEmpty) {
// // //       final q = _searchQuery.toUpperCase();
// // //       filtered = filtered.where((doc) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final epc = data['epcHex']?.toString().toUpperCase() ?? '';
// // //         final qr = data['payload']?['qrCode']?.toString().toUpperCase() ?? '';
// // //         return epc.contains(q) || qr.contains(q);
// // //       }).toList();
// // //     }
// // //     return filtered;
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final theme = Theme.of(context);
// // //     Query q = FS.invCol().orderBy('lastSeenAt', descending: true);
// // //     if (_selectedRange != null) {
// // //       final startDate = DateTime(_selectedRange!.start.year,
// // //           _selectedRange!.start.month, _selectedRange!.start.day);
// // //       final endDate = DateTime(_selectedRange!.end.year,
// // //           _selectedRange!.end.month, _selectedRange!.end.day, 23, 59, 59);
// // //       q = q
// // //           .where('lastSeenAt', isGreaterThanOrEqualTo: startDate)
// // //           .where('lastSeenAt', isLessThanOrEqualTo: endDate);
// // //     }
// // //     if (_selectedCategories.isNotEmpty) {
// // //       q = q.where('category', whereIn: _selectedCategories.toList());
// // //     }

// // //     return Scaffold(
// // //       backgroundColor: Colors.grey[50],
// // //       appBar: AppBar(
// // //         title: Text(_t("تقارير الجرد", "Inventory Reports")),
// // //         backgroundColor: const Color(0xFFD4AF37),
// // //         elevation: 2,
// // //         shape: const RoundedRectangleBorder(
// // //           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
// // //         ),
// // //       ),
// // //       floatingActionButton: FloatingActionButton(
// // //         backgroundColor: const Color(0xFFD4AF37),
// // //         onPressed: _currentDocs.isEmpty ? null : _printReport,
// // //         child: const Icon(Icons.print, color: Colors.white),
// // //       ),
// // //       body: Column(
// // //         children: [
// // //           _HeaderWithRangePicker(
// // //             title: '',
// // //             onPick: () async {
// // //               final picked = await showDateRangePicker(
// // //                 context: context,
// // //                 firstDate: DateTime(2020),
// // //                 lastDate: DateTime.now(),
// // //                 initialDateRange: _selectedRange,
// // //               );
// // //               if (picked != null) setState(() => _selectedRange = picked);
// // //             },
// // //             range: _selectedRange,
// // //             gradientColors: const [Colors.blue, Color(0xFF64B5F6)],
// // //             icon: Icons.inventory_2_rounded,
// // //           ),
// // //           Expanded(
// // //             child: StreamBuilder<QuerySnapshot>(
// // //               stream: q.snapshots(),
// // //               builder: (ctx, snap) {
// // //                 if (!snap.hasData) {
// // //                   return const Center(child: CircularProgressIndicator());
// // //                 }
// // //                 final docs = snap.data!.docs;

// // //                 final scannedCount = docs.length;
// // //                 final missingCount = _isLoadingTags
// // //                     ? 0
// // //                     : (_allTags.length - scannedCount)
// // //                         .clamp(0, _allTags.length);

// // //                 if (docs.isEmpty && _allTags.isEmpty) {
// // //                   return _buildEmptyState(
// // //                     icon: Icons.inventory_2_outlined,
// // //                     title: _t('لا توجد عمليات جرد', 'No inventory actions'),
// // //                     subtitle: _t('ابدأ بعملية جرد جديدة',
// // //                         'Start a new inventory action'),
// // //                   );
// // //                 }

// // //                 final filteredDocs = _applyClientFilters(docs);
// // //                 final totals = _getTotals(filteredDocs);

// // //                 final allCategories = docs
// // //                     .map((e) => (e.data() as Map<String, dynamic>)['category'])
// // //                     .whereType<String>()
// // //                     .toSet()
// // //                     .toList();
// // //                 final allKinds = docs
// // //                     .map((e) =>
// // //                         (e.data() as Map<String, dynamic>)['payload']?['kind'])
// // //                     .whereType<String>()
// // //                     .toSet()
// // //                     .toList();
// // //                 final allTypes = docs
// // //                     .map((e) =>
// // //                         (e.data() as Map<String, dynamic>)['payload']?['type'])
// // //                     .whereType<String>()
// // //                     .toSet()
// // //                     .toList();

// // //                 if (!identical(_currentDocs, filteredDocs)) {
// // //                   WidgetsBinding.instance.addPostFrameCallback((_) {
// // //                     if (mounted) setState(() => _currentDocs = filteredDocs);
// // //                   });
// // //                 }

// // //                 return ListView.builder(
// // //                   padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
// // //                   itemCount: filteredDocs.length + 1,
// // //                   itemBuilder: (ctx, i) {
// // //                     if (i == 0) {
// // //                       return _buildHeaderSection(allCategories, allKinds,
// // //                           allTypes, totals, scannedCount, missingCount);
// // //                     }
// // //                     final doc = filteredDocs[i - 1];
// // //                     final data = doc.data() as Map<String, dynamic>;
// // //                     return RepaintBoundary(
// // //                       child: _buildItemCard(
// // //                         context: context,
// // //                         epcHex: data['epcHex'] ?? '',
// // //                         category: data['category'] as String?,
// // //                         createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
// // //                         payload: data['payload'] as Map<String, dynamic>?,
// // //                         payment: data['payment'] as Map<String, dynamic>?,
// // //                         theme: theme,
// // //                         showPrice: false,
// // //                         lang: _lang,
// // //                       ),
// // //                     );
// // //                   },
// // //                 );
// // //               },
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHeaderSection(
// // //       List<String> allCategories,
// // //       List<String> allKinds,
// // //       List<String> allTypes,
// // //       Map<String, dynamic> totals,
// // //       int scannedCount,
// // //       int missingCount) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Row(
// // //           children: [
// // //             Expanded(
// // //               flex: 2,
// // //               child: Container(
// // //                 padding:
// // //                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.green.withOpacity(0.1),
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   border: Border.all(color: Colors.green.withOpacity(0.3)),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     const Icon(Icons.inventory_2,
// // //                         color: Colors.green, size: 22),
// // //                     const SizedBox(width: 8),
// // //                     Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text(_t('تم جردها', 'Scanned'),
// // //                             style: const TextStyle(
// // //                                 color: Colors.green,
// // //                                 fontSize: 11,
// // //                                 fontWeight: FontWeight.bold)),
// // //                         Text('$scannedCount',
// // //                             style: const TextStyle(
// // //                                 color: Colors.green,
// // //                                 fontSize: 18,
// // //                                 fontWeight: FontWeight.bold)),
// // //                       ],
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //             const SizedBox(width: 8),
// // //             Expanded(
// // //               flex: 2,
// // //               child: Container(
// // //                 padding:
// // //                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.red.withOpacity(0.1),
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   border: Border.all(color: Colors.red.withOpacity(0.3)),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     const Icon(Icons.warning_amber_rounded,
// // //                         color: Colors.red, size: 22),
// // //                     const SizedBox(width: 8),
// // //                     Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text(_t('مفقود', 'Missing'),
// // //                             style: const TextStyle(
// // //                                 color: Colors.red,
// // //                                 fontSize: 11,
// // //                                 fontWeight: FontWeight.bold)),
// // //                         Text('$missingCount',
// // //                             style: const TextStyle(
// // //                                 color: Colors.red,
// // //                                 fontSize: 18,
// // //                                 fontWeight: FontWeight.bold)),
// // //                       ],
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //             const SizedBox(width: 8),
// // //             Expanded(
// // //               flex: 3,
// // //               child: ElevatedButton.icon(
// // //                 style: ElevatedButton.styleFrom(
// // //                   backgroundColor: Colors.red,
// // //                   minimumSize: const Size.fromHeight(50),
// // //                   shape: RoundedRectangleBorder(
// // //                       borderRadius: BorderRadius.circular(12)),
// // //                 ),
// // //                 icon: _isLoadingTags
// // //                     ? const SizedBox(
// // //                         width: 16,
// // //                         height: 16,
// // //                         child: CircularProgressIndicator(
// // //                             color: Colors.white, strokeWidth: 2))
// // //                     : const Icon(Icons.assignment_late,
// // //                         color: Colors.white, size: 20),
// // //                 label: Text(
// // //                   _t("عرض المفقود", "Show Missing"),
// // //                   style: const TextStyle(
// // //                       color: Colors.white,
// // //                       fontWeight: FontWeight.bold,
// // //                       fontSize: 13),
// // //                 ),
// // //                 onPressed: _isLoadingTags ? null : _calculateAndShowMissing,
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         const SizedBox(height: 12),
// // //         TextField(
// // //           controller: _searchCtrl,
// // //           onChanged: (v) => setState(() => _searchQuery = v.trim()),
// // //           decoration: InputDecoration(
// // //             hintText: _t('بحث برقم الشريحة...', 'Search EPC...'),
// // //             prefixIcon: const Icon(Icons.search, size: 20),
// // //             suffixIcon: _searchQuery.isNotEmpty
// // //                 ? IconButton(
// // //                     icon: const Icon(Icons.clear, size: 18),
// // //                     onPressed: () {
// // //                       _searchCtrl.clear();
// // //                       setState(() => _searchQuery = '');
// // //                     })
// // //                 : null,
// // //             filled: true,
// // //             fillColor: Colors.white,
// // //             border: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //                 borderSide: BorderSide.none),
// // //             contentPadding:
// // //                 const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
// // //             isDense: true,
// // //           ),
// // //         ),
// // //         const SizedBox(height: 10),
// // //         if (allCategories.isNotEmpty) ...[
// // //           Text(_t('اختر القسم', 'Select Category'),
// // //               style:
// // //                   const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
// // //           const SizedBox(height: 6),
// // //           Wrap(
// // //             spacing: 8,
// // //             runSpacing: 4,
// // //             children: allCategories.map((cat) {
// // //               final selected = _selectedCategories.contains(cat);
// // //               return FilterChip(
// // //                 label: Text(translateCategory(cat)),
// // //                 selected: selected,
// // //                 selectedColor: const Color(0xFFD4AF37).withOpacity(0.25),
// // //                 checkmarkColor: const Color(0xFFD4AF37),
// // //                 onSelected: (val) {
// // //                   setState(() {
// // //                     if (val) {
// // //                       _selectedCategories.add(cat);
// // //                     } else {
// // //                       _selectedCategories.remove(cat);
// // //                     }
// // //                     _selectedKinds.clear();
// // //                     _selectedTypes.clear();
// // //                   });
// // //                 },
// // //               );
// // //             }).toList(),
// // //           ),
// // //           const SizedBox(height: 8),
// // //         ],
// // //         if (_selectedCategories.isNotEmpty &&
// // //             (allKinds.isNotEmpty || allTypes.isNotEmpty)) ...[
// // //           InkWell(
// // //             onTap: () => setState(() => _isTypeExpanded = !_isTypeExpanded),
// // //             child: Padding(
// // //               padding: const EdgeInsets.symmetric(vertical: 4),
// // //               child: Row(
// // //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                 children: [
// // //                   Text(_t('اختر النوع', 'Select Type'),
// // //                       style: const TextStyle(
// // //                           fontSize: 15, fontWeight: FontWeight.bold)),
// // //                   Icon(_isTypeExpanded
// // //                       ? Icons.keyboard_arrow_up
// // //                       : Icons.keyboard_arrow_down),
// // //                 ],
// // //               ),
// // //             ),
// // //           ),
// // //           AnimatedCrossFade(
// // //             duration: const Duration(milliseconds: 200),
// // //             crossFadeState: _isTypeExpanded
// // //                 ? CrossFadeState.showFirst
// // //                 : CrossFadeState.showSecond,
// // //             firstChild: Wrap(
// // //               spacing: 8,
// // //               runSpacing: 4,
// // //               children: [
// // //                 ...allKinds.map((kind) {
// // //                   final selected = _selectedKinds.contains(kind);
// // //                   return FilterChip(
// // //                       label: Text(kind),
// // //                       selected: selected,
// // //                       onSelected: (val) => setState(() {
// // //                             val
// // //                                 ? _selectedKinds.add(kind)
// // //                                 : _selectedKinds.remove(kind);
// // //                           }));
// // //                 }),
// // //                 ...allTypes.map((type) {
// // //                   final selected = _selectedTypes.contains(type);
// // //                   return FilterChip(
// // //                       label: Text(type),
// // //                       selected: selected,
// // //                       onSelected: (val) => setState(() {
// // //                             val
// // //                                 ? _selectedTypes.add(type)
// // //                                 : _selectedTypes.remove(type);
// // //                           }));
// // //                 }),
// // //               ],
// // //             ),
// // //             secondChild: const SizedBox(),
// // //           ),
// // //           const SizedBox(height: 12),
// // //         ],
// // //         _buildBarChart(totals, lang: _lang),
// // //         const SizedBox(height: 12),
// // //         _TotalsCard(totals: totals, lang: _lang),
// // //         const SizedBox(height: 8),
// // //         Row(
// // //           children: [
// // //             const Icon(Icons.list_alt, color: Color(0xFFD4AF37)),
// // //             const SizedBox(width: 8),
// // //             Text(
// // //                 _t('العناصر (${_currentDocs.length})',
// // //                     'Items (${_currentDocs.length})'),
// // //                 style:
// // //                     const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
// // //           ],
// // //         ),
// // //         const SizedBox(height: 8),
// // //       ],
// // //     );
// // //   }
// // // }

// // // // ============ باقي Widgets المساعدة ============

// // // Widget _buildBarChart(Map<String, dynamic> totals,
// // //     {bool showPrice = false, String lang = 'ar'}) {
// // //   String t(String ar, String en) => lang == 'ar' ? ar : en;
// // //   final colorMap = <String, Color>{
// // //     t('عيار 18', 'Carat 18'): Colors.green,
// // //     t('عيار 21', 'Carat 21'): Colors.blue,
// // //     t('عيار 22', 'Carat 22'): Colors.orange,
// // //     t('سبائك', 'Bullion'): Colors.brown,
// // //     t('أحجار', 'Gems'): Colors.purple
// // //   };
// // //   final allLabels = lang == 'ar'
// // //       ? ['عيار 18', 'عيار 21', 'عيار 22', 'سبائك', 'أحجار']
// // //       : ['Carat 18', 'Carat 21', 'Carat 22', 'Bullion', 'Gems'];
// // //   final counts = <double>[];
// // //   final weights = <double>[];
// // //   for (final label in allLabels) {
// // //     switch (label) {
// // //       case 'عيار 18':
// // //       case 'Carat 18':
// // //         counts.add((totals['carat18Count'] ?? 0).toDouble());
// // //         weights.add((totals['carat18'] ?? 0.0) as double);
// // //         break;
// // //       case 'عيار 21':
// // //       case 'Carat 21':
// // //         counts.add((totals['carat21Count'] ?? 0).toDouble());
// // //         weights.add((totals['carat21'] ?? 0.0) as double);
// // //         break;
// // //       case 'عيار 22':
// // //       case 'Carat 22':
// // //         counts.add((totals['carat22Count'] ?? 0).toDouble());
// // //         weights.add((totals['carat22'] ?? 0.0) as double);
// // //         break;
// // //       case 'سبائك':
// // //       case 'Bullion':
// // //         counts.add((totals['bullionCount'] ?? 0).toDouble());
// // //         weights.add((totals['bullionWeight'] ?? 0.0) as double);
// // //         break;
// // //       case 'أحجار':
// // //       case 'Gems':
// // //         counts.add((totals['gemsCount'] ?? 0).toDouble());
// // //         weights.add(0.0);
// // //         break;
// // //     }
// // //   }
// // //   final maxCount = counts.reduce((a, b) => a > b ? a : b);
// // //   final maxWeight = weights.reduce((a, b) => a > b ? a : b);
// // //   final safeMaxCount = maxCount > 0 ? maxCount : 1;
// // //   final safeMaxWeight = maxWeight > 0 ? maxWeight : 1;
// // //   final barGroups = <BarChartGroupData>[];
// // //   const double rodWidth = 14;
// // //   const double barsSpace = 4;
// // //   for (var i = 0; i < allLabels.length; i++) {
// // //     final label = allLabels[i];
// // //     final baseColor = colorMap[label] ?? Colors.grey;
// // //     final rods = <BarChartRodData>[
// // //       BarChartRodData(
// // //           toY: counts[i] / safeMaxCount,
// // //           width: rodWidth,
// // //           borderRadius: BorderRadius.circular(6),
// // //           color: baseColor)
// // //     ];
// // //     if (label != t('أحجار', 'Gems')) {
// // //       rods.add(BarChartRodData(
// // //           toY: weights[i] / safeMaxWeight,
// // //           width: rodWidth,
// // //           borderRadius: BorderRadius.circular(6),
// // //           color: baseColor.withOpacity(0.60)));
// // //     }
// // //     barGroups.add(BarChartGroupData(x: i, barsSpace: barsSpace, barRods: rods));
// // //   }
// // //   return Container(
// // //     height: 180,
// // //     padding: const EdgeInsets.all(12),
// // //     decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(14),
// // //         boxShadow: [
// // //           BoxShadow(
// // //               color: Colors.black.withOpacity(.05),
// // //               blurRadius: 6,
// // //               offset: const Offset(0, 2))
// // //         ]),
// // //     child: BarChart(BarChartData(
// // //       barGroups: barGroups,
// // //       gridData: const FlGridData(show: false),
// // //       titlesData: FlTitlesData(
// // //         leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // //         topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // //         rightTitles:
// // //             const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // //         bottomTitles: AxisTitles(
// // //             sideTitles: SideTitles(
// // //                 showTitles: true,
// // //                 getTitlesWidget: (value, meta) {
// // //                   final i = value.toInt();
// // //                   if (i < 0 || i >= allLabels.length) return const SizedBox();
// // //                   return Padding(
// // //                       padding: const EdgeInsets.only(top: 4),
// // //                       child: Text(allLabels[i],
// // //                           style: const TextStyle(fontSize: 10)));
// // //                 })),
// // //       ),
// // //       borderData: FlBorderData(show: false),
// // //     )),
// // //   );
// // // }

// // // class _HeaderWithRangePicker extends StatelessWidget {
// // //   final String title;
// // //   final VoidCallback onPick;
// // //   final DateTimeRange? range;
// // //   final List<Color> gradientColors;
// // //   final IconData icon;
// // //   const _HeaderWithRangePicker(
// // //       {required this.title,
// // //       required this.onPick,
// // //       required this.range,
// // //       required this.gradientColors,
// // //       required this.icon});
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Container(
// // //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// // //       decoration: BoxDecoration(color: Colors.white, boxShadow: [
// // //         BoxShadow(
// // //             color: Colors.black.withOpacity(.05),
// // //             blurRadius: 6,
// // //             offset: const Offset(0, 2))
// // //       ]),
// // //       child: Row(
// // //         children: [
// // //           Icon(icon, color: gradientColors.first, size: 22),
// // //           const SizedBox(width: 10),
// // //           Expanded(
// // //               child: Text(
// // //                   range == null
// // //                       ? 'اختر التاريخ'
// // //                       : '${range!.start.toString().split(" ").first} → ${range!.end.toString().split(" ").first}',
// // //                   style: TextStyle(
// // //                       fontWeight: FontWeight.bold,
// // //                       fontSize: 13,
// // //                       color: gradientColors.first))),
// // //           TextButton.icon(
// // //               onPressed: onPick,
// // //               icon: const Icon(Icons.date_range, size: 18),
// // //               label: const Text('تغيير')),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // Map<String, dynamic> _calcTotalsFromDocs(List<QueryDocumentSnapshot> docs) {
// // //   double totalWeight = 0, totalWage = 0, totalCost = 0;
// // //   double totalPrice = 0, totalvisa = 0, totalcash = 0;
// // //   double bullionWeight = 0, bullionWage = 0;
// // //   int bullionCount = 0;
// // //   double totalPriceBullion = 0, totalvisaBullion = 0, totalcashBullion = 0;
// // //   double carat18 = 0, carat18Wage = 0;
// // //   int carat18Count = 0;
// // //   double totalPrice18 = 0, totalvisa18 = 0, totalcash18 = 0;
// // //   double carat21 = 0, carat21Wage = 0;
// // //   int carat21Count = 0;
// // //   double totalPrice21 = 0, totalvisa21 = 0, totalcash21 = 0;
// // //   double carat22 = 0, carat22Wage = 0;
// // //   int carat22Count = 0;
// // //   double totalPrice22 = 0, totalvisa22 = 0, totalcash22 = 0;
// // //   int gemsCount = 0;
// // //   double gemsCost = 0;
// // //   double totalPriceGems = 0, totalvisaGems = 0, totalcashGems = 0;

// // //   for (final doc in docs) {
// // //     final map = doc.data() as Map<String, dynamic>;
// // //     final payload = (map['payload'] as Map<String, dynamic>?) ?? {};
// // //     final category = map['category'] as String?;
// // //     final payment = (map['payment'] as Map<String, dynamic>?) ?? {};
// // //     final price = _asDouble(payment['total']);
// // //     final visa = _asDouble(payment['visa']);
// // //     final cash = _asDouble(payment['cash']);
// // //     totalPrice += price;
// // //     totalvisa += visa;
// // //     totalcash += cash;

// // //     if (category == 'gold') {
// // //       final weight = _asDouble(payload['weight']);
// // //       final wage = _asDouble(payload['wage']);
// // //       final carat = payload['carat']?.toString();
// // //       totalWeight += weight;
// // //       totalWage += wage;
// // //       if (carat == '18') {
// // //         carat18 += weight;
// // //         carat18Wage += wage;
// // //         carat18Count++;
// // //         totalPrice18 += price;
// // //         totalvisa18 += visa;
// // //         totalcash18 += cash;
// // //       } else if (carat == '21') {
// // //         carat21 += weight;
// // //         carat21Wage += wage;
// // //         carat21Count++;
// // //         totalPrice21 += price;
// // //         totalvisa21 += visa;
// // //         totalcash21 += cash;
// // //       } else if (carat == '22') {
// // //         carat22 += weight;
// // //         carat22Wage += wage;
// // //         carat22Count++;
// // //         totalPrice22 += price;
// // //         totalvisa22 += visa;
// // //         totalcash22 += cash;
// // //       }
// // //     } else if (category == 'gem') {
// // //       final cost = _asDouble(payload['cost']);
// // //       totalCost += cost;
// // //       gemsCost += cost;
// // //       gemsCount++;
// // //       totalPriceGems += price;
// // //       totalvisaGems += visa;
// // //       totalcashGems += cash;
// // //     } else if (category == 'bullion') {
// // //       final weight = _asDouble(payload['weight']);
// // //       final wage = _asDouble(payload['wage']);
// // //       totalWeight += weight;
// // //       totalWage += wage;
// // //       bullionWeight += weight;
// // //       bullionWage += wage;
// // //       bullionCount++;
// // //       totalPriceBullion += price;
// // //       totalvisaBullion += visa;
// // //       totalcashBullion += cash;
// // //     }
// // //   }
// // //   return {
// // //     'count': docs.length,
// // //     'totalWeight': totalWeight,
// // //     'totalWage': totalWage,
// // //     'totalCost': totalCost,
// // //     'totalPrice': totalPrice,
// // //     'totalvisa': totalvisa,
// // //     'totalcash': totalcash,
// // //     'bullionWeight': bullionWeight,
// // //     'bullionWage': bullionWage,
// // //     'bullionCount': bullionCount,
// // //     'bullionPrice': totalPriceBullion,
// // //     'totalvisaBullion': totalvisaBullion,
// // //     'totalcashBullion': totalcashBullion,
// // //     'carat18': carat18,
// // //     'carat18Wage': carat18Wage,
// // //     'carat18Count': carat18Count,
// // //     'carat18Price': totalPrice18,
// // //     'totalvisa18': totalvisa18,
// // //     'totalcash18': totalcash18,
// // //     'carat21': carat21,
// // //     'carat21Wage': carat21Wage,
// // //     'carat21Count': carat21Count,
// // //     'carat21Price': totalPrice21,
// // //     'totalvisa21': totalvisa21,
// // //     'totalcash21': totalcash21,
// // //     'carat22': carat22,
// // //     'carat22Wage': carat22Wage,
// // //     'carat22Count': carat22Count,
// // //     'carat22Price': totalPrice22,
// // //     'totalvisa22': totalvisa22,
// // //     'totalcash22': totalcash22,
// // //     'gemsCount': gemsCount,
// // //     'gemsCost': gemsCost,
// // //     'gemsPrice': totalPriceGems,
// // //     'totalvisaGems': totalvisaGems,
// // //     'totalcashGems': totalcashGems,
// // //   };
// // // }

// // // double _asDouble(dynamic v) {
// // //   if (v == null) return 0;
// // //   if (v is num) return v.toDouble();
// // //   final s = v.toString().trim();
// // //   if (s.isEmpty) return 0;
// // //   return double.tryParse(s) ?? 0;
// // // }

// // // class _TotalsCard extends StatelessWidget {
// // //   final Map<String, dynamic> totals;
// // //   final bool showPrice;
// // //   final String lang;
// // //   const _TotalsCard(
// // //       {required this.totals, this.showPrice = false, this.lang = 'ar'});
// // //   String t(String ar, String en) => lang == 'ar' ? ar : en;

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Card(
// // //       color: Colors.black,
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
// // //       elevation: 4,
// // //       margin: EdgeInsets.zero,
// // //       child: Theme(
// // //         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
// // //         child: ExpansionTile(
// // //           iconColor: const Color(0xFFD4AF37),
// // //           collapsedIconColor: const Color(0xFFD4AF37),
// // //           title: Text("📊 ${t("الإجماليات", "Totals")}",
// // //               style: const TextStyle(
// // //                   fontSize: 16,
// // //                   fontWeight: FontWeight.bold,
// // //                   color: Colors.white)),
// // //           children: [
// // //             Padding(
// // //               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
// // //               child: Column(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 children: [
// // //                   _deptSection("⭐ ${t("عيار 18", "18 Carat")}", [
// // //                     _row(Icons.format_list_numbered, t('عدد', 'Count'),
// // //                         totals['carat18Count'].toString()),
// // //                     _row(Icons.scale, t('وزن', 'Weight'),
// // //                         '${(totals['carat18'] as double).toStringAsFixed(2)} جم'),
// // //                     _row(Icons.attach_money, t('أجر', 'Wage'),
// // //                         (totals['carat18Wage'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('كاش', 'Cash'),
// // //                           (totals['totalcash18'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('شبكة', 'Visa'),
// // //                           (totals['totalvisa18'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(
// // //                           Icons.attach_money,
// // //                           t('سعر', 'Price'),
// // //                           (totals['carat18Price'] as double)
// // //                               .toStringAsFixed(2)),
// // //                   ]),
// // //                   _deptSection("⭐ ${t("عيار 21", "21 Carat")}", [
// // //                     _row(Icons.format_list_numbered, t('عدد', 'Count'),
// // //                         totals['carat21Count'].toString()),
// // //                     _row(Icons.scale, t('وزن', 'Weight'),
// // //                         '${(totals['carat21'] as double).toStringAsFixed(2)} جم'),
// // //                     _row(Icons.attach_money, t('أجر', 'Wage'),
// // //                         (totals['carat21Wage'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('كاش', 'Cash'),
// // //                           (totals['totalcash21'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('شبكة', 'Visa'),
// // //                           (totals['totalvisa21'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(
// // //                           Icons.attach_money,
// // //                           t('سعر', 'Price'),
// // //                           (totals['carat21Price'] as double)
// // //                               .toStringAsFixed(2)),
// // //                   ]),
// // //                   _deptSection("⭐ ${t("عيار 22", "22 Carat")}", [
// // //                     _row(Icons.format_list_numbered, t('عدد', 'Count'),
// // //                         totals['carat22Count'].toString()),
// // //                     _row(Icons.scale, t('وزن', 'Weight'),
// // //                         '${(totals['carat22'] as double).toStringAsFixed(2)} جم'),
// // //                     _row(Icons.attach_money, t('أجر', 'Wage'),
// // //                         (totals['carat22Wage'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('كاش', 'Cash'),
// // //                           (totals['totalcash22'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('شبكة', 'Visa'),
// // //                           (totals['totalvisa22'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(
// // //                           Icons.attach_money,
// // //                           t('سعر', 'Price'),
// // //                           (totals['carat22Price'] as double)
// // //                               .toStringAsFixed(2)),
// // //                   ]),
// // //                   _deptSection("🏅 ${t("السبائك", "Bullions")}", [
// // //                     _row(Icons.format_list_numbered, t('عدد', 'Count'),
// // //                         totals['bullionCount'].toString()),
// // //                     _row(Icons.scale, t('وزن', 'Weight'),
// // //                         '${(totals['bullionWeight'] as double).toStringAsFixed(2)} جم'),
// // //                     _row(Icons.attach_money, t('أجر', 'Wage'),
// // //                         (totals['bullionWage'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(
// // //                           Icons.attach_money,
// // //                           t('سعر', 'Price'),
// // //                           (totals['bullionPrice'] as double)
// // //                               .toStringAsFixed(2)),
// // //                   ]),
// // //                   _deptSection("💎 ${t("الأحجار", "Gems")}", [
// // //                     _row(Icons.format_list_numbered, t('عدد', 'Count'),
// // //                         totals['gemsCount'].toString()),
// // //                     _row(Icons.attach_money, t('تكلفة', 'Cost'),
// // //                         (totals['gemsCost'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('سعر', 'Price'),
// // //                           (totals['gemsPrice'] as double).toStringAsFixed(2)),
// // //                   ]),
// // //                   _deptSection("📌 ${t("الملخص العام", "General")}", [
// // //                     _row(
// // //                         Icons.format_list_numbered,
// // //                         t('إجمالي الشرائح', 'Total'),
// // //                         totals['count'].toString()),
// // //                     _row(Icons.scale, t('إجمالي الوزن', 'Total W'),
// // //                         '${(totals['totalWeight'] as double).toStringAsFixed(2)} جم'),
// // //                     _row(Icons.attach_money, t('إجمالي الأجر', 'Total Wage'),
// // //                         (totals['totalWage'] as double).toStringAsFixed(2)),
// // //                     _row(Icons.attach_money, t('إجمالي التكلفة', 'Cost'),
// // //                         (totals['totalCost'] as double).toStringAsFixed(2)),
// // //                     if (showPrice)
// // //                       _row(Icons.attach_money, t('إجمالي السعر', 'Total Price'),
// // //                           (totals['totalPrice'] as double).toStringAsFixed(2)),
// // //                   ]),
// // //                 ],
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _deptSection(String title, List<Widget> rows) {
// // //     return Padding(
// // //       padding: const EdgeInsets.only(bottom: 8),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           Text(title,
// // //               style: const TextStyle(
// // //                   fontWeight: FontWeight.bold,
// // //                   fontSize: 14,
// // //                   color: Colors.white)),
// // //           const SizedBox(height: 4),
// // //           ...rows,
// // //           const Divider(color: Colors.white24, height: 14),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   static Widget _row(IconData icon, String label, String value) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 2),
// // //       child: Row(
// // //         children: [
// // //           Icon(icon, size: 14, color: const Color(0xFFD4AF37)),
// // //           const SizedBox(width: 6),
// // //           Text('$label: ',
// // //               style: const TextStyle(
// // //                   fontWeight: FontWeight.bold,
// // //                   fontSize: 13,
// // //                   color: Colors.white)),
// // //           Expanded(
// // //               child: Text(value,
// // //                   style: const TextStyle(
// // //                       fontWeight: FontWeight.w600,
// // //                       fontSize: 13,
// // //                       color: Colors.white))),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // Widget _buildEmptyState(
// // //     {required IconData icon, required String title, required String subtitle}) {
// // //   return Center(
// // //     child: Column(
// // //       mainAxisAlignment: MainAxisAlignment.center,
// // //       children: [
// // //         Container(
// // //             padding: const EdgeInsets.all(24),
// // //             decoration: BoxDecoration(
// // //                 color: Colors.grey.shade100,
// // //                 borderRadius: BorderRadius.circular(20)),
// // //             child: Icon(icon, size: 48, color: Colors.grey.shade400)),
// // //         const SizedBox(height: 16),
// // //         Text(title,
// // //             style: TextStyle(
// // //                 fontSize: 16,
// // //                 fontWeight: FontWeight.w600,
// // //                 color: Colors.grey.shade600)),
// // //         const SizedBox(height: 8),
// // //         Text(subtitle,
// // //             style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
// // //       ],
// // //     ),
// // //   );
// // // }

// // // // ✅ دالة بناء الكارت بعد التعديل (عرض البيانات بالعربي)
// // // Widget _buildItemCard(
// // //     {required BuildContext context,
// // //     required String epcHex,
// // //     required String? category,
// // //     required DateTime? createdAt,
// // //     required Map<String, dynamic>? payload,
// // //     required Map<String, dynamic>? payment,
// // //     required ThemeData theme,
// // //     required bool showPrice,
// // //     required String lang,
// // //     Widget? extraAction}) {
// // //   String t(String ar, String en) => lang == 'ar' ? ar : en;
// // //   IconData categoryIcon;
// // //   Color categoryColor;
// // //   String categoryName;
// // //   switch (category) {
// // //     case 'gold':
// // //       categoryIcon = Icons.workspace_premium_rounded;
// // //       categoryColor = const Color(0xFFD4AF37);
// // //       categoryName = t('ذهب', 'Gold');
// // //       break;
// // //     case 'gem':
// // //       categoryIcon = Icons.diamond_rounded;
// // //       categoryColor = Colors.purple;
// // //       categoryName = t('أحجار كريمة', 'Gems');
// // //       break;
// // //     case 'scrap':
// // //       categoryIcon = Icons.recycling_rounded;
// // //       categoryColor = Colors.orange;
// // //       categoryName = t('كسر', 'Scrap');
// // //       break;
// // //     case 'bullion':
// // //       categoryIcon = Icons.account_balance;
// // //       categoryColor = const Color(0xFFD4AF37);
// // //       categoryName = t('سبائك', 'Bullion');
// // //       break;
// // //     default:
// // //       categoryIcon = Icons.help_outline_rounded;
// // //       categoryColor = Colors.grey;
// // //       categoryName = t('غير محدد', 'Unknown');
// // //   }

// // //   return Container(
// // //     margin: const EdgeInsets.only(bottom: 10),
// // //     decoration: BoxDecoration(
// // //         color: Colors.black,
// // //         borderRadius: BorderRadius.circular(12),
// // //         border: Border.all(color: categoryColor.withOpacity(0.25))),
// // //     child: Theme(
// // //       data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
// // //       child: ExpansionTile(
// // //         iconColor: categoryColor,
// // //         collapsedIconColor: categoryColor,
// // //         tilePadding: const EdgeInsets.symmetric(horizontal: 12),
// // //         leading: Container(
// // //             padding: const EdgeInsets.all(6),
// // //             decoration: BoxDecoration(
// // //                 color: categoryColor.withOpacity(0.15),
// // //                 borderRadius: BorderRadius.circular(8)),
// // //             child: Icon(categoryIcon, color: categoryColor, size: 18)),
// // //         title: Text(epcHex,
// // //             style: const TextStyle(
// // //                 color: Colors.white,
// // //                 fontFamily: 'monospace',
// // //                 fontWeight: FontWeight.w600,
// // //                 fontSize: 13)),
// // //         subtitle: Padding(
// // //           padding: const EdgeInsets.only(top: 4),
// // //           child: Row(
// // //             children: [
// // //               Container(
// // //                   padding:
// // //                       const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
// // //                   decoration: BoxDecoration(
// // //                       color: categoryColor.withOpacity(0.2),
// // //                       borderRadius: BorderRadius.circular(6)),
// // //                   child: Text(categoryName,
// // //                       style: TextStyle(
// // //                           color: categoryColor,
// // //                           fontSize: 10,
// // //                           fontWeight: FontWeight.bold))),
// // //               const SizedBox(width: 6),
// // //               if (createdAt != null)
// // //                 Text(createdAt.toString().split('.').first,
// // //                     style:
// // //                         const TextStyle(color: Colors.white70, fontSize: 10)),
// // //             ],
// // //           ),
// // //         ),
// // //         children: [
// // //           if (payload != null)
// // //             Container(
// // //               padding: const EdgeInsets.all(12),
// // //               decoration: const BoxDecoration(
// // //                   color: Colors.black,
// // //                   borderRadius:
// // //                       BorderRadius.vertical(bottom: Radius.circular(12))),
// // //               child: Row(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 children: [
// // //                   // ✅ القسم الأيسر: البيانات المعروضة بالعربي
// // //                   Expanded(
// // //                     flex: 2,
// // //                     child: Directionality(
// // //                       textDirection: ui.TextDirection.rtl,
// // //                       child: Column(
// // //                         crossAxisAlignment: CrossAxisAlignment.start,
// // //                         children: [
// // //                           if (payload['carat'] != null &&
// // //                               payload['carat'].toString().isNotEmpty)
// // //                             _buildCustomRow(Icons.grade_rounded, 'العيار',
// // //                                 '${payload['carat']}', categoryColor),
// // //                           if (payload['weight'] != null &&
// // //                               payload['weight'].toString().isNotEmpty)
// // //                             _buildCustomRow(Icons.scale_rounded, 'الوزن',
// // //                                 '${payload['weight']} جم', categoryColor),
// // //                           if (payload['wage'] != null &&
// // //                               payload['wage'].toString().isNotEmpty)
// // //                             _buildCustomRow(
// // //                                 Icons.attach_money_rounded,
// // //                                 'المصنعية',
// // //                                 '${payload['wage']}',
// // //                                 categoryColor),
// // //                           if (payload['cost'] != null &&
// // //                               payload['cost'].toString().isNotEmpty)
// // //                             _buildCustomRow(Icons.payments_rounded, 'التكلفة',
// // //                                 '${payload['cost']}', categoryColor),
// // //                           if (payload['type'] != null &&
// // //                               payload['type'].toString().isNotEmpty)
// // //                             _buildCustomRow(Icons.diamond_rounded, 'النوع',
// // //                                 '${payload['type']}', categoryColor),
// // //                           if (payload['kind'] != null &&
// // //                               payload['kind'].toString().isNotEmpty)
// // //                             _buildCustomRow(Icons.category_rounded, 'الصنف',
// // //                                 '${payload['kind']}', categoryColor),
// // //                           if (payload['qrCode'] != null &&
// // //                               payload['qrCode'].toString().isNotEmpty)
// // //                             _buildCustomRow(Icons.qr_code_rounded, 'الباركود',
// // //                                 '${payload['qrCode']}', categoryColor),
// // //                           if (payment != null && showPrice) ...[
// // //                             const Divider(color: Colors.white24),
// // //                             ...payment.entries.map((entry) => Padding(
// // //                                   padding:
// // //                                       const EdgeInsets.symmetric(vertical: 2),
// // //                                   child: Row(children: [
// // //                                     const Icon(Icons.payment_rounded,
// // //                                         size: 14, color: Colors.greenAccent),
// // //                                     const SizedBox(width: 6),
// // //                                     Flexible(
// // //                                         child: Text(
// // //                                             '${t(entry.key, entry.key)}: ${entry.value}',
// // //                                             style: const TextStyle(
// // //                                                 color: Colors.white,
// // //                                                 fontSize: 12)))
// // //                                   ]),
// // //                                 )),
// // //                           ],
// // //                         ],
// // //                       ),
// // //                     ),
// // //                   ),
// // //                   if (extraAction != null) ...[
// // //                     const SizedBox(width: 6),
// // //                     extraAction
// // //                   ],
// // //                   const SizedBox(width: 6),

// // //                   // ✅ القسم الأيمن: الباركود والصور
// // //                   Expanded(
// // //                     flex: 1,
// // //                     child: Column(
// // //                       mainAxisAlignment: MainAxisAlignment.center,
// // //                       children: [
// // //                         if (payload['qrCode'] != null)
// // //                           Center(
// // //                             child: (payload['showQr'] == true)
// // //                                 ? QrImageView(
// // //                                     data: payload['qrCode'],
// // //                                     version: QrVersions.auto,
// // //                                     size: 80.0,
// // //                                     backgroundColor: Colors.white)
// // //                                 : Container(
// // //                                     color: Colors.white,
// // //                                     padding: const EdgeInsets.all(3),
// // //                                     child: BarcodeWidget(
// // //                                         barcode: Barcode.code128(),
// // //                                         data: payload['qrCode'],
// // //                                         width: 90,
// // //                                         height: 34)),
// // //                           ),
// // //                         if (payment == null && !showPrice) ...[
// // //                           const SizedBox(height: 6),
// // //                           GestureDetector(
// // //                             onTap: () => _showImages(context, epcHex, lang, t),
// // //                             child: Column(
// // //                               children: [
// // //                                 Container(
// // //                                     padding: const EdgeInsets.all(10),
// // //                                     decoration: BoxDecoration(
// // //                                         color: Colors.grey.withOpacity(0.2),
// // //                                         shape: BoxShape.circle),
// // //                                     child: const Icon(Icons.image,
// // //                                         color: Colors.white, size: 22)),
// // //                                 const SizedBox(height: 4),
// // //                                 Text(t('الصور', 'Images'),
// // //                                     style: const TextStyle(
// // //                                         color: Colors.white,
// // //                                         fontSize: 10,
// // //                                         fontWeight: FontWeight.bold)),
// // //                               ],
// // //                             ),
// // //                           ),
// // //                         ]
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //         ],
// // //       ),
// // //     ),
// // //   );
// // // }

// // // // ✅ دالة مساعدة لبناء الصفوف باللون والأيقونة المطلوبة
// // // Widget _buildCustomRow(IconData icon, String label, String value, Color color) {
// // //   return Padding(
// // //     padding: const EdgeInsets.symmetric(vertical: 3),
// // //     child: Row(
// // //       children: [
// // //         Icon(icon, size: 14, color: color),
// // //         const SizedBox(width: 6),
// // //         Text('$label: ',
// // //             style: const TextStyle(
// // //                 fontWeight: FontWeight.bold,
// // //                 fontSize: 12,
// // //                 color: Colors.white70)),
// // //         Expanded(
// // //           child: Text(value,
// // //               style: const TextStyle(
// // //                   color: Colors.white,
// // //                   fontSize: 12,
// // //                   fontWeight: FontWeight.w600)),
// // //         ),
// // //       ],
// // //     ),
// // //   );
// // // }

// // // Future<void> _showImages(BuildContext context, String epcHex, String lang,
// // //     String Function(String, String) t) async {
// // //   final uid = FirebaseAuth.instance.currentUser!.uid;
// // //   final storageRef = FirebaseStorage.instance
// // //       .ref()
// // //       .child('images')
// // //       .child('users')
// // //       .child(uid)
// // //       .child(epcHex);
// // //   try {
// // //     final result = await storageRef.listAll();
// // //     if (result.items.isEmpty) {
// // //       if (!context.mounted) return;
// // //       ScaffoldMessenger.of(context).showSnackBar(
// // //           SnackBar(content: Text(t('لا يوجد صور محفوظة', 'No images'))));
// // //       return;
// // //     }
// // //     final urls = await Future.wait(result.items.map((r) => r.getDownloadURL()));
// // //     if (!context.mounted) return;
// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => Dialog(
// // //         child: Container(
// // //           width: double.maxFinite,
// // //           padding: const EdgeInsets.all(8),
// // //           child: Column(
// // //             mainAxisSize: MainAxisSize.min,
// // //             children: [
// // //               Text(t('صور الشريحة', 'Chip Images'),
// // //                   style: const TextStyle(fontWeight: FontWeight.bold)),
// // //               const SizedBox(height: 8),
// // //               SizedBox(
// // //                   height: 400,
// // //                   child: ListView.builder(
// // //                       scrollDirection: Axis.horizontal,
// // //                       itemCount: urls.length,
// // //                       itemBuilder: (_, i) => Padding(
// // //                           padding: const EdgeInsets.all(4),
// // //                           child: Image.network(urls[i])))),
// // //               TextButton(
// // //                   onPressed: () => Navigator.pop(context),
// // //                   child: Text(t('إغلاق', 'Close'))),
// // //             ],
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   } catch (_) {
// // //     if (!context.mounted) return;
// // //     ScaffoldMessenger.of(context)
// // //         .showSnackBar(SnackBar(content: Text(t('فشل تحميل الصور', 'Failed'))));
// // //   }
// // // // }
// // // import 'dart:ui' as ui;
// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:fl_chart/fl_chart.dart';
// // // import 'package:flutter/services.dart';
// // // import 'package:firebase_storage/firebase_storage.dart';
// // // import 'package:firebase_auth/firebase_auth.dart';
// // // import 'package:qr_flutter/qr_flutter.dart';
// // // import 'package:barcode_widget/barcode_widget.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:shared_preferences/shared_preferences.dart';
// // // import 'package:pdf/pdf.dart';
// // // import 'package:pdf/widgets.dart' as pw;
// // // import 'package:printing/printing.dart';
// // // import '../services/firestore_service.dart';

// // // class GardPage extends StatefulWidget {
// // //   const GardPage({super.key});

// // //   @override
// // //   State<GardPage> createState() => _GardPageState();
// // // }

// // // class _GardPageState extends State<GardPage> {
// // //   DateTimeRange? _selectedRange;
// // //   final Set<String> _selectedCategories = {};
// // //   final Set<String> _selectedKinds = {};
// // //   final Set<String> _selectedTypes = {};
// // //   bool _isTypeExpanded = false;

// // //   String _lang = 'ar';
// // //   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
// // //   List<QueryDocumentSnapshot> _currentDocs = [];

// // //   // ✅ كاش
// // //   Map<String, dynamic>? _cachedTotals;
// // //   String _cachedTotalsKey = '';
// // //   String _searchQuery = '';
// // //   final TextEditingController _searchCtrl = TextEditingController();

// // //   // ✅ بيانات المفقود
// // //   List<Map<String, dynamic>> _allTags = [];
// // //   bool _isLoadingTags = false;

// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadLanguage();
// // //     _fetchAllTags(); // جلب كل الشرائح للحساب
// // //     final now = DateTime.now();
// // //     final startOfDay = DateTime(now.year, now.month, now.day);
// // //     final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
// // //     _selectedRange = DateTimeRange(start: startOfDay, end: endOfDay);
// // //   }

// // //   Future<void> _fetchAllTags() async {
// // //     setState(() => _isLoadingTags = true);
// // //     try {
// // //       final tags = await FS.getAllEpcAndQr();
// // //       if (mounted) {
// // //         setState(() {
// // //           _allTags = tags;
// // //           _isLoadingTags = false;
// // //         });
// // //       }
// // //     } catch (e) {
// // //       if (mounted) setState(() => _isLoadingTags = false);
// // //     }
// // //   }

// // //   Future<void> _loadLanguage() async {
// // //     final prefs = await SharedPreferences.getInstance();
// // //     setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
// // //   }

// // //   @override
// // //   void dispose() {
// // //     _searchCtrl.dispose();
// // //     super.dispose();
// // //   }

// // //   static String translateCategory(String? category) {
// // //     switch (category) {
// // //       case 'bullion':
// // //         return "سبائك";
// // //       case 'gem':
// // //         return "أحجار";
// // //       case 'gold':
// // //         return "ذهب";
// // //       case 'scrap':
// // //         return "كسر";
// // //       default:
// // //         return "غير محدد";
// // //     }
// // //   }

// // //   // ✅ نحسب الإجماليات مرة واحدة ونعمل cache
// // //   Map<String, dynamic> _getTotals(List<QueryDocumentSnapshot> docs) {
// // //     final key = '${docs.length}_${identityHashCode(docs)}';
// // //     if (_cachedTotals != null && _cachedTotalsKey == key) {
// // //       return _cachedTotals!;
// // //     }
// // //     _cachedTotals = _calcTotalsFromDocs(docs);
// // //     _cachedTotalsKey = key;
// // //     return _cachedTotals!;
// // //   }

// // //   Map<String, dynamic> _calcTotalsFromDocs(List<QueryDocumentSnapshot> docs) {
// // //     double totalWeight = 0, totalWage = 0, totalCost = 0;
// // //     int totalCount = docs.length;
// // //     int carat18Count = 0, carat21Count = 0, carat22Count = 0;
// // //     double carat18Weight = 0, carat21Weight = 0, carat22Weight = 0;
// // //     int bullionCount = 0, gemCount = 0, scrapCount = 0;
// // //     double bullionWeight = 0, scrapWeight = 0;

// // //     for (var doc in docs) {
// // //       final data = doc.data() as Map<String, dynamic>;
// // //       final payload = data['payload'] as Map<String, dynamic>? ?? {};
// // //       final category = data['category']?.toString();
// // //       final weight = double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;
// // //       final wage = double.tryParse(payload['wage']?.toString() ?? '0') ?? 0;
// // //       final cost = double.tryParse(payload['cost']?.toString() ?? '0') ?? 0;

// // //       totalWeight += weight;
// // //       totalWage += wage;
// // //       totalCost += cost;

// // //       if (category == 'gold') {
// // //         final carat = payload['carat']?.toString();
// // //         if (carat == '18') {
// // //           carat18Count++;
// // //           carat18Weight += weight;
// // //         }
// // //         if (carat == '21') {
// // //           carat21Count++;
// // //           carat21Weight += weight;
// // //         }
// // //         if (carat == '22') {
// // //           carat22Count++;
// // //           carat22Weight += weight;
// // //         }
// // //       } else if (category == 'bullion') {
// // //         bullionCount++;
// // //         bullionWeight += weight;
// // //       } else if (category == 'gem') {
// // //         gemCount++;
// // //       } else if (category == 'scrap') {
// // //         scrapCount++;
// // //         scrapWeight += weight;
// // //       }
// // //     }

// // //     return {
// // //       'count': totalCount,
// // //       'totalWeight': totalWeight,
// // //       'totalWage': totalWage,
// // //       'totalCost': totalCost,
// // //       'carat18Count': carat18Count,
// // //       'carat21Count': carat21Count,
// // //       'carat22Count': carat22Count,
// // //       'carat18': carat18Weight,
// // //       'carat21': carat21Weight,
// // //       'carat22': carat22Weight,
// // //       'bullionCount': bullionCount,
// // //       'bullionWeight': bullionWeight,
// // //       'gemCount': gemCount,
// // //       'scrapCount': scrapCount,
// // //       'scrapWeight': scrapWeight,
// // //     };
// // //   }

// // //   // ================= المفقود =================
// // //   // ✅ بما أن قاعدة البيانات الآن تحفظ المفقود، نعرضها مباشرة
// // //   void _calculateAndShowMissing() {
// // //     if (_currentDocs.isEmpty) {
// // //       _showNoMissingDialog();
// // //       return;
// // //     }

// // //     final missingByDepartment = <String, List<Map<String, dynamic>>>{};

// // //     for (var doc in _currentDocs) {
// // //       final item = doc.data() as Map<String, dynamic>;
// // //       final payload = item['payload'] as Map<String, dynamic>? ?? {};
// // //       final kind = payload['kind']?.toString();
// // //       final type = payload['type']?.toString();
// // //       final category = item['category']?.toString().toLowerCase();

// // //       String department = 'غير محدد';
// // //       if (category == 'bullion') {
// // //         department = 'سبائك';
// // //       } else if (category == 'gem') {
// // //         department = 'أحجار';
// // //       } else if (kind != null && kind.trim().isNotEmpty) {
// // //         department = kind;
// // //       } else if (type != null && type.trim().isNotEmpty) {
// // //         department = type;
// // //       }

// // //       missingByDepartment.putIfAbsent(department, () => []);
// // //       missingByDepartment[department]!.add(item);
// // //     }

// // //     _showMissingDialog(missingByDepartment);
// // //   }

// // //   void _showNoMissingDialog() {
// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => AlertDialog(
// // //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// // //         content: Column(
// // //           mainAxisSize: MainAxisSize.min,
// // //           children: const [
// // //             Icon(Icons.verified, color: Colors.green, size: 60),
// // //             SizedBox(height: 12),
// // //             Text("لا يوجد عناصر مفقودة",
// // //                 textAlign: TextAlign.center,
// // //                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// // //             SizedBox(height: 6),
// // //             Text("تم جرد جميع العناصر بنجاح", textAlign: TextAlign.center),
// // //           ],
// // //         ),
// // //         actions: [
// // //           TextButton(
// // //               onPressed: () => Navigator.pop(context),
// // //               child: const Text("حسناً"))
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   void _showMissingDialog(
// // //       Map<String, List<Map<String, dynamic>>> missingByDept) {
// // //     final flatList = <Map<String, dynamic>>[];

// // //     final entries = missingByDept.entries.toList();
// // //     entries.sort((a, b) {
// // //       if (a.key == 'غير محدد' && b.key != 'غير محدد') return 1;
// // //       if (a.key != 'غير محدد' && b.key == 'غير محدد') return -1;
// // //       return 0;
// // //     });

// // //     for (final entry in entries) {
// // //       flatList.add(
// // //           {'type': 'header', 'dept': entry.key, 'count': entry.value.length});
// // //       for (final item in entry.value) {
// // //         flatList.add({'type': 'item', 'data': item});
// // //       }
// // //     }

// // //     showDialog(
// // //       context: context,
// // //       builder: (_) => Directionality(
// // //         textDirection: ui.TextDirection.rtl,
// // //         child: Dialog(
// // //           insetPadding: const EdgeInsets.all(12),
// // //           shape:
// // //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// // //           child: SizedBox(
// // //             height: MediaQuery.of(context).size.height * 0.85,
// // //             child: Column(
// // //               children: [
// // //                 Container(
// // //                   padding: const EdgeInsets.all(14),
// // //                   decoration: const BoxDecoration(
// // //                       color: Color(0xFFD4AF37),
// // //                       borderRadius:
// // //                           BorderRadius.vertical(top: Radius.circular(16))),
// // //                   child: Row(
// // //                     children: [
// // //                       const Icon(Icons.warning_amber_rounded,
// // //                           color: Colors.white),
// // //                       const SizedBox(width: 8),
// // //                       Expanded(
// // //                           child: Text(
// // //                               'العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
// // //                               style: const TextStyle(
// // //                                   color: Colors.white,
// // //                                   fontWeight: FontWeight.bold,
// // //                                   fontSize: 16))),
// // //                       IconButton(
// // //                           icon: const Icon(Icons.close, color: Colors.white),
// // //                           onPressed: () => Navigator.pop(context)),
// // //                     ],
// // //                   ),
// // //                 ),
// // //                 Expanded(
// // //                   child: ListView.builder(
// // //                     padding: const EdgeInsets.symmetric(vertical: 8),
// // //                     itemCount: flatList.length,
// // //                     itemBuilder: (ctx, i) {
// // //                       final row = flatList[i];
// // //                       if (row['type'] == 'header') {
// // //                         return Padding(
// // //                           padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
// // //                           child: Row(
// // //                             children: [
// // //                               const Icon(Icons.folder,
// // //                                   color: Colors.red, size: 20),
// // //                               const SizedBox(width: 6),
// // //                               Text('${row['dept']} (${row['count']})',
// // //                                   style: const TextStyle(
// // //                                       fontSize: 15,
// // //                                       fontWeight: FontWeight.bold,
// // //                                       color: Colors.red)),
// // //                             ],
// // //                           ),
// // //                         );
// // //                       }
// // //                       return _buildMissingItemTile(
// // //                           row['data'] as Map<String, dynamic>);
// // //                     },
// // //                   ),
// // //                 ),
// // //               ],
// // //             ),
// // //           ),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildMissingItemTile(Map<String, dynamic> item) {
// // //     final payload = item['payload'] as Map<String, dynamic>? ?? {};
// // //     return Card(
// // //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
// // //       elevation: 1,
// // //       child: ListTile(
// // //         dense: true,
// // //         leading: const Icon(Icons.qr_code, color: Color(0xFFD4AF37)),
// // //         title: Text(item['epcHex']?.toString() ?? '-',
// // //             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// // //         subtitle: Text(
// // //           [
// // //             if (payload['carat'] != null) "عيار: ${payload['carat']}",
// // //             if (payload['weight'] != null) "وزن: ${payload['weight']}",
// // //             if (payload['type'] != null) "نوع: ${payload['type']}",
// // //             if (payload['kind'] != null) "صنف: ${payload['kind']}",
// // //           ].join(' • '),
// // //           style: const TextStyle(fontSize: 11),
// // //         ),
// // //         trailing: IconButton(
// // //           icon: const Icon(Icons.image, color: Colors.blue, size: 20),
// // //           onPressed: () => _showItemImages(item['epcHex']?.toString()),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Future<void> _showItemImages(String? epcHex) async {
// // //     if (epcHex == null || epcHex.isEmpty) return;
// // //     final uid = FirebaseAuth.instance.currentUser!.uid;
// // //     final storageRef = FirebaseStorage.instance
// // //         .ref()
// // //         .child('images')
// // //         .child('users')
// // //         .child(uid)
// // //         .child(epcHex);

// // //     try {
// // //       final result = await storageRef.listAll();
// // //       if (result.items.isEmpty) {
// // //         if (!mounted) return;
// // //         ScaffoldMessenger.of(context)
// // //             .showSnackBar(const SnackBar(content: Text('لا يوجد صور محفوظة')));
// // //         return;
// // //       }
// // //       final urls =
// // //           await Future.wait(result.items.map((ref) => ref.getDownloadURL()));
// // //       if (!mounted) return;
// // //       showDialog(
// // //         context: context,
// // //         builder: (_) => Dialog(
// // //           child: Container(
// // //             padding: const EdgeInsets.all(8),
// // //             width: double.maxFinite,
// // //             child: Column(
// // //               mainAxisSize: MainAxisSize.min,
// // //               children: [
// // //                 const Text("صور الشريحة",
// // //                     style:
// // //                         TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// // //                 const SizedBox(height: 8),
// // //                 SizedBox(
// // //                     height: 400,
// // //                     child: ListView.builder(
// // //                         scrollDirection: Axis.horizontal,
// // //                         itemCount: urls.length,
// // //                         itemBuilder: (_, i) => Padding(
// // //                             padding: const EdgeInsets.all(4),
// // //                             child: Image.network(urls[i])))),
// // //                 TextButton(
// // //                     onPressed: () => Navigator.pop(context),
// // //                     child: const Text("إغلاق")),
// // //               ],
// // //             ),
// // //           ),
// // //         ),
// // //       );
// // //     } catch (_) {}
// // //   }
// // //   // ================= نهاية المفقود =================

// // //   Future<void> _printReport() async {
// // //     if (_currentDocs.isEmpty) return;
// // //     final arabicFont = pw.Font.ttf(
// // //         await rootBundle.load("assets/fonts/NotoSansArabic-Regular.ttf"));
// // //     final arabicFontBold = pw.Font.ttf(
// // //         await rootBundle.load("assets/fonts/NotoSansArabic-Bold.ttf"));
// // //     final pdf = pw.Document();
// // //     final items =
// // //         _currentDocs.map((e) => e.data() as Map<String, dynamic>).toList();

// // //     double totalWeight = 0, totalWage = 0, totalCost = 0;
// // //     int totalCount = 0;
// // //     int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
// // //     double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;

// // //     for (var doc in _currentDocs) {
// // //       final item = doc.data() as Map<String, dynamic>;
// // //       final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
// // //       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// // //       final wage = double.tryParse(payload['wage']?.toString() ?? "0") ?? 0;
// // //       final cost = double.tryParse(payload['cost']?.toString() ?? "0") ?? 0;
// // //       final carat = payload['carat']?.toString();
// // //       final category = item['category']?.toString();
// // //       totalCount++;
// // //       totalWeight += weight;
// // //       totalWage += wage;
// // //       totalCost += cost;
// // //       if (carat == "18") {
// // //         count18++;
// // //         weight18 += weight;
// // //       }
// // //       if (carat == "21") {
// // //         count21++;
// // //         weight21 += weight;
// // //       }
// // //       if (carat == "22") {
// // //         count22++;
// // //         weight22 += weight;
// // //       }
// // //       if (category == "bullion") {
// // //         countBullion++;
// // //         weightBullion += weight;
// // //       }
// // //       if (category == "gem") {
// // //         countGem++;
// // //       }
// // //     }

// // //     pdf.addPage(
// // //       pw.MultiPage(
// // //         pageFormat: PdfPageFormat.a4,
// // //         textDirection: pw.TextDirection.rtl,
// // //         theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
// // //         build: (context) => [
// // //           pw.Text("تقرير المفقودات",
// // //               style:
// // //                   pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
// // //           pw.SizedBox(height: 10),
// // //           pw.Table(
// // //             border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
// // //             columnWidths: const {
// // //               0: pw.FlexColumnWidth(3.5),
// // //               1: pw.FlexColumnWidth(1),
// // //               2: pw.FlexColumnWidth(1.5),
// // //               3: pw.FlexColumnWidth(1),
// // //               4: pw.FlexColumnWidth(1),
// // //               5: pw.FlexColumnWidth(0.8),
// // //               6: pw.FlexColumnWidth(1.2),
// // //               7: pw.FlexColumnWidth(1.2),
// // //               8: pw.FlexColumnWidth(1.5),
// // //               9: pw.FlexColumnWidth(1.5)
// // //             },
// // //             children: [
// // //               pw.TableRow(
// // //                 decoration: pw.BoxDecoration(color: PdfColors.grey300),
// // //                 children: [
// // //                   "كود",
// // //                   "قسم",
// // //                   "تاريخ",
// // //                   "وزن",
// // //                   "أجر",
// // //                   "عيار",
// // //                   "نوع",
// // //                   "تكلفة",
// // //                   "مكونات",
// // //                   "ملاحظات"
// // //                 ]
// // //                     .map((e) => pw.Padding(
// // //                           padding: const pw.EdgeInsets.all(4),
// // //                           child: pw.Text(e,
// // //                               textAlign: pw.TextAlign.center,
// // //                               style: pw.TextStyle(
// // //                                   fontSize: 10,
// // //                                   fontWeight: pw.FontWeight.bold)),
// // //                         ))
// // //                     .toList(),
// // //               ),
// // //               ...items.map((item) {
// // //                 final date = (item['lastSeenAt'] as Timestamp?)?.toDate();
// // //                 final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
// // //                 final epc = item['epcHex']?.toString() ?? '';
// // //                 final codeFontSize = epc.length > 28 ? 6.0 : 8.0;
// // //                 final codeWidget = pw.Row(
// // //                   mainAxisSize: pw.MainAxisSize.min,
// // //                   mainAxisAlignment: pw.MainAxisAlignment.center,
// // //                   children: epc.isEmpty
// // //                       ? [
// // //                           pw.Text("—",
// // //                               style: pw.TextStyle(fontSize: codeFontSize))
// // //                         ]
// // //                       : epc.runes
// // //                           .map((digit) => pw.Text(String.fromCharCode(digit),
// // //                               style: pw.TextStyle(fontSize: codeFontSize)))
// // //                           .toList(),
// // //                 );
// // //                 return pw.TableRow(
// // //                   children: [
// // //                     pw.Padding(
// // //                         padding: const pw.EdgeInsets.all(2), child: codeWidget),
// // //                     pw.Text(translateCategory(item['category']),
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(
// // //                         date != null
// // //                             ? DateFormat('yyyy/MM/dd').format(date)
// // //                             : "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['weight']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['wage']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['carat']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(
// // //                         payload['type']?.toString().isNotEmpty == true
// // //                             ? payload['type'].toString()
// // //                             : (payload['kind']?.toString() ?? "—"),
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['cost']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['setComponents']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                     pw.Text(payload['notes']?.toString() ?? "—",
// // //                         textAlign: pw.TextAlign.center,
// // //                         style: pw.TextStyle(fontSize: 8)),
// // //                   ],
// // //                 );
// // //               }),
// // //             ],
// // //           ),
// // //           pw.SizedBox(height: 15),
// // //           pw.Container(
// // //             padding: const pw.EdgeInsets.all(8),
// // //             decoration: pw.BoxDecoration(
// // //                 border: pw.Border.all(color: PdfColors.grey400)),
// // //             child: pw.Column(
// // //               crossAxisAlignment: pw.CrossAxisAlignment.start,
// // //               children: [
// // //                 pw.Text("إجماليات المفقودات",
// // //                     style: pw.TextStyle(
// // //                         fontSize: 12, fontWeight: pw.FontWeight.bold)),
// // //                 pw.SizedBox(height: 8),
// // //                 pw.Bullet(
// // //                     text: "إجمالي عدد الشرائح المفقودة: $totalCount",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد شرائح عيار 18: $count18 (وزن: ${weight18.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد شرائح عيار 21: $count21 (وزن: ${weight21.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد شرائح عيار 22: $count22 (وزن: ${weight22.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text:
// // //                         "عدد السبائك: $countBullion (وزن: ${weightBullion.toStringAsFixed(2)})",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "عدد الأحجار الكريمة: $countGem",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "إجمالي الوزن: ${totalWeight.toStringAsFixed(2)}",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "إجمالي الأجر: ${totalWage.toStringAsFixed(2)}",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //                 pw.Bullet(
// // //                     text: "إجمالي التكلفة: ${totalCost.toStringAsFixed(2)}",
// // //                     style: pw.TextStyle(fontSize: 8)),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
// // //   }

// // //   List<QueryDocumentSnapshot> _applyClientFilters(
// // //       List<QueryDocumentSnapshot> docs) {
// // //     var filtered = docs;
// // //     if (_selectedKinds.isNotEmpty) {
// // //       filtered = filtered.where((doc) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final kind = data['payload']?['kind'];
// // //         return _selectedKinds.contains(kind);
// // //       }).toList();
// // //     }
// // //     if (_selectedTypes.isNotEmpty) {
// // //       filtered = filtered.where((doc) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final type = data['payload']?['type'];
// // //         return _selectedTypes.contains(type);
// // //       }).toList();
// // //     }
// // //     if (_searchQuery.isNotEmpty) {
// // //       final q = _searchQuery.toUpperCase();
// // //       filtered = filtered.where((doc) {
// // //         final data = doc.data() as Map<String, dynamic>;
// // //         final epc = data['epcHex']?.toString().toUpperCase() ?? '';
// // //         final qr = data['payload']?['qrCode']?.toString().toUpperCase() ?? '';
// // //         return epc.contains(q) || qr.contains(q);
// // //       }).toList();
// // //     }
// // //     return filtered;
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     final theme = Theme.of(context);
// // //     Query q = FS.invCol().orderBy('lastSeenAt', descending: true);
// // //     if (_selectedRange != null) {
// // //       final startDate = DateTime(_selectedRange!.start.year,
// // //           _selectedRange!.start.month, _selectedRange!.start.day);
// // //       final endDate = DateTime(_selectedRange!.end.year,
// // //           _selectedRange!.end.month, _selectedRange!.end.day, 23, 59, 59);
// // //       q = q
// // //           .where('lastSeenAt', isGreaterThanOrEqualTo: startDate)
// // //           .where('lastSeenAt', isLessThanOrEqualTo: endDate);
// // //     }
// // //     if (_selectedCategories.isNotEmpty) {
// // //       q = q.where('category', whereIn: _selectedCategories.toList());
// // //     }

// // //     return Scaffold(
// // //       backgroundColor: Colors.grey[50],
// // //       appBar: AppBar(
// // //         title:
// // //             Text(_t("تقارير الجرد (المفقودات)", "Inventory Reports (Missing)")),
// // //         backgroundColor: const Color(0xFFD4AF37),
// // //         elevation: 2,
// // //         shape: const RoundedRectangleBorder(
// // //           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
// // //         ),
// // //       ),
// // //       floatingActionButton: FloatingActionButton(
// // //         backgroundColor: const Color(0xFFD4AF37),
// // //         onPressed: _currentDocs.isEmpty ? null : _printReport,
// // //         child: const Icon(Icons.print, color: Colors.white),
// // //       ),
// // //       body: Column(
// // //         children: [
// // //           _HeaderWithRangePicker(
// // //             title: '',
// // //             onPick: () async {
// // //               final picked = await showDateRangePicker(
// // //                 context: context,
// // //                 firstDate: DateTime(2020),
// // //                 lastDate: DateTime.now(),
// // //                 initialDateRange: _selectedRange,
// // //               );
// // //               if (picked != null) setState(() => _selectedRange = picked);
// // //             },
// // //             range: _selectedRange,
// // //             gradientColors: const [Colors.blue, Color(0xFF64B5F6)],
// // //             icon: Icons.inventory_2_rounded,
// // //           ),
// // //           Expanded(
// // //             child: StreamBuilder<QuerySnapshot>(
// // //               stream: q.snapshots(),
// // //               builder: (ctx, snap) {
// // //                 if (!snap.hasData) {
// // //                   return const Center(child: CircularProgressIndicator());
// // //                 }
// // //                 final docs = snap.data!.docs;

// // //                 // ✅ المفقود = ما في الداتابيز، المجرود = الإجمالي - المفقود
// // //                 final missingCount = docs.length;
// // //                 final scannedCount = _isLoadingTags
// // //                     ? 0
// // //                     : (_allTags.length - missingCount)
// // //                         .clamp(0, _allTags.length);

// // //                 if (docs.isEmpty && _allTags.isEmpty) {
// // //                   return _buildEmptyState(
// // //                     icon: Icons.inventory_2_outlined,
// // //                     title: _t('لا توجد عمليات جرد', 'No inventory actions'),
// // //                     subtitle: _t('ابدأ بعملية جرد جديدة',
// // //                         'Start a new inventory action'),
// // //                   );
// // //                 }

// // //                 final filteredDocs = _applyClientFilters(docs);
// // //                 final totals = _getTotals(filteredDocs);

// // //                 final allCategories = docs
// // //                     .map((e) => (e.data() as Map<String, dynamic>)['category'])
// // //                     .whereType<String>()
// // //                     .toSet()
// // //                     .toList();
// // //                 final allKinds = docs
// // //                     .map((e) =>
// // //                         (e.data() as Map<String, dynamic>)['payload']?['kind'])
// // //                     .whereType<String>()
// // //                     .toSet()
// // //                     .toList();
// // //                 final allTypes = docs
// // //                     .map((e) =>
// // //                         (e.data() as Map<String, dynamic>)['payload']?['type'])
// // //                     .whereType<String>()
// // //                     .toSet()
// // //                     .toList();

// // //                 if (!identical(_currentDocs, filteredDocs)) {
// // //                   WidgetsBinding.instance.addPostFrameCallback((_) {
// // //                     if (mounted) setState(() => _currentDocs = filteredDocs);
// // //                   });
// // //                 }

// // //                 return ListView.builder(
// // //                   padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
// // //                   itemCount: filteredDocs.length + 1,
// // //                   itemBuilder: (ctx, i) {
// // //                     if (i == 0) {
// // //                       return _buildHeaderSection(allCategories, allKinds,
// // //                           allTypes, totals, scannedCount, missingCount);
// // //                     }
// // //                     final doc = filteredDocs[i - 1];
// // //                     final data = doc.data() as Map<String, dynamic>;
// // //                     return RepaintBoundary(
// // //                       child: _buildItemCard(
// // //                         context: context,
// // //                         epcHex: data['epcHex'] ?? '',
// // //                         category: data['category'] as String?,
// // //                         createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
// // //                         payload: data['payload'] as Map<String, dynamic>?,
// // //                         payment: data['payment'] as Map<String, dynamic>?,
// // //                         theme: theme,
// // //                         showPrice: false,
// // //                         lang: _lang,
// // //                       ),
// // //                     );
// // //                   },
// // //                 );
// // //               },
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHeaderSection(
// // //       List<String> allCategories,
// // //       List<String> allKinds,
// // //       List<String> allTypes,
// // //       Map<String, dynamic> totals,
// // //       int scannedCount,
// // //       int missingCount) {
// // //     return Column(
// // //       crossAxisAlignment: CrossAxisAlignment.start,
// // //       children: [
// // //         Row(
// // //           children: [
// // //             Expanded(
// // //               flex: 2,
// // //               child: Container(
// // //                 padding:
// // //                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.green.withOpacity(0.1),
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   border: Border.all(color: Colors.green.withOpacity(0.3)),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     const Icon(Icons.inventory_2,
// // //                         color: Colors.green, size: 22),
// // //                     const SizedBox(width: 8),
// // //                     Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text(_t('تم جردها', 'Scanned'),
// // //                             style: const TextStyle(
// // //                                 color: Colors.green,
// // //                                 fontSize: 11,
// // //                                 fontWeight: FontWeight.bold)),
// // //                         Text('$scannedCount',
// // //                             style: const TextStyle(
// // //                                 color: Colors.green,
// // //                                 fontSize: 18,
// // //                                 fontWeight: FontWeight.bold)),
// // //                       ],
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //             const SizedBox(width: 8),
// // //             Expanded(
// // //               flex: 2,
// // //               child: Container(
// // //                 padding:
// // //                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // //                 decoration: BoxDecoration(
// // //                   color: Colors.red.withOpacity(0.1),
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   border: Border.all(color: Colors.red.withOpacity(0.3)),
// // //                 ),
// // //                 child: Row(
// // //                   children: [
// // //                     const Icon(Icons.warning_amber_rounded,
// // //                         color: Colors.red, size: 22),
// // //                     const SizedBox(width: 8),
// // //                     Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         Text(_t('مفقود', 'Missing'),
// // //                             style: const TextStyle(
// // //                                 color: Colors.red,
// // //                                 fontSize: 11,
// // //                                 fontWeight: FontWeight.bold)),
// // //                         Text('$missingCount',
// // //                             style: const TextStyle(
// // //                                 color: Colors.red,
// // //                                 fontSize: 18,
// // //                                 fontWeight: FontWeight.bold)),
// // //                       ],
// // //                     ),
// // //                   ],
// // //                 ),
// // //               ),
// // //             ),
// // //             const SizedBox(width: 8),
// // //             Expanded(
// // //               flex: 3,
// // //               child: ElevatedButton.icon(
// // //                 style: ElevatedButton.styleFrom(
// // //                   backgroundColor: Colors.red,
// // //                   minimumSize: const Size.fromHeight(50),
// // //                   shape: RoundedRectangleBorder(
// // //                       borderRadius: BorderRadius.circular(12)),
// // //                 ),
// // //                 icon: _isLoadingTags
// // //                     ? const SizedBox(
// // //                         width: 16,
// // //                         height: 16,
// // //                         child: CircularProgressIndicator(
// // //                             color: Colors.white, strokeWidth: 2))
// // //                     : const Icon(Icons.assignment_late,
// // //                         color: Colors.white, size: 20),
// // //                 label: Text(
// // //                   _t("عرض المفقود", "Show Missing"),
// // //                   style: const TextStyle(
// // //                       color: Colors.white,
// // //                       fontWeight: FontWeight.bold,
// // //                       fontSize: 13),
// // //                 ),
// // //                 onPressed: _isLoadingTags ? null : _calculateAndShowMissing,
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //         const SizedBox(height: 12),
// // //         TextField(
// // //           controller: _searchCtrl,
// // //           onChanged: (v) => setState(() => _searchQuery = v.trim()),
// // //           decoration: InputDecoration(
// // //             hintText: _t('بحث برقم الشريحة...', 'Search EPC...'),
// // //             prefixIcon: const Icon(Icons.search, size: 20),
// // //             suffixIcon: _searchQuery.isNotEmpty
// // //                 ? IconButton(
// // //                     icon: const Icon(Icons.clear, size: 18),
// // //                     onPressed: () {
// // //                       _searchCtrl.clear();
// // //                       setState(() => _searchQuery = '');
// // //                     })
// // //                 : null,
// // //             filled: true,
// // //             fillColor: Colors.white,
// // //             border: OutlineInputBorder(
// // //                 borderRadius: BorderRadius.circular(12),
// // //                 borderSide: BorderSide.none),
// // //             contentPadding:
// // //                 const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
// // //             isDense: true,
// // //           ),
// // //         ),
// // //         const SizedBox(height: 10),
// // //         if (allCategories.isNotEmpty) ...[
// // //           Text(_t('اختر القسم', 'Select Category'),
// // //               style:
// // //                   const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
// // //           const SizedBox(height: 6),
// // //           Wrap(
// // //             spacing: 8,
// // //             runSpacing: 4,
// // //             children: allCategories.map((cat) {
// // //               final selected = _selectedCategories.contains(cat);
// // //               return FilterChip(
// // //                 label: Text(translateCategory(cat)),
// // //                 selected: selected,
// // //                 selectedColor: const Color(0xFFD4AF37).withOpacity(0.25),
// // //                 checkmarkColor: const Color(0xFFD4AF37),
// // //                 onSelected: (val) {
// // //                   setState(() {
// // //                     if (val) {
// // //                       _selectedCategories.add(cat);
// // //                     } else {
// // //                       _selectedCategories.remove(cat);
// // //                     }
// // //                     _selectedKinds.clear();
// // //                     _selectedTypes.clear();
// // //                   });
// // //                 },
// // //               );
// // //             }).toList(),
// // //           ),
// // //           const SizedBox(height: 8),
// // //         ],
// // //         if (_selectedCategories.isNotEmpty &&
// // //             (allKinds.isNotEmpty || allTypes.isNotEmpty)) ...[
// // //           InkWell(
// // //             onTap: () => setState(() => _isTypeExpanded = !_isTypeExpanded),
// // //             child: Padding(
// // //               padding: const EdgeInsets.symmetric(vertical: 4),
// // //               child: Row(
// // //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //                 children: [
// // //                   Text(_t('اختر النوع', 'Select Type'),
// // //                       style: const TextStyle(
// // //                           fontSize: 15, fontWeight: FontWeight.bold)),
// // //                   Icon(_isTypeExpanded
// // //                       ? Icons.keyboard_arrow_up
// // //                       : Icons.keyboard_arrow_down),
// // //                 ],
// // //               ),
// // //             ),
// // //           ),
// // //           AnimatedCrossFade(
// // //             duration: const Duration(milliseconds: 200),
// // //             crossFadeState: _isTypeExpanded
// // //                 ? CrossFadeState.showFirst
// // //                 : CrossFadeState.showSecond,
// // //             firstChild: Wrap(
// // //               spacing: 8,
// // //               runSpacing: 4,
// // //               children: [
// // //                 ...allKinds.map((kind) {
// // //                   final selected = _selectedKinds.contains(kind);
// // //                   return FilterChip(
// // //                       label: Text(kind),
// // //                       selected: selected,
// // //                       onSelected: (val) => setState(() {
// // //                             val
// // //                                 ? _selectedKinds.add(kind)
// // //                                 : _selectedKinds.remove(kind);
// // //                           }));
// // //                 }),
// // //                 ...allTypes.map((type) {
// // //                   final selected = _selectedTypes.contains(type);
// // //                   return FilterChip(
// // //                       label: Text(type),
// // //                       selected: selected,
// // //                       onSelected: (val) => setState(() {
// // //                             val
// // //                                 ? _selectedTypes.add(type)
// // //                                 : _selectedTypes.remove(type);
// // //                           }));
// // //                 }),
// // //               ],
// // //             ),
// // //             secondChild: const SizedBox(),
// // //           ),
// // //           const SizedBox(height: 12),
// // //         ],
// // //         _buildBarChart(totals, lang: _lang),
// // //         const SizedBox(height: 12),
// // //         _TotalsCard(totals: totals, lang: _lang),
// // //         const SizedBox(height: 8),
// // //         Row(
// // //           children: [
// // //             const Icon(Icons.list_alt, color: Color(0xFFD4AF37)),
// // //             const SizedBox(width: 8),
// // //             Text(
// // //                 _t('العناصر المفقودة (${_currentDocs.length})',
// // //                     'Missing Items (${_currentDocs.length})'),
// // //                 style:
// // //                     const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
// // //           ],
// // //         ),
// // //         const SizedBox(height: 8),
// // //       ],
// // //     );
// // //   }

// // //   // ✅ بناء الرسم البياني
// // //   Widget _buildBarChart(Map<String, dynamic> totals,
// // //       {bool showPrice = false, String lang = 'ar'}) {
// // //     String t(String ar, String en) => lang == 'ar' ? ar : en;
// // //     final colorMap = <String, Color>{
// // //       t('عيار 18', 'Carat 18'): Colors.green,
// // //       t('عيار 21', 'Carat 21'): Colors.blue,
// // //       t('عيار 22', 'Carat 22'): Colors.orange,
// // //       t('سبائك', 'Bullion'): Colors.brown,
// // //       t('أحجار', 'Gems'): Colors.purple
// // //     };
// // //     final allLabels = lang == 'ar'
// // //         ? ['عيار 18', 'عيار 21', 'عيار 22', 'سبائك', 'أحجار']
// // //         : ['Carat 18', 'Carat 21', 'Carat 22', 'Bullion', 'Gems'];
// // //     final counts = <double>[];
// // //     final weights = <double>[];

// // //     for (final label in allLabels) {
// // //       switch (label) {
// // //         case 'عيار 18':
// // //         case 'Carat 18':
// // //           counts.add((totals['carat18Count'] ?? 0).toDouble());
// // //           weights.add((totals['carat18'] ?? 0.0) as double);
// // //           break;
// // //         case 'عيار 21':
// // //         case 'Carat 21':
// // //           counts.add((totals['carat21Count'] ?? 0).toDouble());
// // //           weights.add((totals['carat21'] ?? 0.0) as double);
// // //           break;
// // //         case 'عيار 22':
// // //         case 'Carat 22':
// // //           counts.add((totals['carat22Count'] ?? 0).toDouble());
// // //           weights.add((totals['carat22'] ?? 0.0) as double);
// // //           break;
// // //         case 'سبائك':
// // //         case 'Bullion':
// // //           counts.add((totals['bullionCount'] ?? 0).toDouble());
// // //           weights.add((totals['bullionWeight'] ?? 0.0) as double);
// // //           break;
// // //         case 'أحجار':
// // //         case 'Gems':
// // //           counts.add((totals['gemCount'] ?? 0).toDouble());
// // //           weights.add(0.0);
// // //           break;
// // //       }
// // //     }

// // //     double maxY = 10;
// // //     for (var c in counts) {
// // //       if (c > maxY) maxY = c;
// // //     }
// // //     maxY *= 1.2;

// // //     return Container(
// // //       height: 250,
// // //       padding: const EdgeInsets.all(12),
// // //       decoration: BoxDecoration(
// // //         color: Colors.white,
// // //         borderRadius: BorderRadius.circular(14),
// // //         boxShadow: [
// // //           BoxShadow(
// // //               color: Colors.black.withOpacity(0.05),
// // //               blurRadius: 6,
// // //               offset: const Offset(0, 3))
// // //         ],
// // //       ),
// // //       child: BarChart(
// // //         BarChartData(
// // //           alignment: BarChartAlignment.spaceAround,
// // //           maxY: maxY,
// // //           barTouchData: BarTouchData(
// // //             touchTooltipData: BarTouchTooltipData(
// // //               getTooltipItem: (group, groupIndex, rod, rodIndex) {
// // //                 final label = allLabels[group.x.toInt()];
// // //                 return BarTooltipItem(
// // //                   '$label\n${rod.toY.toInt()}',
// // //                   const TextStyle(
// // //                       color: Colors.white,
// // //                       fontWeight: FontWeight.bold,
// // //                       fontSize: 12),
// // //                 );
// // //               },
// // //             ),
// // //           ),
// // //           titlesData: FlTitlesData(
// // //             show: true,
// // //             bottomTitles: AxisTitles(
// // //               sideTitles: SideTitles(
// // //                 showTitles: true,
// // //                 getTitlesWidget: (value, meta) {
// // //                   if (value.toInt() >= 0 && value.toInt() < allLabels.length) {
// // //                     return Padding(
// // //                       padding: const EdgeInsets.only(top: 8.0),
// // //                       child: Text(
// // //                         allLabels[value.toInt()],
// // //                         style: const TextStyle(
// // //                             fontSize: 10, fontWeight: FontWeight.bold),
// // //                       ),
// // //                     );
// // //                   }
// // //                   return const SizedBox();
// // //                 },
// // //               ),
// // //             ),
// // //             leftTitles:
// // //                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // //             topTitles:
// // //                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // //             rightTitles:
// // //                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// // //           ),
// // //           gridData: const FlGridData(show: false),
// // //           borderData: FlBorderData(show: false),
// // //           barGroups: List.generate(allLabels.length, (i) {
// // //             final color = colorMap[allLabels[i]] ?? Colors.grey;
// // //             return BarChartGroupData(
// // //               x: i,
// // //               barRods: [
// // //                 BarChartRodData(
// // //                   toY: counts[i],
// // //                   color: color,
// // //                   width: 22,
// // //                   borderRadius: BorderRadius.circular(6),
// // //                 ),
// // //               ],
// // //             );
// // //           }),
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   // ✅ بناء كارت الإجماليات
// // //   Widget _buildEmptyState(
// // //       {required IconData icon,
// // //       required String title,
// // //       required String subtitle}) {
// // //     return Center(
// // //       child: Column(
// // //         mainAxisAlignment: MainAxisAlignment.center,
// // //         children: [
// // //           Icon(icon, size: 80, color: Colors.grey.shade400),
// // //           const SizedBox(height: 16),
// // //           Text(title,
// // //               style: TextStyle(
// // //                   fontSize: 16,
// // //                   fontWeight: FontWeight.bold,
// // //                   color: Colors.grey.shade600)),
// // //           const SizedBox(height: 8),
// // //           Text(subtitle,
// // //               style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   // ✅ بناء كارت العنصر
// // //   Widget _buildItemCard({
// // //     required BuildContext context,
// // //     required String epcHex,
// // //     required String? category,
// // //     required DateTime? createdAt,
// // //     required Map<String, dynamic>? payload,
// // //     required Map<String, dynamic>? payment,
// // //     required ThemeData theme,
// // //     required bool showPrice,
// // //     required String lang,
// // //   }) {
// // //     String t(String ar, String en) => lang == 'ar' ? ar : en;
// // //     final cat = category ?? 'غير محدد';
// // //     final catName = translateCategory(cat);

// // //     IconData catIcon = Icons.help_outline;
// // //     Color catColor = Colors.grey;
// // //     switch (cat) {
// // //       case 'gold':
// // //         catIcon = Icons.workspace_premium;
// // //         catColor = const Color(0xFFD4AF37);
// // //         break;
// // //       case 'bullion':
// // //         catIcon = Icons.account_balance;
// // //         catColor = const Color(0xFFD4AF37);
// // //         break;
// // //       case 'gem':
// // //         catIcon = Icons.diamond;
// // //         catColor = Colors.purple;
// // //         break;
// // //       case 'scrap':
// // //         catIcon = Icons.recycling;
// // //         catColor = Colors.orange;
// // //         break;
// // //     }

// // //     return Container(
// // //       margin: const EdgeInsets.only(bottom: 10),
// // //       decoration: BoxDecoration(
// // //           color: Colors.black,
// // //           borderRadius: BorderRadius.circular(12),
// // //           border: Border.all(color: catColor.withOpacity(0.3))),
// // //       child: Theme(
// // //         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
// // //         child: ExpansionTile(
// // //           iconColor: catColor,
// // //           collapsedIconColor: catColor,
// // //           leading: Container(
// // //             padding: const EdgeInsets.all(8),
// // //             decoration: BoxDecoration(
// // //                 color: catColor.withOpacity(0.15),
// // //                 borderRadius: BorderRadius.circular(8)),
// // //             child: Icon(catIcon, color: catColor, size: 20),
// // //           ),
// // //           title: Text(
// // //             epcHex.isNotEmpty ? epcHex : 'بدون شريحة',
// // //             style: const TextStyle(
// // //                 color: Colors.white,
// // //                 fontFamily: 'monospace',
// // //                 fontWeight: FontWeight.w600,
// // //                 fontSize: 14),
// // //           ),
// // //           subtitle: Padding(
// // //             padding: const EdgeInsets.only(top: 4),
// // //             child: Row(
// // //               children: [
// // //                 Container(
// // //                   padding:
// // //                       const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
// // //                   decoration: BoxDecoration(
// // //                       color: catColor.withOpacity(0.2),
// // //                       borderRadius: BorderRadius.circular(6)),
// // //                   child: Text(catName,
// // //                       style: TextStyle(
// // //                           color: catColor,
// // //                           fontSize: 10,
// // //                           fontWeight: FontWeight.bold)),
// // //                 ),
// // //                 const SizedBox(width: 8),
// // //                 if (createdAt != null)
// // //                   Text(DateFormat('yyyy/MM/dd - hh:mm a').format(createdAt),
// // //                       style:
// // //                           const TextStyle(color: Colors.white70, fontSize: 11)),
// // //               ],
// // //             ),
// // //           ),
// // //           children: [
// // //             Container(
// // //               padding: const EdgeInsets.all(14),
// // //               decoration: const BoxDecoration(
// // //                   color: Colors.black,
// // //                   borderRadius:
// // //                       BorderRadius.vertical(bottom: Radius.circular(12))),
// // //               child: Row(
// // //                 crossAxisAlignment: CrossAxisAlignment.start,
// // //                 children: [
// // //                   Expanded(
// // //                     flex: 2,
// // //                     child: Column(
// // //                       crossAxisAlignment: CrossAxisAlignment.start,
// // //                       children: [
// // //                         if (payload?['carat'] != null)
// // //                           _row(Icons.grade, 'العيار', '${payload!['carat']}',
// // //                               catColor),
// // //                         if (payload?['weight'] != null)
// // //                           _row(Icons.scale, 'الوزن', '${payload!['weight']} جم',
// // //                               catColor),
// // //                         if (payload?['wage'] != null)
// // //                           _row(Icons.attach_money, 'المصنعية',
// // //                               '${payload!['wage']}', catColor),
// // //                         if (payload?['cost'] != null)
// // //                           _row(Icons.payments, 'التكلفة', '${payload!['cost']}',
// // //                               catColor),
// // //                         if (payload?['type'] != null)
// // //                           _row(Icons.diamond, 'النوع', '${payload!['type']}',
// // //                               catColor),
// // //                         if (payload?['kind'] != null)
// // //                           _row(Icons.category, 'الصنف', '${payload!['kind']}',
// // //                               catColor),
// // //                         if (payload?['qrCode'] != null)
// // //                           _row(Icons.qr_code, 'الباركود',
// // //                               '${payload!['qrCode']}', catColor),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                   const SizedBox(width: 8),
// // //                   Expanded(
// // //                     flex: 1,
// // //                     child: Column(
// // //                       mainAxisAlignment: MainAxisAlignment.center,
// // //                       children: [
// // //                         if (payload?['qrCode'] != null)
// // //                           Center(
// // //                             child: (payload!['showQr'] == true)
// // //                                 ? QrImageView(
// // //                                     data: payload['qrCode'],
// // //                                     version: QrVersions.auto,
// // //                                     size: 70.0,
// // //                                     backgroundColor: Colors.white)
// // //                                 : Container(
// // //                                     color: Colors.white,
// // //                                     padding: const EdgeInsets.all(3),
// // //                                     child: BarcodeWidget(
// // //                                         barcode: Barcode.code128(),
// // //                                         data: payload['qrCode'],
// // //                                         width: 80,
// // //                                         height: 30)),
// // //                           ),
// // //                         const SizedBox(height: 8),
// // //                         GestureDetector(
// // //                           onTap: () => _showItemImages(epcHex),
// // //                           child: Column(
// // //                             children: [
// // //                               Container(
// // //                                   padding: const EdgeInsets.all(8),
// // //                                   decoration: BoxDecoration(
// // //                                       color: Colors.grey.withOpacity(0.2),
// // //                                       shape: BoxShape.circle),
// // //                                   child: const Icon(Icons.image,
// // //                                       color: Colors.white, size: 20)),
// // //                               const SizedBox(height: 4),
// // //                               const Text('الصور',
// // //                                   style: TextStyle(
// // //                                       color: Colors.white,
// // //                                       fontSize: 10,
// // //                                       fontWeight: FontWeight.bold)),
// // //                             ],
// // //                           ),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                 ],
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _row(IconData icon, String label, String value, Color color) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 3),
// // //       child: Row(
// // //         children: [
// // //           Icon(icon, size: 14, color: color),
// // //           const SizedBox(width: 6),
// // //           Text('$label: ',
// // //               style: const TextStyle(
// // //                   fontWeight: FontWeight.bold,
// // //                   fontSize: 12,
// // //                   color: Colors.white70)),
// // //           Expanded(
// // //               child: Text(value,
// // //                   style: const TextStyle(
// // //                       fontSize: 13,
// // //                       color: Colors.white,
// // //                       fontWeight: FontWeight.w600))),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }

// // // // ============ Widgets المساعدة (خارج الكلاس) ============

// // // class _HeaderWithRangePicker extends StatelessWidget {
// // //   final String title;
// // //   final VoidCallback onPick;
// // //   final DateTimeRange? range;
// // //   final List<Color> gradientColors;
// // //   final IconData icon;

// // //   const _HeaderWithRangePicker({
// // //     required this.title,
// // //     required this.onPick,
// // //     required this.range,
// // //     required this.gradientColors,
// // //     required this.icon,
// // //   });

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return InkWell(
// // //       onTap: onPick,
// // //       child: Container(
// // //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// // //         decoration: BoxDecoration(
// // //           gradient: LinearGradient(
// // //             colors: gradientColors,
// // //             begin: Alignment.topLeft,
// // //             end: Alignment.bottomRight,
// // //           ),
// // //           borderRadius:
// // //               const BorderRadius.vertical(bottom: Radius.circular(16)),
// // //         ),
// // //         child: Row(
// // //           children: [
// // //             Icon(icon, color: Colors.white),
// // //             const SizedBox(width: 10),
// // //             Expanded(
// // //               child: Text(
// // //                 range != null
// // //                     ? '${DateFormat('yyyy/MM/dd').format(range!.start)} - ${DateFormat('yyyy/MM/dd').format(range!.end)}'
// // //                     : 'اختر التاريخ',
// // //                 style: const TextStyle(
// // //                     color: Colors.white,
// // //                     fontWeight: FontWeight.bold,
// // //                     fontSize: 14),
// // //               ),
// // //             ),
// // //             const Icon(Icons.date_range, color: Colors.white),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }

// // // class _TotalsCard extends StatelessWidget {
// // //   final Map<String, dynamic> totals;
// // //   final String lang;

// // //   const _TotalsCard({required this.totals, required this.lang});

// // //   String t(String ar, String en) => lang == 'ar' ? ar : en;

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Card(
// // //       color: Colors.black,
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
// // //       margin: const EdgeInsets.only(bottom: 12),
// // //       child: Theme(
// // //         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
// // //         child: ExpansionTile(
// // //           iconColor: const Color(0xFFD4AF37),
// // //           collapsedIconColor: const Color(0xFFD4AF37),
// // //           tilePadding: const EdgeInsets.symmetric(horizontal: 16),
// // //           title: Row(
// // //             children: [
// // //               const Icon(Icons.analytics, color: Color(0xFFD4AF37)),
// // //               const SizedBox(width: 8),
// // //               Text(
// // //                 t('📊 إحصائيات المفقودات', '📊 Missing Stats'),
// // //                 style: const TextStyle(
// // //                     color: Colors.white,
// // //                     fontWeight: FontWeight.bold,
// // //                     fontSize: 16),
// // //               ),
// // //             ],
// // //           ),
// // //           children: [
// // //             Padding(
// // //               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
// // //               child: Column(
// // //                 crossAxisAlignment: CrossAxisAlignment.stretch,
// // //                 children: [
// // //                   Container(
// // //                     padding: const EdgeInsets.all(12),
// // //                     decoration: BoxDecoration(
// // //                       color: const Color(0xFFD4AF37).withOpacity(0.15),
// // //                       borderRadius: BorderRadius.circular(12),
// // //                     ),
// // //                     child: Column(
// // //                       children: [
// // //                         _buildDetailRow(
// // //                             Icons.format_list_numbered,
// // //                             t('إجمالي المفقود', 'Total Missing'),
// // //                             totals['count'].toString()),
// // //                         _buildDetailRow(
// // //                             Icons.scale,
// // //                             t('إجمالي الوزن', 'Total Weight'),
// // //                             '${totals['totalWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'),
// // //                         _buildDetailRow(
// // //                             Icons.attach_money,
// // //                             t('إجمالي الأجر', 'Total Wage'),
// // //                             totals['totalWage'].toStringAsFixed(2)),
// // //                         _buildDetailRow(
// // //                             Icons.attach_money,
// // //                             t('إجمالي التكلفة', 'Total Cost'),
// // //                             totals['totalCost'].toStringAsFixed(2)),
// // //                       ],
// // //                     ),
// // //                   ),
// // //                   const SizedBox(height: 12),
// // //                   _buildDeptBreakdown('⭐ عيار 18', [
// // //                     [t('عدد', 'Count'), totals['carat18Count'].toString()],
// // //                     [
// // //                       t('وزن', 'Weight'),
// // //                       '${totals['carat18'].toStringAsFixed(2)} ${t('جم', 'g')}'
// // //                     ],
// // //                   ]),
// // //                   _buildDeptBreakdown('⭐ عيار 21', [
// // //                     [t('عدد', 'Count'), totals['carat21Count'].toString()],
// // //                     [
// // //                       t('وزن', 'Weight'),
// // //                       '${totals['carat21'].toStringAsFixed(2)} ${t('جم', 'g')}'
// // //                     ],
// // //                   ]),
// // //                   _buildDeptBreakdown('⭐ عيار 22', [
// // //                     [t('عدد', 'Count'), totals['carat22Count'].toString()],
// // //                     [
// // //                       t('وزن', 'Weight'),
// // //                       '${totals['carat22'].toStringAsFixed(2)} ${t('جم', 'g')}'
// // //                     ],
// // //                   ]),
// // //                   _buildDeptBreakdown('🏅 سبائك', [
// // //                     [t('عدد', 'Count'), totals['bullionCount'].toString()],
// // //                     [
// // //                       t('وزن', 'Weight'),
// // //                       '${totals['bullionWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'
// // //                     ],
// // //                   ]),
// // //                   _buildDeptBreakdown('💎 أحجار', [
// // //                     [t('عدد', 'Count'), totals['gemCount'].toString()],
// // //                   ]),
// // //                 ],
// // //               ),
// // //             ),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildDetailRow(IconData icon, String label, String value) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 3),
// // //       child: Row(
// // //         children: [
// // //           Icon(icon, size: 15, color: const Color(0xFFD4AF37)),
// // //           const SizedBox(width: 8),
// // //           Text('$label: ',
// // //               style: const TextStyle(
// // //                   fontWeight: FontWeight.bold,
// // //                   fontSize: 14,
// // //                   color: Colors.white)),
// // //           Expanded(
// // //             child: Text(value,
// // //                 style: const TextStyle(
// // //                     fontWeight: FontWeight.w600,
// // //                     fontSize: 14,
// // //                     color: Colors.white)),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildDeptBreakdown(String title, List<List<String>> rows) {
// // //     return Padding(
// // //       padding: const EdgeInsets.only(top: 8),
// // //       child: Column(
// // //         crossAxisAlignment: CrossAxisAlignment.start,
// // //         children: [
// // //           Text(title,
// // //               style: const TextStyle(
// // //                   color: Colors.white,
// // //                   fontWeight: FontWeight.bold,
// // //                   fontSize: 14)),
// // //           const SizedBox(height: 4),
// // //           ...rows.map((r) => _buildDetailRow(Icons.circle, r[0], r[1])),
// // //           const Divider(color: Colors.white24, height: 16),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'dart:ui' as ui;
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:fl_chart/fl_chart.dart';
// // import 'package:flutter/services.dart';
// // import 'package:firebase_storage/firebase_storage.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:qr_flutter/qr_flutter.dart';
// // import 'package:barcode_widget/barcode_widget.dart';
// // import 'package:intl/intl.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:pdf/pdf.dart';
// // import 'package:pdf/widgets.dart' as pw;
// // import 'package:printing/printing.dart';
// // import '../services/firestore_service.dart';

// // class GardPage extends StatefulWidget {
// //   const GardPage({super.key});

// //   @override
// //   State<GardPage> createState() => _GardPageState();
// // }

// // class _GardPageState extends State<GardPage> {
// //   DateTimeRange? _selectedRange;
// //   final Set<String> _selectedCategories = {};
// //   final Set<String> _selectedKinds = {};
// //   final Set<String> _selectedTypes = {};
// //   bool _isTypeExpanded = false;

// //   String _lang = 'ar';
// //   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
// //   List<QueryDocumentSnapshot> _currentDocs = [];

// //   // ✅ كاش
// //   Map<String, dynamic>? _cachedTotals;
// //   String _cachedTotalsKey = '';
// //   String _searchQuery = '';
// //   final TextEditingController _searchCtrl = TextEditingController();

// //   // ✅ بيانات المفقود
// //   List<Map<String, dynamic>> _allTags = [];
// //   bool _isLoadingTags = false;

// //   // ✅ متغيرات التحميل التدريجي (10 عناصر)
// //   int _visibleCount = 10;
// //   final ScrollController _scrollController = ScrollController();

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadLanguage();
// //     _fetchAllTags(); // جلب كل الشرائح للحساب
// //     final now = DateTime.now();
// //     final startOfDay = DateTime(now.year, now.month, now.day);
// //     final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
// //     _selectedRange = DateTimeRange(start: startOfDay, end: endOfDay);

// //     _scrollController.addListener(_scrollListener);
// //   }

// //   // ✅ دالة مراقبة السكرول لتحميل 10 عناصر إضافية
// //   void _scrollListener() {
// //     if (_scrollController.position.pixels >=
// //         _scrollController.position.maxScrollExtent - 200) {
// //       if (_visibleCount < _currentDocs.length) {
// //         setState(() {
// //           _visibleCount += 10;
// //         });
// //       }
// //     }
// //   }

// //   Future<void> _fetchAllTags() async {
// //     setState(() => _isLoadingTags = true);
// //     try {
// //       final tags = await FS.getAllEpcAndQr();
// //       if (mounted) {
// //         setState(() {
// //           _allTags = tags;
// //           _isLoadingTags = false;
// //         });
// //       }
// //     } catch (e) {
// //       if (mounted) setState(() => _isLoadingTags = false);
// //     }
// //   }

// //   Future<void> _loadLanguage() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
// //   }

// //   @override
// //   void dispose() {
// //     _searchCtrl.dispose();
// //     _scrollController.dispose();
// //     super.dispose();
// //   }

// //   static String translateCategory(String? category) {
// //     switch (category) {
// //       case 'bullion':
// //         return "سبائك";
// //       case 'gem':
// //         return "أحجار";
// //       case 'gold':
// //         return "ذهب";
// //       case 'scrap':
// //         return "كسر";
// //       default:
// //         return "غير محدد";
// //     }
// //   }

// //   // ✅ نحسب الإجماليات مرة واحدة ونعمل cache
// //   Map<String, dynamic> _getTotals(List<QueryDocumentSnapshot> docs) {
// //     final key = '${docs.length}_${identityHashCode(docs)}';
// //     if (_cachedTotals != null && _cachedTotalsKey == key) {
// //       return _cachedTotals!;
// //     }
// //     _cachedTotals = _calcTotalsFromDocs(docs);
// //     _cachedTotalsKey = key;
// //     return _cachedTotals!;
// //   }

// //   Map<String, dynamic> _calcTotalsFromDocs(List<QueryDocumentSnapshot> docs) {
// //     double totalWeight = 0, totalWage = 0, totalCost = 0;
// //     int totalCount = docs.length;
// //     int carat18Count = 0, carat21Count = 0, carat22Count = 0;
// //     double carat18Weight = 0, carat21Weight = 0, carat22Weight = 0;
// //     int bullionCount = 0, gemCount = 0, scrapCount = 0;
// //     double bullionWeight = 0, scrapWeight = 0;

// //     for (var doc in docs) {
// //       final data = doc.data() as Map<String, dynamic>;
// //       final payload = data['payload'] as Map<String, dynamic>? ?? {};
// //       final category = data['category']?.toString();
// //       final weight = double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;
// //       final wage = double.tryParse(payload['wage']?.toString() ?? '0') ?? 0;
// //       final cost = double.tryParse(payload['cost']?.toString() ?? '0') ?? 0;

// //       totalWeight += weight;
// //       totalWage += wage;
// //       totalCost += cost;

// //       if (category == 'gold') {
// //         final carat = payload['carat']?.toString();
// //         if (carat == '18') {
// //           carat18Count++;
// //           carat18Weight += weight;
// //         }
// //         if (carat == '21') {
// //           carat21Count++;
// //           carat21Weight += weight;
// //         }
// //         if (carat == '22') {
// //           carat22Count++;
// //           carat22Weight += weight;
// //         }
// //       } else if (category == 'bullion') {
// //         bullionCount++;
// //         bullionWeight += weight;
// //       } else if (category == 'gem') {
// //         gemCount++;
// //       } else if (category == 'scrap') {
// //         scrapCount++;
// //         scrapWeight += weight;
// //       }
// //     }

// //     return {
// //       'count': totalCount,
// //       'totalWeight': totalWeight,
// //       'totalWage': totalWage,
// //       'totalCost': totalCost,
// //       'carat18Count': carat18Count,
// //       'carat21Count': carat21Count,
// //       'carat22Count': carat22Count,
// //       'carat18': carat18Weight,
// //       'carat21': carat21Weight,
// //       'carat22': carat22Weight,
// //       'bullionCount': bullionCount,
// //       'bullionWeight': bullionWeight,
// //       'gemCount': gemCount,
// //       'scrapCount': scrapCount,
// //       'scrapWeight': scrapWeight,
// //     };
// //   }

// //   // ================= المفقود =================
// //   // ✅ بما أن قاعدة البيانات الآن تحفظ المفقود، نعرضها مباشرة
// //   void _calculateAndShowMissing() {
// //     if (_currentDocs.isEmpty) {
// //       _showNoMissingDialog();
// //       return;
// //     }

// //     final missingByDepartment = <String, List<Map<String, dynamic>>>{};

// //     for (var doc in _currentDocs) {
// //       final item = doc.data() as Map<String, dynamic>;
// //       final payload = item['payload'] as Map<String, dynamic>? ?? {};
// //       final kind = payload['kind']?.toString();
// //       final type = payload['type']?.toString();
// //       final category = item['category']?.toString().toLowerCase();

// //       String department = 'غير محدد';
// //       if (category == 'bullion') {
// //         department = 'سبائك';
// //       } else if (category == 'gem') {
// //         department = 'أحجار';
// //       } else if (kind != null && kind.trim().isNotEmpty) {
// //         department = kind;
// //       } else if (type != null && type.trim().isNotEmpty) {
// //         department = type;
// //       }

// //       missingByDepartment.putIfAbsent(department, () => []);
// //       missingByDepartment[department]!.add(item);
// //     }

// //     _showMissingDialog(missingByDepartment);
// //   }

// //   void _showNoMissingDialog() {
// //     showDialog(
// //       context: context,
// //       builder: (_) => AlertDialog(
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //         content: Column(
// //           mainAxisSize: MainAxisSize.min,
// //           children: const [
// //             Icon(Icons.verified, color: Colors.green, size: 60),
// //             SizedBox(height: 12),
// //             Text("لا يوجد عناصر مفقودة",
// //                 textAlign: TextAlign.center,
// //                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// //             SizedBox(height: 6),
// //             Text("تم جرد جميع العناصر بنجاح", textAlign: TextAlign.center),
// //           ],
// //         ),
// //         actions: [
// //           TextButton(
// //               onPressed: () => Navigator.pop(context),
// //               child: const Text("حسناً"))
// //         ],
// //       ),
// //     );
// //   }

// //   void _showMissingDialog(
// //       Map<String, List<Map<String, dynamic>>> missingByDept) {
// //     final flatList = <Map<String, dynamic>>[];

// //     final entries = missingByDept.entries.toList();
// //     entries.sort((a, b) {
// //       if (a.key == 'غير محدد' && b.key != 'غير محدد') return 1;
// //       if (a.key != 'غير محدد' && b.key == 'غير محدد') return -1;
// //       return 0;
// //     });

// //     for (final entry in entries) {
// //       flatList.add(
// //           {'type': 'header', 'dept': entry.key, 'count': entry.value.length});
// //       for (final item in entry.value) {
// //         flatList.add({'type': 'item', 'data': item});
// //       }
// //     }

// //     showDialog(
// //       context: context,
// //       builder: (_) => Directionality(
// //         textDirection: ui.TextDirection.rtl,
// //         child: Dialog(
// //           insetPadding: const EdgeInsets.all(12),
// //           shape:
// //               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
// //           child: SizedBox(
// //             height: MediaQuery.of(context).size.height * 0.85,
// //             child: Column(
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.all(14),
// //                   decoration: const BoxDecoration(
// //                       color: Color(0xFFD4AF37),
// //                       borderRadius:
// //                           BorderRadius.vertical(top: Radius.circular(16))),
// //                   child: Row(
// //                     children: [
// //                       const Icon(Icons.warning_amber_rounded,
// //                           color: Colors.white),
// //                       const SizedBox(width: 8),
// //                       Expanded(
// //                           child: Text(
// //                               'العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
// //                               style: const TextStyle(
// //                                   color: Colors.white,
// //                                   fontWeight: FontWeight.bold,
// //                                   fontSize: 16))),
// //                       IconButton(
// //                           icon: const Icon(Icons.close, color: Colors.white),
// //                           onPressed: () => Navigator.pop(context)),
// //                     ],
// //                   ),
// //                 ),
// //                 Expanded(
// //                   child: ListView.builder(
// //                     padding: const EdgeInsets.symmetric(vertical: 8),
// //                     itemCount: flatList.length,
// //                     itemBuilder: (ctx, i) {
// //                       final row = flatList[i];
// //                       if (row['type'] == 'header') {
// //                         return Padding(
// //                           padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
// //                           child: Row(
// //                             children: [
// //                               const Icon(Icons.folder,
// //                                   color: Colors.red, size: 20),
// //                               const SizedBox(width: 6),
// //                               Text('${row['dept']} (${row['count']})',
// //                                   style: const TextStyle(
// //                                       fontSize: 15,
// //                                       fontWeight: FontWeight.bold,
// //                                       color: Colors.red)),
// //                             ],
// //                           ),
// //                         );
// //                       }
// //                       return _buildMissingItemTile(
// //                           row['data'] as Map<String, dynamic>);
// //                     },
// //                   ),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildMissingItemTile(Map<String, dynamic> item) {
// //     final payload = item['payload'] as Map<String, dynamic>? ?? {};
// //     return Card(
// //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
// //       elevation: 1,
// //       child: ListTile(
// //         dense: true,
// //         leading: const Icon(Icons.qr_code, color: Color(0xFFD4AF37)),
// //         title: Text(item['epcHex']?.toString() ?? '-',
// //             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
// //         subtitle: Text(
// //           [
// //             if (payload['carat'] != null) "عيار: ${payload['carat']}",
// //             if (payload['weight'] != null) "وزن: ${payload['weight']}",
// //             if (payload['type'] != null) "نوع: ${payload['type']}",
// //             if (payload['kind'] != null) "صنف: ${payload['kind']}",
// //           ].join(' • '),
// //           style: const TextStyle(fontSize: 11),
// //         ),
// //         trailing: IconButton(
// //           icon: const Icon(Icons.image, color: Colors.blue, size: 20),
// //           onPressed: () => _showItemImages(item['epcHex']?.toString()),
// //         ),
// //       ),
// //     );
// //   }

// //   Future<void> _showItemImages(String? epcHex) async {
// //     if (epcHex == null || epcHex.isEmpty) return;
// //     final uid = FirebaseAuth.instance.currentUser!.uid;
// //     final storageRef = FirebaseStorage.instance
// //         .ref()
// //         .child('images')
// //         .child('users')
// //         .child(uid)
// //         .child(epcHex);

// //     try {
// //       final result = await storageRef.listAll();
// //       if (result.items.isEmpty) {
// //         if (!mounted) return;
// //         ScaffoldMessenger.of(context)
// //             .showSnackBar(const SnackBar(content: Text('لا يوجد صور محفوظة')));
// //         return;
// //       }
// //       final urls =
// //           await Future.wait(result.items.map((ref) => ref.getDownloadURL()));
// //       if (!mounted) return;
// //       showDialog(
// //         context: context,
// //         builder: (_) => Dialog(
// //           child: Container(
// //             padding: const EdgeInsets.all(8),
// //             width: double.maxFinite,
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 const Text("صور الشريحة",
// //                     style:
// //                         TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// //                 const SizedBox(height: 8),
// //                 SizedBox(
// //                     height: 400,
// //                     child: ListView.builder(
// //                         scrollDirection: Axis.horizontal,
// //                         itemCount: urls.length,
// //                         itemBuilder: (_, i) => Padding(
// //                             padding: const EdgeInsets.all(4),
// //                             child: Image.network(urls[i])))),
// //                 TextButton(
// //                     onPressed: () => Navigator.pop(context),
// //                     child: const Text("إغلاق")),
// //               ],
// //             ),
// //           ),
// //         ),
// //       );
// //     } catch (_) {}
// //   }
// //   // ================= نهاية المفقود =================

// //   Future<void> _printReport() async {
// //     if (_currentDocs.isEmpty) return;
// //     final arabicFont = pw.Font.ttf(
// //         await rootBundle.load("assets/fonts/NotoSansArabic-Regular.ttf"));
// //     final arabicFontBold = pw.Font.ttf(
// //         await rootBundle.load("assets/fonts/NotoSansArabic-Bold.ttf"));
// //     final pdf = pw.Document();
// //     final items =
// //         _currentDocs.map((e) => e.data() as Map<String, dynamic>).toList();

// //     double totalWeight = 0, totalWage = 0, totalCost = 0;
// //     int totalCount = 0;
// //     int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
// //     double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;

// //     for (var doc in _currentDocs) {
// //       final item = doc.data() as Map<String, dynamic>;
// //       final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
// //       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// //       final wage = double.tryParse(payload['wage']?.toString() ?? "0") ?? 0;
// //       final cost = double.tryParse(payload['cost']?.toString() ?? "0") ?? 0;
// //       final carat = payload['carat']?.toString();
// //       final category = item['category']?.toString();
// //       totalCount++;
// //       totalWeight += weight;
// //       totalWage += wage;
// //       totalCost += cost;
// //       if (carat == "18") {
// //         count18++;
// //         weight18 += weight;
// //       }
// //       if (carat == "21") {
// //         count21++;
// //         weight21 += weight;
// //       }
// //       if (carat == "22") {
// //         count22++;
// //         weight22 += weight;
// //       }
// //       if (category == "bullion") {
// //         countBullion++;
// //         weightBullion += weight;
// //       }
// //       if (category == "gem") {
// //         countGem++;
// //       }
// //     }

// //     pdf.addPage(
// //       pw.MultiPage(
// //         pageFormat: PdfPageFormat.a4,
// //         textDirection: pw.TextDirection.rtl,
// //         theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
// //         build: (context) => [
// //           pw.Text("تقرير المفقودات",
// //               style:
// //                   pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
// //           pw.SizedBox(height: 10),
// //           pw.Table(
// //             border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
// //             columnWidths: const {
// //               0: pw.FlexColumnWidth(3.5),
// //               1: pw.FlexColumnWidth(1),
// //               2: pw.FlexColumnWidth(1.5),
// //               3: pw.FlexColumnWidth(1),
// //               4: pw.FlexColumnWidth(1),
// //               5: pw.FlexColumnWidth(0.8),
// //               6: pw.FlexColumnWidth(1.2),
// //               7: pw.FlexColumnWidth(1.2),
// //               8: pw.FlexColumnWidth(1.5),
// //               9: pw.FlexColumnWidth(1.5)
// //             },
// //             children: [
// //               pw.TableRow(
// //                 decoration: pw.BoxDecoration(color: PdfColors.grey300),
// //                 children: [
// //                   "كود",
// //                   "قسم",
// //                   "تاريخ",
// //                   "وزن",
// //                   "أجر",
// //                   "عيار",
// //                   "نوع",
// //                   "تكلفة",
// //                   "مكونات",
// //                   "ملاحظات"
// //                 ]
// //                     .map((e) => pw.Padding(
// //                           padding: const pw.EdgeInsets.all(4),
// //                           child: pw.Text(e,
// //                               textAlign: pw.TextAlign.center,
// //                               style: pw.TextStyle(
// //                                   fontSize: 10,
// //                                   fontWeight: pw.FontWeight.bold)),
// //                         ))
// //                     .toList(),
// //               ),
// //               ...items.map((item) {
// //                 final date = (item['lastSeenAt'] as Timestamp?)?.toDate();
// //                 final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
// //                 final epc = item['epcHex']?.toString() ?? '';
// //                 final codeFontSize = epc.length > 28 ? 6.0 : 8.0;
// //                 final codeWidget = pw.Row(
// //                   mainAxisSize: pw.MainAxisSize.min,
// //                   mainAxisAlignment: pw.MainAxisAlignment.center,
// //                   children: epc.isEmpty
// //                       ? [
// //                           pw.Text("—",
// //                               style: pw.TextStyle(fontSize: codeFontSize))
// //                         ]
// //                       : epc.runes
// //                           .map((digit) => pw.Text(String.fromCharCode(digit),
// //                               style: pw.TextStyle(fontSize: codeFontSize)))
// //                           .toList(),
// //                 );
// //                 return pw.TableRow(
// //                   children: [
// //                     pw.Padding(
// //                         padding: const pw.EdgeInsets.all(2), child: codeWidget),
// //                     pw.Text(translateCategory(item['category']),
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(
// //                         date != null
// //                             ? DateFormat('yyyy/MM/dd').format(date)
// //                             : "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(payload['weight']?.toString() ?? "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(payload['wage']?.toString() ?? "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(payload['carat']?.toString() ?? "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(
// //                         payload['type']?.toString().isNotEmpty == true
// //                             ? payload['type'].toString()
// //                             : (payload['kind']?.toString() ?? "—"),
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(payload['cost']?.toString() ?? "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(payload['setComponents']?.toString() ?? "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                     pw.Text(payload['notes']?.toString() ?? "—",
// //                         textAlign: pw.TextAlign.center,
// //                         style: pw.TextStyle(fontSize: 8)),
// //                   ],
// //                 );
// //               }),
// //             ],
// //           ),
// //           pw.SizedBox(height: 15),
// //           pw.Container(
// //             padding: const pw.EdgeInsets.all(8),
// //             decoration: pw.BoxDecoration(
// //                 border: pw.Border.all(color: PdfColors.grey400)),
// //             child: pw.Column(
// //               crossAxisAlignment: pw.CrossAxisAlignment.start,
// //               children: [
// //                 pw.Text("إجماليات المفقودات",
// //                     style: pw.TextStyle(
// //                         fontSize: 12, fontWeight: pw.FontWeight.bold)),
// //                 pw.SizedBox(height: 8),
// //                 pw.Bullet(
// //                     text: "إجمالي عدد الشرائح المفقودة: $totalCount",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text:
// //                         "عدد شرائح عيار 18: $count18 (وزن: ${weight18.toStringAsFixed(2)})",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text:
// //                         "عدد شرائح عيار 21: $count21 (وزن: ${weight21.toStringAsFixed(2)})",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text:
// //                         "عدد شرائح عيار 22: $count22 (وزن: ${weight22.toStringAsFixed(2)})",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text:
// //                         "عدد السبائك: $countBullion (وزن: ${weightBullion.toStringAsFixed(2)})",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text: "عدد الأحجار الكريمة: $countGem",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text: "إجمالي الوزن: ${totalWeight.toStringAsFixed(2)}",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text: "إجمالي الأجر: ${totalWage.toStringAsFixed(2)}",
// //                     style: pw.TextStyle(fontSize: 8)),
// //                 pw.Bullet(
// //                     text: "إجمالي التكلفة: ${totalCost.toStringAsFixed(2)}",
// //                     style: pw.TextStyle(fontSize: 8)),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
// //   }

// //   List<QueryDocumentSnapshot> _applyClientFilters(
// //       List<QueryDocumentSnapshot> docs) {
// //     var filtered = docs;
// //     if (_selectedKinds.isNotEmpty) {
// //       filtered = filtered.where((doc) {
// //         final data = doc.data() as Map<String, dynamic>;
// //         final kind = data['payload']?['kind'];
// //         return _selectedKinds.contains(kind);
// //       }).toList();
// //     }
// //     if (_selectedTypes.isNotEmpty) {
// //       filtered = filtered.where((doc) {
// //         final data = doc.data() as Map<String, dynamic>;
// //         final type = data['payload']?['type'];
// //         return _selectedTypes.contains(type);
// //       }).toList();
// //     }
// //     if (_searchQuery.isNotEmpty) {
// //       final q = _searchQuery.toUpperCase();
// //       filtered = filtered.where((doc) {
// //         final data = doc.data() as Map<String, dynamic>;
// //         final epc = data['epcHex']?.toString().toUpperCase() ?? '';
// //         final qr = data['payload']?['qrCode']?.toString().toUpperCase() ?? '';
// //         return epc.contains(q) || qr.contains(q);
// //       }).toList();
// //     }
// //     return filtered;
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final theme = Theme.of(context);
// //     Query q = FS.invCol().orderBy('lastSeenAt', descending: true);
// //     if (_selectedRange != null) {
// //       final startDate = DateTime(_selectedRange!.start.year,
// //           _selectedRange!.start.month, _selectedRange!.start.day);
// //       final endDate = DateTime(_selectedRange!.end.year,
// //           _selectedRange!.end.month, _selectedRange!.end.day, 23, 59, 59);
// //       q = q
// //           .where('lastSeenAt', isGreaterThanOrEqualTo: startDate)
// //           .where('lastSeenAt', isLessThanOrEqualTo: endDate);
// //     }
// //     if (_selectedCategories.isNotEmpty) {
// //       q = q.where('category', whereIn: _selectedCategories.toList());
// //     }

// //     return Scaffold(
// //       backgroundColor: Colors.grey[50],
// //       appBar: AppBar(
// //         title:
// //             Text(_t("تقارير الجرد (المفقودات)", "Inventory Reports (Missing)")),
// //         backgroundColor: const Color(0xFFD4AF37),
// //         elevation: 2,
// //         shape: const RoundedRectangleBorder(
// //           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
// //         ),
// //       ),
// //       floatingActionButton: FloatingActionButton(
// //         backgroundColor: const Color(0xFFD4AF37),
// //         onPressed: _currentDocs.isEmpty ? null : _printReport,
// //         child: const Icon(Icons.print, color: Colors.white),
// //       ),
// //       body: Column(
// //         children: [
// //           _HeaderWithRangePicker(
// //             title: '',
// //             onPick: () async {
// //               final picked = await showDateRangePicker(
// //                 context: context,
// //                 firstDate: DateTime(2020),
// //                 lastDate: DateTime.now(),
// //                 initialDateRange: _selectedRange,
// //               );
// //               if (picked != null) {
// //                 setState(() {
// //                   _selectedRange = picked;
// //                   _visibleCount = 10; // إعادة ضبط السكرول
// //                 });
// //               }
// //             },
// //             range: _selectedRange,
// //             gradientColors: const [Colors.blue, Color(0xFFB5D4F6)],
// //             icon: Icons.inventory_2_rounded,
// //           ),
// //           Expanded(
// //             child: StreamBuilder<QuerySnapshot>(
// //               stream: q.snapshots(),
// //               builder: (ctx, snap) {
// //                 if (!snap.hasData) {
// //                   return const Center(child: CircularProgressIndicator());
// //                 }
// //                 final docs = snap.data!.docs;

// //                 // ✅ المفقود = ما في الداتابيز، المجرود = الإجمالي - المفقود
// //                 final missingCount = docs.length;
// //                 final scannedCount = _isLoadingTags
// //                     ? 0
// //                     : (_allTags.length - missingCount)
// //                         .clamp(0, _allTags.length);

// //                 if (docs.isEmpty && _allTags.isEmpty) {
// //                   return _buildEmptyState(
// //                     icon: Icons.inventory_2_outlined,
// //                     title: _t('لا توجد عمليات جرد', 'No inventory actions'),
// //                     subtitle: _t('ابدأ بعملية جرد جديدة',
// //                         'Start a new inventory action'),
// //                   );
// //                 }

// //                 final filteredDocs = _applyClientFilters(docs);
// //                 final totals = _getTotals(filteredDocs);

// //                 final allCategories = docs
// //                     .map((e) => (e.data() as Map<String, dynamic>)['category'])
// //                     .whereType<String>()
// //                     .toSet()
// //                     .toList();
// //                 final allKinds = docs
// //                     .map((e) =>
// //                         (e.data() as Map<String, dynamic>)['payload']?['kind'])
// //                     .whereType<String>()
// //                     .toSet()
// //                     .toList();
// //                 final allTypes = docs
// //                     .map((e) =>
// //                         (e.data() as Map<String, dynamic>)['payload']?['type'])
// //                     .whereType<String>()
// //                     .toSet()
// //                     .toList();

// //                 if (!identical(_currentDocs, filteredDocs)) {
// //                   WidgetsBinding.instance.addPostFrameCallback((_) {
// //                     if (mounted) setState(() => _currentDocs = filteredDocs);
// //                   });
// //                 }

// //                 // ✅ تحديد العناصر التي سيتم عرضها بناءً على السكرول
// //                 final displayDocs = filteredDocs.take(_visibleCount).toList();

// //                 return ListView.builder(
// //                   controller: _scrollController, // ✅ ربط السكرول
// //                   padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
// //                   itemCount: displayDocs.length + 1,
// //                   itemBuilder: (ctx, i) {
// //                     if (i == 0) {
// //                       return _buildHeaderSection(allCategories, allKinds,
// //                           allTypes, totals, scannedCount, missingCount);
// //                     }
// //                     final doc = displayDocs[i - 1]; // ✅ عرض العناصر المحملة فقط
// //                     final data = doc.data() as Map<String, dynamic>;
// //                     return RepaintBoundary(
// //                       child: _buildItemCard(
// //                         context: context,
// //                         epcHex: data['epcHex'] ?? '',
// //                         category: data['category'] as String?,
// //                         createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
// //                         payload: data['payload'] as Map<String, dynamic>?,
// //                         payment: data['payment'] as Map<String, dynamic>?,
// //                         theme: theme,
// //                         showPrice: false,
// //                         lang: _lang,
// //                       ),
// //                     );
// //                   },
// //                 );
// //               },
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHeaderSection(
// //       List<String> allCategories,
// //       List<String> allKinds,
// //       List<String> allTypes,
// //       Map<String, dynamic> totals,
// //       int scannedCount,
// //       int missingCount) {
// //     return Column(
// //       crossAxisAlignment: CrossAxisAlignment.start,
// //       children: [
// //         Row(
// //           children: [
// //             Expanded(
// //               flex: 2,
// //               child: Container(
// //                 padding:
// //                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //                 decoration: BoxDecoration(
// //                   color: Colors.green.withOpacity(0.1),
// //                   borderRadius: BorderRadius.circular(12),
// //                   border: Border.all(color: Colors.green.withOpacity(0.3)),
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     const Icon(Icons.inventory_2,
// //                         color: Colors.green, size: 22),
// //                     const SizedBox(width: 8),
// //                     Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(_t('تم جردها', 'Scanned'),
// //                             style: const TextStyle(
// //                                 color: Colors.green,
// //                                 fontSize: 11,
// //                                 fontWeight: FontWeight.bold)),
// //                         Text('$scannedCount',
// //                             style: const TextStyle(
// //                                 color: Colors.green,
// //                                 fontSize: 18,
// //                                 fontWeight: FontWeight.bold)),
// //                       ],
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(width: 8),
// //             Expanded(
// //               flex: 2,
// //               child: Container(
// //                 padding:
// //                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //                 decoration: BoxDecoration(
// //                   color: Colors.red.withOpacity(0.1),
// //                   borderRadius: BorderRadius.circular(12),
// //                   border: Border.all(color: Colors.red.withOpacity(0.3)),
// //                 ),
// //                 child: Row(
// //                   children: [
// //                     const Icon(Icons.warning_amber_rounded,
// //                         color: Colors.red, size: 22),
// //                     const SizedBox(width: 8),
// //                     Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         Text(_t('مفقود', 'Missing'),
// //                             style: const TextStyle(
// //                                 color: Colors.red,
// //                                 fontSize: 11,
// //                                 fontWeight: FontWeight.bold)),
// //                         Text('$missingCount',
// //                             style: const TextStyle(
// //                                 color: Colors.red,
// //                                 fontSize: 18,
// //                                 fontWeight: FontWeight.bold)),
// //                       ],
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //             const SizedBox(width: 8),
// //             Expanded(
// //               flex: 3,
// //               child: ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.red,
// //                   minimumSize: const Size.fromHeight(50),
// //                   shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12)),
// //                 ),
// //                 icon: _isLoadingTags
// //                     ? const SizedBox(
// //                         width: 16,
// //                         height: 16,
// //                         child: CircularProgressIndicator(
// //                             color: Colors.white, strokeWidth: 2))
// //                     : const Icon(Icons.assignment_late,
// //                         color: Colors.white, size: 20),
// //                 label: Text(
// //                   _t("عرض المفقود", "Show Missing"),
// //                   style: const TextStyle(
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.bold,
// //                       fontSize: 13),
// //                 ),
// //                 onPressed: _isLoadingTags ? null : _calculateAndShowMissing,
// //               ),
// //             ),
// //           ],
// //         ),
// //         const SizedBox(height: 12),
// //         TextField(
// //           controller: _searchCtrl,
// //           onChanged: (v) {
// //             setState(() {
// //               _searchQuery = v.trim();
// //               _visibleCount = 10;
// //             });
// //           },
// //           decoration: InputDecoration(
// //             hintText: _t('بحث برقم الشريحة...', 'Search EPC...'),
// //             prefixIcon: const Icon(Icons.search, size: 20),
// //             suffixIcon: _searchQuery.isNotEmpty
// //                 ? IconButton(
// //                     icon: const Icon(Icons.clear, size: 18),
// //                     onPressed: () {
// //                       _searchCtrl.clear();
// //                       setState(() {
// //                         _searchQuery = '';
// //                         _visibleCount = 10;
// //                       });
// //                     })
// //                 : null,
// //             filled: true,
// //             fillColor: Colors.white,
// //             border: OutlineInputBorder(
// //                 borderRadius: BorderRadius.circular(12),
// //                 borderSide: BorderSide.none),
// //             contentPadding:
// //                 const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
// //             isDense: true,
// //           ),
// //         ),
// //         const SizedBox(height: 10),
// //         if (allCategories.isNotEmpty) ...[
// //           Text(_t('اختر القسم', 'Select Category'),
// //               style:
// //                   const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
// //           const SizedBox(height: 6),
// //           Wrap(
// //             spacing: 8,
// //             runSpacing: 4,
// //             children: allCategories.map((cat) {
// //               final selected = _selectedCategories.contains(cat);
// //               return FilterChip(
// //                 label: Text(translateCategory(cat)),
// //                 selected: selected,
// //                 selectedColor: const Color(0xFFD4AF37).withOpacity(0.25),
// //                 checkmarkColor: const Color(0xFFD4AF37),
// //                 onSelected: (val) {
// //                   setState(() {
// //                     if (val) {
// //                       _selectedCategories.add(cat);
// //                     } else {
// //                       _selectedCategories.remove(cat);
// //                     }
// //                     _selectedKinds.clear();
// //                     _selectedTypes.clear();
// //                     _visibleCount = 10;
// //                   });
// //                 },
// //               );
// //             }).toList(),
// //           ),
// //           const SizedBox(height: 8),
// //         ],
// //         if (_selectedCategories.isNotEmpty &&
// //             (allKinds.isNotEmpty || allTypes.isNotEmpty)) ...[
// //           InkWell(
// //             onTap: () => setState(() => _isTypeExpanded = !_isTypeExpanded),
// //             child: Padding(
// //               padding: const EdgeInsets.symmetric(vertical: 4),
// //               child: Row(
// //                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //                 children: [
// //                   Text(_t('اختر النوع', 'Select Type'),
// //                       style: const TextStyle(
// //                           fontSize: 15, fontWeight: FontWeight.bold)),
// //                   Icon(_isTypeExpanded
// //                       ? Icons.keyboard_arrow_up
// //                       : Icons.keyboard_arrow_down),
// //                 ],
// //               ),
// //             ),
// //           ),
// //           AnimatedCrossFade(
// //             duration: const Duration(milliseconds: 200),
// //             crossFadeState: _isTypeExpanded
// //                 ? CrossFadeState.showFirst
// //                 : CrossFadeState.showSecond,
// //             firstChild: Wrap(
// //               spacing: 8,
// //               runSpacing: 4,
// //               children: [
// //                 ...allKinds.map((kind) {
// //                   final selected = _selectedKinds.contains(kind);
// //                   return FilterChip(
// //                       label: Text(kind),
// //                       selected: selected,
// //                       onSelected: (val) => setState(() {
// //                             val
// //                                 ? _selectedKinds.add(kind)
// //                                 : _selectedKinds.remove(kind);
// //                             _visibleCount = 10;
// //                           }));
// //                 }),
// //                 ...allTypes.map((type) {
// //                   final selected = _selectedTypes.contains(type);
// //                   return FilterChip(
// //                       label: Text(type),
// //                       selected: selected,
// //                       onSelected: (val) => setState(() {
// //                             val
// //                                 ? _selectedTypes.add(type)
// //                                 : _selectedTypes.remove(type);
// //                             _visibleCount = 10;
// //                           }));
// //                 }),
// //               ],
// //             ),
// //             secondChild: const SizedBox(),
// //           ),
// //           const SizedBox(height: 12),
// //         ],
// //         _buildBarChart(totals, lang: _lang),
// //         const SizedBox(height: 12),
// //         _TotalsCard(totals: totals, lang: _lang),
// //         const SizedBox(height: 8),
// //         Row(
// //           children: [
// //             const Icon(Icons.list_alt, color: Color(0xFFD4AF37)),
// //             const SizedBox(width: 8),
// //             Text(
// //                 _t('العناصر المفقودة (${_currentDocs.length})',
// //                     'Missing Items (${_currentDocs.length})'),
// //                 style:
// //                     const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
// //           ],
// //         ),
// //         const SizedBox(height: 8),
// //       ],
// //     );
// //   }

// //   // ✅ بناء الرسم البياني
// //   Widget _buildBarChart(Map<String, dynamic> totals,
// //       {bool showPrice = false, String lang = 'ar'}) {
// //     String t(String ar, String en) => lang == 'ar' ? ar : en;
// //     final colorMap = <String, Color>{
// //       t('عيار 18', 'Carat 18'): Colors.green,
// //       t('عيار 21', 'Carat 21'): Colors.blue,
// //       t('عيار 22', 'Carat 22'): Colors.orange,
// //       t('سبائك', 'Bullion'): Colors.brown,
// //       t('أحجار', 'Gems'): Colors.purple
// //     };
// //     final allLabels = lang == 'ar'
// //         ? ['عيار 18', 'عيار 21', 'عيار 22', 'سبائك', 'أحجار']
// //         : ['Carat 18', 'Carat 21', 'Carat 22', 'Bullion', 'Gems'];
// //     final counts = <double>[];
// //     final weights = <double>[];

// //     for (final label in allLabels) {
// //       switch (label) {
// //         case 'عيار 18':
// //         case 'Carat 18':
// //           counts.add((totals['carat18Count'] ?? 0).toDouble());
// //           weights.add((totals['carat18'] ?? 0.0) as double);
// //           break;
// //         case 'عيار 21':
// //         case 'Carat 21':
// //           counts.add((totals['carat21Count'] ?? 0).toDouble());
// //           weights.add((totals['carat21'] ?? 0.0) as double);
// //           break;
// //         case 'عيار 22':
// //         case 'Carat 22':
// //           counts.add((totals['carat22Count'] ?? 0).toDouble());
// //           weights.add((totals['carat22'] ?? 0.0) as double);
// //           break;
// //         case 'سبائك':
// //         case 'Bullion':
// //           counts.add((totals['bullionCount'] ?? 0).toDouble());
// //           weights.add((totals['bullionWeight'] ?? 0.0) as double);
// //           break;
// //         case 'أحجار':
// //         case 'Gems':
// //           counts.add((totals['gemCount'] ?? 0).toDouble());
// //           weights.add(0.0);
// //           break;
// //       }
// //     }

// //     double maxY = 10;
// //     for (var c in counts) {
// //       if (c > maxY) maxY = c;
// //     }
// //     maxY *= 1.2;

// //     return Container(
// //       height: 250,
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: Colors.white,
// //         borderRadius: BorderRadius.circular(14),
// //         boxShadow: [
// //           BoxShadow(
// //               color: Colors.black.withOpacity(0.05),
// //               blurRadius: 6,
// //               offset: const Offset(0, 3))
// //         ],
// //       ),
// //       child: BarChart(
// //         BarChartData(
// //           alignment: BarChartAlignment.spaceAround,
// //           maxY: maxY,
// //           barTouchData: BarTouchData(
// //             touchTooltipData: BarTouchTooltipData(
// //               getTooltipItem: (group, groupIndex, rod, rodIndex) {
// //                 final label = allLabels[group.x.toInt()];
// //                 return BarTooltipItem(
// //                   '$label\n${rod.toY.toInt()}',
// //                   const TextStyle(
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.bold,
// //                       fontSize: 12),
// //                 );
// //               },
// //             ),
// //           ),
// //           titlesData: FlTitlesData(
// //             show: true,
// //             bottomTitles: AxisTitles(
// //               sideTitles: SideTitles(
// //                 showTitles: true,
// //                 getTitlesWidget: (value, meta) {
// //                   if (value.toInt() >= 0 && value.toInt() < allLabels.length) {
// //                     return Padding(
// //                       padding: const EdgeInsets.only(top: 8.0),
// //                       child: Text(
// //                         allLabels[value.toInt()],
// //                         style: const TextStyle(
// //                             fontSize: 10, fontWeight: FontWeight.bold),
// //                       ),
// //                     );
// //                   }
// //                   return const SizedBox();
// //                 },
// //               ),
// //             ),
// //             leftTitles:
// //                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// //             topTitles:
// //                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// //             rightTitles:
// //                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
// //           ),
// //           gridData: const FlGridData(show: false),
// //           borderData: FlBorderData(show: false),
// //           barGroups: List.generate(allLabels.length, (i) {
// //             final color = colorMap[allLabels[i]] ?? Colors.grey;
// //             return BarChartGroupData(
// //               x: i,
// //               barRods: [
// //                 BarChartRodData(
// //                   toY: counts[i],
// //                   color: color,
// //                   width: 22,
// //                   borderRadius: BorderRadius.circular(6),
// //                 ),
// //               ],
// //             );
// //           }),
// //         ),
// //       ),
// //     );
// //   }

// //   // ✅ بناء كارت الإجماليات
// //   Widget _buildEmptyState(
// //       {required IconData icon,
// //       required String title,
// //       required String subtitle}) {
// //     return Center(
// //       child: Column(
// //         mainAxisAlignment: MainAxisAlignment.center,
// //         children: [
// //           Icon(icon, size: 80, color: Colors.grey.shade400),
// //           const SizedBox(height: 16),
// //           Text(title,
// //               style: TextStyle(
// //                   fontSize: 16,
// //                   fontWeight: FontWeight.bold,
// //                   color: Colors.grey.shade600)),
// //           const SizedBox(height: 8),
// //           Text(subtitle,
// //               style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
// //         ],
// //       ),
// //     );
// //   }

// //   // ✅ بناء كارت العنصر
// //   Widget _buildItemCard({
// //     required BuildContext context,
// //     required String epcHex,
// //     required String? category,
// //     required DateTime? createdAt,
// //     required Map<String, dynamic>? payload,
// //     required Map<String, dynamic>? payment,
// //     required ThemeData theme,
// //     required bool showPrice,
// //     required String lang,
// //   }) {
// //     String t(String ar, String en) => lang == 'ar' ? ar : en;
// //     final cat = category ?? 'غير محدد';
// //     final catName = translateCategory(cat);

// //     IconData catIcon = Icons.help_outline;
// //     Color catColor = Colors.grey;
// //     switch (cat) {
// //       case 'gold':
// //         catIcon = Icons.workspace_premium;
// //         catColor = const Color(0xFFD4AF37);
// //         break;
// //       case 'bullion':
// //         catIcon = Icons.account_balance;
// //         catColor = const Color(0xFFD4AF37);
// //         break;
// //       case 'gem':
// //         catIcon = Icons.diamond;
// //         catColor = Colors.purple;
// //         break;
// //       case 'scrap':
// //         catIcon = Icons.recycling;
// //         catColor = Colors.orange;
// //         break;
// //     }

// //     return Container(
// //       margin: const EdgeInsets.only(bottom: 10),
// //       decoration: BoxDecoration(
// //           color: Colors.black,
// //           borderRadius: BorderRadius.circular(12),
// //           border: Border.all(color: catColor.withOpacity(0.3))),
// //       child: Theme(
// //         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
// //         child: ExpansionTile(
// //           iconColor: catColor,
// //           collapsedIconColor: catColor,
// //           leading: Container(
// //             padding: const EdgeInsets.all(8),
// //             decoration: BoxDecoration(
// //                 color: catColor.withOpacity(0.15),
// //                 borderRadius: BorderRadius.circular(8)),
// //             child: Icon(catIcon, color: catColor, size: 20),
// //           ),
// //           title: Text(
// //             epcHex.isNotEmpty ? epcHex : 'بدون شريحة',
// //             style: const TextStyle(
// //                 color: Colors.white,
// //                 fontFamily: 'monospace',
// //                 fontWeight: FontWeight.w600,
// //                 fontSize: 14),
// //           ),
// //           subtitle: Padding(
// //             padding: const EdgeInsets.only(top: 4),
// //             child: Row(
// //               children: [
// //                 Container(
// //                   padding:
// //                       const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
// //                   decoration: BoxDecoration(
// //                       color: catColor.withOpacity(0.2),
// //                       borderRadius: BorderRadius.circular(6)),
// //                   child: Text(catName,
// //                       style: TextStyle(
// //                           color: catColor,
// //                           fontSize: 10,
// //                           fontWeight: FontWeight.bold)),
// //                 ),
// //                 const SizedBox(width: 8),
// //                 if (createdAt != null)
// //                   Text(DateFormat('yyyy/MM/dd - hh:mm a').format(createdAt),
// //                       style:
// //                           const TextStyle(color: Colors.white70, fontSize: 11)),
// //               ],
// //             ),
// //           ),
// //           children: [
// //             Container(
// //               padding: const EdgeInsets.all(14),
// //               decoration: const BoxDecoration(
// //                   color: Colors.black,
// //                   borderRadius:
// //                       BorderRadius.vertical(bottom: Radius.circular(12))),
// //               child: Row(
// //                 crossAxisAlignment: CrossAxisAlignment.start,
// //                 children: [
// //                   Expanded(
// //                     flex: 2,
// //                     child: Column(
// //                       crossAxisAlignment: CrossAxisAlignment.start,
// //                       children: [
// //                         if (payload?['carat'] != null)
// //                           _row(Icons.grade, 'العيار', '${payload!['carat']}',
// //                               catColor),
// //                         if (payload?['weight'] != null)
// //                           _row(Icons.scale, 'الوزن', '${payload!['weight']} جم',
// //                               catColor),
// //                         if (payload?['wage'] != null)
// //                           _row(Icons.attach_money, 'المصنعية',
// //                               '${payload!['wage']}', catColor),
// //                         if (payload?['cost'] != null)
// //                           _row(Icons.payments, 'التكلفة', '${payload!['cost']}',
// //                               catColor),
// //                         if (payload?['type'] != null)
// //                           _row(Icons.diamond, 'النوع', '${payload!['type']}',
// //                               catColor),
// //                         if (payload?['kind'] != null)
// //                           _row(Icons.category, 'الصنف', '${payload!['kind']}',
// //                               catColor),
// //                         if (payload?['qrCode'] != null)
// //                           _row(Icons.qr_code, 'الباركود',
// //                               '${payload!['qrCode']}', catColor),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Expanded(
// //                     flex: 1,
// //                     child: Column(
// //                       mainAxisAlignment: MainAxisAlignment.center,
// //                       children: [
// //                         if (payload?['qrCode'] != null)
// //                           Center(
// //                             child: (payload!['showQr'] == true)
// //                                 ? QrImageView(
// //                                     data: payload['qrCode'],
// //                                     version: QrVersions.auto,
// //                                     size: 70.0,
// //                                     backgroundColor: Colors.white)
// //                                 : Container(
// //                                     color: Colors.white,
// //                                     padding: const EdgeInsets.all(3),
// //                                     child: BarcodeWidget(
// //                                         barcode: Barcode.code128(),
// //                                         data: payload['qrCode'],
// //                                         width: 80,
// //                                         height: 30)),
// //                           ),
// //                         const SizedBox(height: 8),
// //                         GestureDetector(
// //                           onTap: () => _showItemImages(epcHex),
// //                           child: Column(
// //                             children: [
// //                               Container(
// //                                   padding: const EdgeInsets.all(8),
// //                                   decoration: BoxDecoration(
// //                                       color: Colors.grey.withOpacity(0.2),
// //                                       shape: BoxShape.circle),
// //                                   child: const Icon(Icons.image,
// //                                       color: Colors.white, size: 20)),
// //                               const SizedBox(height: 4),
// //                               const Text('الصور',
// //                                   style: TextStyle(
// //                                       color: Colors.white,
// //                                       fontSize: 10,
// //                                       fontWeight: FontWeight.bold)),
// //                             ],
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _row(IconData icon, String label, String value, Color color) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 3),
// //       child: Row(
// //         children: [
// //           Icon(icon, size: 14, color: color),
// //           const SizedBox(width: 6),
// //           Text('$label: ',
// //               style: const TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 12,
// //                   color: Colors.white70)),
// //           Expanded(
// //               child: Text(value,
// //                   style: const TextStyle(
// //                       fontSize: 13,
// //                       color: Colors.white,
// //                       fontWeight: FontWeight.w600))),
// //         ],
// //       ),
// //     );
// //   }
// // }

// // // ============ Widgets المساعدة (خارج الكلاس) ============

// // class _HeaderWithRangePicker extends StatelessWidget {
// //   final String title;
// //   final VoidCallback onPick;
// //   final DateTimeRange? range;
// //   final List<Color> gradientColors;
// //   final IconData icon;

// //   const _HeaderWithRangePicker({
// //     required this.title,
// //     required this.onPick,
// //     required this.range,
// //     required this.gradientColors,
// //     required this.icon,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return InkWell(
// //       onTap: onPick,
// //       child: Container(
// //         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //         decoration: BoxDecoration(
// //           gradient: LinearGradient(
// //             colors: gradientColors,
// //             begin: Alignment.topLeft,
// //             end: Alignment.bottomRight,
// //           ),
// //           borderRadius:
// //               const BorderRadius.vertical(bottom: Radius.circular(16)),
// //         ),
// //         child: Row(
// //           children: [
// //             Icon(icon, color: Colors.white),
// //             const SizedBox(width: 10),
// //             Expanded(
// //               child: Text(
// //                 range != null
// //                     ? '${DateFormat('yyyy/MM/dd').format(range!.start)} - ${DateFormat('yyyy/MM/dd').format(range!.end)}'
// //                     : 'اختر التاريخ',
// //                 style: const TextStyle(
// //                     color: Colors.white,
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 14),
// //               ),
// //             ),
// //             const Icon(Icons.date_range, color: Colors.white),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _TotalsCard extends StatelessWidget {
// //   final Map<String, dynamic> totals;
// //   final String lang;

// //   const _TotalsCard({required this.totals, required this.lang});

// //   String t(String ar, String en) => lang == 'ar' ? ar : en;

// //   @override
// //   Widget build(BuildContext context) {
// //     return Card(
// //       color: Colors.black,
// //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
// //       margin: const EdgeInsets.only(bottom: 12),
// //       child: Theme(
// //         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
// //         child: ExpansionTile(
// //           iconColor: const Color(0xFFD4AF37),
// //           collapsedIconColor: const Color(0xFFD4AF37),
// //           tilePadding: const EdgeInsets.symmetric(horizontal: 16),
// //           title: Row(
// //             children: [
// //               const Icon(Icons.analytics, color: Color(0xFFD4AF37)),
// //               const SizedBox(width: 8),
// //               Text(
// //                 t('📊 إحصائيات المفقودات', '📊 Missing Stats'),
// //                 style: const TextStyle(
// //                     color: Colors.white,
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16),
// //               ),
// //             ],
// //           ),
// //           children: [
// //             Padding(
// //               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
// //               child: Column(
// //                 crossAxisAlignment: CrossAxisAlignment.stretch,
// //                 children: [
// //                   Container(
// //                     padding: const EdgeInsets.all(12),
// //                     decoration: BoxDecoration(
// //                       color: const Color(0xFFD4AF37).withOpacity(0.15),
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                     child: Column(
// //                       children: [
// //                         _buildDetailRow(
// //                             Icons.format_list_numbered,
// //                             t('إجمالي المفقود', 'Total Missing'),
// //                             totals['count'].toString()),
// //                         _buildDetailRow(
// //                             Icons.scale,
// //                             t('إجمالي الوزن', 'Total Weight'),
// //                             '${totals['totalWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'),
// //                         _buildDetailRow(
// //                             Icons.attach_money,
// //                             t('إجمالي الأجر', 'Total Wage'),
// //                             totals['totalWage'].toStringAsFixed(2)),
// //                         _buildDetailRow(
// //                             Icons.attach_money,
// //                             t('إجمالي التكلفة', 'Total Cost'),
// //                             totals['totalCost'].toStringAsFixed(2)),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(height: 12),
// //                   _buildDeptBreakdown('⭐ عيار 18', [
// //                     [t('عدد', 'Count'), totals['carat18Count'].toString()],
// //                     [
// //                       t('وزن', 'Weight'),
// //                       '${totals['carat18'].toStringAsFixed(2)} ${t('جم', 'g')}'
// //                     ],
// //                   ]),
// //                   _buildDeptBreakdown('⭐ عيار 21', [
// //                     [t('عدد', 'Count'), totals['carat21Count'].toString()],
// //                     [
// //                       t('وزن', 'Weight'),
// //                       '${totals['carat21'].toStringAsFixed(2)} ${t('جم', 'g')}'
// //                     ],
// //                   ]),
// //                   _buildDeptBreakdown('⭐ عيار 22', [
// //                     [t('عدد', 'Count'), totals['carat22Count'].toString()],
// //                     [
// //                       t('وزن', 'Weight'),
// //                       '${totals['carat22'].toStringAsFixed(2)} ${t('جم', 'g')}'
// //                     ],
// //                   ]),
// //                   _buildDeptBreakdown('🏅 سبائك', [
// //                     [t('عدد', 'Count'), totals['bullionCount'].toString()],
// //                     [
// //                       t('وزن', 'Weight'),
// //                       '${totals['bullionWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'
// //                     ],
// //                   ]),
// //                   _buildDeptBreakdown('💎 أحجار', [
// //                     [t('عدد', 'Count'), totals['gemCount'].toString()],
// //                   ]),
// //                 ],
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildDetailRow(IconData icon, String label, String value) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 3),
// //       child: Row(
// //         children: [
// //           Icon(icon, size: 15, color: const Color(0xFFD4AF37)),
// //           const SizedBox(width: 8),
// //           Text('$label: ',
// //               style: const TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 14,
// //                   color: Colors.white)),
// //           Expanded(
// //             child: Text(value,
// //                 style: const TextStyle(
// //                     fontWeight: FontWeight.w600,
// //                     fontSize: 14,
// //                     color: Colors.white)),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildDeptBreakdown(String title, List<List<String>> rows) {
// //     return Padding(
// //       padding: const EdgeInsets.only(top: 8),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(title,
// //               style: const TextStyle(
// //                   color: Colors.white,
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 14)),
// //           const SizedBox(height: 4),
// //           ...rows.map((r) => _buildDetailRow(Icons.circle, r[0], r[1])),
// //           const Divider(color: Colors.white24, height: 16),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'dart:ui' as ui;
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';
// import 'package:flutter/services.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:barcode_widget/barcode_widget.dart';
// import 'package:intl/intl.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:pdf/pdf.dart';
// import 'package:pdf/widgets.dart' as pw;
// import 'package:printing/printing.dart';
// import '../services/firestore_service.dart';

// class GardPage extends StatefulWidget {
//   const GardPage({super.key});

//   @override
//   State<GardPage> createState() => _GardPageState();
// }

// class _GardPageState extends State<GardPage> {
//   DateTimeRange? _selectedRange;
//   final Set<String> _selectedCategories = {};
//   final Set<String> _selectedKinds = {};
//   final Set<String> _selectedTypes = {};
//   bool _isTypeExpanded = false;

//   String _lang = 'ar';
//   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
//   List<QueryDocumentSnapshot> _currentDocs = [];

//   // ✅ كاش
//   Map<String, dynamic>? _cachedTotals;
//   String _cachedTotalsKey = '';
//   String _searchQuery = '';
//   final TextEditingController _searchCtrl = TextEditingController();

//   // ✅ بيانات المفقود
//   List<Map<String, dynamic>> _allTags = [];
//   bool _isLoadingTags = false;

//   // ✅ متغيرات التحميل التدريجي (20 عنصر)
//   int _visibleCount = 20;
//   bool _isLoadingMore = false;
//   int _totalFilteredCount = 0;
//   final ScrollController _scrollController = ScrollController();

//   @override
//   void initState() {
//     super.initState();
//     _loadLanguage();
//     _fetchAllTags(); // جلب كل الشرائح للحساب
//     final now = DateTime.now();
//     final startOfDay = DateTime(now.year, now.month, now.day);
//     final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
//     _selectedRange = DateTimeRange(start: startOfDay, end: endOfDay);

//     _scrollController.addListener(_scrollListener);
//   }

//   // ✅ دالة مراقبة السكرول لتحميل 20 عنصر إضافية
//   void _scrollListener() {
//     if (_scrollController.position.pixels >=
//         _scrollController.position.maxScrollExtent - 100) {
//       if (!_isLoadingMore && _visibleCount < _totalFilteredCount) {
//         // إظهار مؤشر التحميل
//         setState(() => _isLoadingMore = true);

//         // محاكاة وقت التحميل (نصف ثانية) لإظهار الدائرة
//         Future.delayed(const Duration(milliseconds: 500), () {
//           if (mounted) {
//             setState(() {
//               _visibleCount += 20; // إضافة 20 عنصر جديدة
//               _isLoadingMore = false; // إخفاء اللودر
//             });
//           }
//         });
//       }
//     }
//   }

//   Future<void> _fetchAllTags() async {
//     setState(() => _isLoadingTags = true);
//     try {
//       final tags = await FS.getAllEpcAndQr();
//       if (mounted) {
//         setState(() {
//           _allTags = tags;
//           _isLoadingTags = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) setState(() => _isLoadingTags = false);
//     }
//   }

//   Future<void> _loadLanguage() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
//   }

//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   static String translateCategory(String? category) {
//     switch (category) {
//       case 'bullion':
//         return "سبائك";
//       case 'gem':
//         return "أحجار";
//       case 'gold':
//         return "ذهب";
//       case 'scrap':
//         return "كسر";
//       default:
//         return "غير محدد";
//     }
//   }

//   // ✅ نحسب الإجماليات مرة واحدة ونعمل cache
//   Map<String, dynamic> _getTotals(List<QueryDocumentSnapshot> docs) {
//     final key = '${docs.length}_${identityHashCode(docs)}';
//     if (_cachedTotals != null && _cachedTotalsKey == key) {
//       return _cachedTotals!;
//     }
//     _cachedTotals = _calcTotalsFromDocs(docs);
//     _cachedTotalsKey = key;
//     return _cachedTotals!;
//   }

//   Map<String, dynamic> _calcTotalsFromDocs(List<QueryDocumentSnapshot> docs) {
//     double totalWeight = 0, totalWage = 0, totalCost = 0;
//     int totalCount = docs.length;
//     int carat18Count = 0, carat21Count = 0, carat22Count = 0;
//     double carat18Weight = 0, carat21Weight = 0, carat22Weight = 0;
//     int bullionCount = 0, gemCount = 0, scrapCount = 0;
//     double bullionWeight = 0, scrapWeight = 0;

//     for (var doc in docs) {
//       final data = doc.data() as Map<String, dynamic>;
//       final payload = data['payload'] as Map<String, dynamic>? ?? {};
//       final category = data['category']?.toString();
//       final weight = double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;
//       final wage = double.tryParse(payload['wage']?.toString() ?? '0') ?? 0;
//       final cost = double.tryParse(payload['cost']?.toString() ?? '0') ?? 0;

//       totalWeight += weight;
//       totalWage += wage;
//       totalCost += cost;

//       if (category == 'gold') {
//         final carat = payload['carat']?.toString();
//         if (carat == '18') {
//           carat18Count++;
//           carat18Weight += weight;
//         }
//         if (carat == '21') {
//           carat21Count++;
//           carat21Weight += weight;
//         }
//         if (carat == '22') {
//           carat22Count++;
//           carat22Weight += weight;
//         }
//       } else if (category == 'bullion') {
//         bullionCount++;
//         bullionWeight += weight;
//       } else if (category == 'gem') {
//         gemCount++;
//       } else if (category == 'scrap') {
//         scrapCount++;
//         scrapWeight += weight;
//       }
//     }

//     return {
//       'count': totalCount,
//       'totalWeight': totalWeight,
//       'totalWage': totalWage,
//       'totalCost': totalCost,
//       'carat18Count': carat18Count,
//       'carat21Count': carat21Count,
//       'carat22Count': carat22Count,
//       'carat18': carat18Weight,
//       'carat21': carat21Weight,
//       'carat22': carat22Weight,
//       'bullionCount': bullionCount,
//       'bullionWeight': bullionWeight,
//       'gemCount': gemCount,
//       'scrapCount': scrapCount,
//       'scrapWeight': scrapWeight,
//     };
//   }

//   // ================= المفقود =================
//   void _calculateAndShowMissing() {
//     if (_currentDocs.isEmpty) {
//       _showNoMissingDialog();
//       return;
//     }

//     final missingByDepartment = <String, List<Map<String, dynamic>>>{};

//     for (var doc in _currentDocs) {
//       final item = doc.data() as Map<String, dynamic>;
//       final payload = item['payload'] as Map<String, dynamic>? ?? {};
//       final kind = payload['kind']?.toString();
//       final type = payload['type']?.toString();
//       final category = item['category']?.toString().toLowerCase();

//       String department = 'غير محدد';
//       if (category == 'bullion') {
//         department = 'سبائك';
//       } else if (category == 'gem') {
//         department = 'أحجار';
//       } else if (kind != null && kind.trim().isNotEmpty) {
//         department = kind;
//       } else if (type != null && type.trim().isNotEmpty) {
//         department = type;
//       }

//       missingByDepartment.putIfAbsent(department, () => []);
//       missingByDepartment[department]!.add(item);
//     }

//     _showMissingDialog(missingByDepartment);
//   }

//   void _showNoMissingDialog() {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: const [
//             Icon(Icons.verified, color: Colors.green, size: 60),
//             SizedBox(height: 12),
//             Text("لا يوجد عناصر مفقودة",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             SizedBox(height: 6),
//             Text("تم جرد جميع العناصر بنجاح", textAlign: TextAlign.center),
//           ],
//         ),
//         actions: [
//           TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("حسناً"))
//         ],
//       ),
//     );
//   }

//   void _showMissingDialog(
//       Map<String, List<Map<String, dynamic>>> missingByDept) {
//     final flatList = <Map<String, dynamic>>[];

//     final entries = missingByDept.entries.toList();
//     entries.sort((a, b) {
//       if (a.key == 'غير محدد' && b.key != 'غير محدد') return 1;
//       if (a.key != 'غير محدد' && b.key == 'غير محدد') return -1;
//       return 0;
//     });

//     for (final entry in entries) {
//       flatList.add(
//           {'type': 'header', 'dept': entry.key, 'count': entry.value.length});
//       for (final item in entry.value) {
//         flatList.add({'type': 'item', 'data': item});
//       }
//     }

//     showDialog(
//       context: context,
//       builder: (_) => Directionality(
//         textDirection: ui.TextDirection.rtl,
//         child: Dialog(
//           insetPadding: const EdgeInsets.all(12),
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           child: SizedBox(
//             height: MediaQuery.of(context).size.height * 0.85,
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(14),
//                   decoration: const BoxDecoration(
//                       color: Color(0xFFD4AF37),
//                       borderRadius:
//                           BorderRadius.vertical(top: Radius.circular(16))),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.warning_amber_rounded,
//                           color: Colors.white),
//                       const SizedBox(width: 8),
//                       Expanded(
//                           child: Text(
//                               'العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
//                               style: const TextStyle(
//                                   color: Colors.white,
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16))),
//                       IconButton(
//                           icon: const Icon(Icons.close, color: Colors.white),
//                           onPressed: () => Navigator.pop(context)),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: ListView.builder(
//                     padding: const EdgeInsets.symmetric(vertical: 8),
//                     itemCount: flatList.length,
//                     itemBuilder: (ctx, i) {
//                       final row = flatList[i];
//                       if (row['type'] == 'header') {
//                         return Padding(
//                           padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
//                           child: Row(
//                             children: [
//                               const Icon(Icons.folder,
//                                   color: Colors.red, size: 20),
//                               const SizedBox(width: 6),
//                               Text('${row['dept']} (${row['count']})',
//                                   style: const TextStyle(
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.red)),
//                             ],
//                           ),
//                         );
//                       }
//                       return _buildMissingItemTile(
//                           row['data'] as Map<String, dynamic>);
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildMissingItemTile(Map<String, dynamic> item) {
//     final payload = item['payload'] as Map<String, dynamic>? ?? {};
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
//       elevation: 1,
//       child: ListTile(
//         dense: true,
//         leading: const Icon(Icons.qr_code, color: Color(0xFFD4AF37)),
//         title: Text(item['epcHex']?.toString() ?? '-',
//             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
//         subtitle: Text(
//           [
//             if (payload['carat'] != null) "عيار: ${payload['carat']}",
//             if (payload['weight'] != null) "وزن: ${payload['weight']}",
//             if (payload['type'] != null) "نوع: ${payload['type']}",
//             if (payload['kind'] != null) "صنف: ${payload['kind']}",
//           ].join(' • '),
//           style: const TextStyle(fontSize: 11),
//         ),
//         trailing: IconButton(
//           icon: const Icon(Icons.image, color: Colors.blue, size: 20),
//           onPressed: () => _showItemImages(item['epcHex']?.toString()),
//         ),
//       ),
//     );
//   }

//   Future<void> _showItemImages(String? epcHex) async {
//     if (epcHex == null || epcHex.isEmpty) return;
//     final uid = FirebaseAuth.instance.currentUser!.uid;
//     final storageRef = FirebaseStorage.instance
//         .ref()
//         .child('images')
//         .child('users')
//         .child(uid)
//         .child(epcHex);

//     try {
//       final result = await storageRef.listAll();
//       if (result.items.isEmpty) {
//         if (!mounted) return;
//         ScaffoldMessenger.of(context)
//             .showSnackBar(const SnackBar(content: Text('لا يوجد صور محفوظة')));
//         return;
//       }
//       final urls =
//           await Future.wait(result.items.map((ref) => ref.getDownloadURL()));
//       if (!mounted) return;
//       showDialog(
//         context: context,
//         builder: (_) => Dialog(
//           child: Container(
//             padding: const EdgeInsets.all(8),
//             width: double.maxFinite,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 const Text("صور الشريحة",
//                     style:
//                         TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//                 const SizedBox(height: 8),
//                 SizedBox(
//                     height: 400,
//                     child: ListView.builder(
//                         scrollDirection: Axis.horizontal,
//                         itemCount: urls.length,
//                         itemBuilder: (_, i) => Padding(
//                             padding: const EdgeInsets.all(4),
//                             child: Image.network(urls[i])))),
//                 TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: const Text("إغلاق")),
//               ],
//             ),
//           ),
//         ),
//       );
//     } catch (_) {}
//   }
//   // ================= نهاية المفقود =================

//   Future<void> _printReport() async {
//     if (_currentDocs.isEmpty) return;
//     final arabicFont = pw.Font.ttf(
//         await rootBundle.load("assets/fonts/NotoSansArabic-Regular.ttf"));
//     final arabicFontBold = pw.Font.ttf(
//         await rootBundle.load("assets/fonts/NotoSansArabic-Bold.ttf"));
//     final pdf = pw.Document();
//     final items =
//         _currentDocs.map((e) => e.data() as Map<String, dynamic>).toList();

//     double totalWeight = 0, totalWage = 0, totalCost = 0;
//     int totalCount = 0;
//     int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
//     double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;

//     for (var doc in _currentDocs) {
//       final item = doc.data() as Map<String, dynamic>;
//       final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
//       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
//       final wage = double.tryParse(payload['wage']?.toString() ?? "0") ?? 0;
//       final cost = double.tryParse(payload['cost']?.toString() ?? "0") ?? 0;
//       final carat = payload['carat']?.toString();
//       final category = item['category']?.toString();
//       totalCount++;
//       totalWeight += weight;
//       totalWage += wage;
//       totalCost += cost;
//       if (carat == "18") {
//         count18++;
//         weight18 += weight;
//       }
//       if (carat == "21") {
//         count21++;
//         weight21 += weight;
//       }
//       if (carat == "22") {
//         count22++;
//         weight22 += weight;
//       }
//       if (category == "bullion") {
//         countBullion++;
//         weightBullion += weight;
//       }
//       if (category == "gem") {
//         countGem++;
//       }
//     }

//     pdf.addPage(
//       pw.MultiPage(
//         pageFormat: PdfPageFormat.a4,
//         textDirection: pw.TextDirection.rtl,
//         theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
//         build: (context) => [
//           pw.Text("تقرير المفقودات",
//               style:
//                   pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
//           pw.SizedBox(height: 10),
//           pw.Table(
//             border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
//             columnWidths: const {
//               0: pw.FlexColumnWidth(3.5),
//               1: pw.FlexColumnWidth(1),
//               2: pw.FlexColumnWidth(1.5),
//               3: pw.FlexColumnWidth(1),
//               4: pw.FlexColumnWidth(1),
//               5: pw.FlexColumnWidth(0.8),
//               6: pw.FlexColumnWidth(1.2),
//               7: pw.FlexColumnWidth(1.2),
//               8: pw.FlexColumnWidth(1.5),
//               9: pw.FlexColumnWidth(1.5)
//             },
//             children: [
//               pw.TableRow(
//                 decoration: pw.BoxDecoration(color: PdfColors.grey300),
//                 children: [
//                   "كود",
//                   "قسم",
//                   "تاريخ",
//                   "وزن",
//                   "أجر",
//                   "عيار",
//                   "نوع",
//                   "تكلفة",
//                   "مكونات",
//                   "ملاحظات"
//                 ]
//                     .map((e) => pw.Padding(
//                           padding: const pw.EdgeInsets.all(4),
//                           child: pw.Text(e,
//                               textAlign: pw.TextAlign.center,
//                               style: pw.TextStyle(
//                                   fontSize: 10,
//                                   fontWeight: pw.FontWeight.bold)),
//                         ))
//                     .toList(),
//               ),
//               ...items.map((item) {
//                 final date = (item['lastSeenAt'] as Timestamp?)?.toDate();
//                 final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
//                 final epc = item['epcHex']?.toString() ?? '';
//                 final codeFontSize = epc.length > 28 ? 6.0 : 8.0;
//                 final codeWidget = pw.Row(
//                   mainAxisSize: pw.MainAxisSize.min,
//                   mainAxisAlignment: pw.MainAxisAlignment.center,
//                   children: epc.isEmpty
//                       ? [
//                           pw.Text("—",
//                               style: pw.TextStyle(fontSize: codeFontSize))
//                         ]
//                       : epc.runes
//                           .map((digit) => pw.Text(String.fromCharCode(digit),
//                               style: pw.TextStyle(fontSize: codeFontSize)))
//                           .toList(),
//                 );
//                 return pw.TableRow(
//                   children: [
//                     pw.Padding(
//                         padding: const pw.EdgeInsets.all(2), child: codeWidget),
//                     pw.Text(translateCategory(item['category']),
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(
//                         date != null
//                             ? DateFormat('yyyy/MM/dd').format(date)
//                             : "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(payload['weight']?.toString() ?? "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(payload['wage']?.toString() ?? "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(payload['carat']?.toString() ?? "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(
//                         payload['type']?.toString().isNotEmpty == true
//                             ? payload['type'].toString()
//                             : (payload['kind']?.toString() ?? "—"),
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(payload['cost']?.toString() ?? "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(payload['setComponents']?.toString() ?? "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                     pw.Text(payload['notes']?.toString() ?? "—",
//                         textAlign: pw.TextAlign.center,
//                         style: pw.TextStyle(fontSize: 8)),
//                   ],
//                 );
//               }),
//             ],
//           ),
//           pw.SizedBox(height: 15),
//           pw.Container(
//             padding: const pw.EdgeInsets.all(8),
//             decoration: pw.BoxDecoration(
//                 border: pw.Border.all(color: PdfColors.grey400)),
//             child: pw.Column(
//               crossAxisAlignment: pw.CrossAxisAlignment.start,
//               children: [
//                 pw.Text("إجماليات المفقودات",
//                     style: pw.TextStyle(
//                         fontSize: 12, fontWeight: pw.FontWeight.bold)),
//                 pw.SizedBox(height: 8),
//                 pw.Bullet(
//                     text: "إجمالي عدد الشرائح المفقودة: $totalCount",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text:
//                         "عدد شرائح عيار 18: $count18 (وزن: ${weight18.toStringAsFixed(2)})",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text:
//                         "عدد شرائح عيار 21: $count21 (وزن: ${weight21.toStringAsFixed(2)})",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text:
//                         "عدد شرائح عيار 22: $count22 (وزن: ${weight22.toStringAsFixed(2)})",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text:
//                         "عدد السبائك: $countBullion (وزن: ${weightBullion.toStringAsFixed(2)})",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text: "عدد الأحجار الكريمة: $countGem",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text: "إجمالي الوزن: ${totalWeight.toStringAsFixed(2)}",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text: "إجمالي الأجر: ${totalWage.toStringAsFixed(2)}",
//                     style: pw.TextStyle(fontSize: 8)),
//                 pw.Bullet(
//                     text: "إجمالي التكلفة: ${totalCost.toStringAsFixed(2)}",
//                     style: pw.TextStyle(fontSize: 8)),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//     await Printing.layoutPdf(onLayout: (format) async => pdf.save());
//   }

//   List<QueryDocumentSnapshot> _applyClientFilters(
//       List<QueryDocumentSnapshot> docs) {
//     var filtered = docs;
//     if (_selectedKinds.isNotEmpty) {
//       filtered = filtered.where((doc) {
//         final data = doc.data() as Map<String, dynamic>;
//         final kind = data['payload']?['kind'];
//         return _selectedKinds.contains(kind);
//       }).toList();
//     }
//     if (_selectedTypes.isNotEmpty) {
//       filtered = filtered.where((doc) {
//         final data = doc.data() as Map<String, dynamic>;
//         final type = data['payload']?['type'];
//         return _selectedTypes.contains(type);
//       }).toList();
//     }
//     if (_searchQuery.isNotEmpty) {
//       final q = _searchQuery.toUpperCase();
//       filtered = filtered.where((doc) {
//         final data = doc.data() as Map<String, dynamic>;
//         final epc = data['epcHex']?.toString().toUpperCase() ?? '';
//         final qr = data['payload']?['qrCode']?.toString().toUpperCase() ?? '';
//         return epc.contains(q) || qr.contains(q);
//       }).toList();
//     }
//     return filtered;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     Query q = FS.invCol().orderBy('lastSeenAt', descending: true);
//     if (_selectedRange != null) {
//       final startDate = DateTime(_selectedRange!.start.year,
//           _selectedRange!.start.month, _selectedRange!.start.day);
//       final endDate = DateTime(_selectedRange!.end.year,
//           _selectedRange!.end.month, _selectedRange!.end.day, 23, 59, 59);
//       q = q
//           .where('lastSeenAt', isGreaterThanOrEqualTo: startDate)
//           .where('lastSeenAt', isLessThanOrEqualTo: endDate);
//     }
//     if (_selectedCategories.isNotEmpty) {
//       q = q.where('category', whereIn: _selectedCategories.toList());
//     }

//     return Scaffold(
//       backgroundColor: Colors.grey[50],
//       appBar: AppBar(
//         title:
//             Text(_t("تقارير الجرد (المفقودات)", "Inventory Reports (Missing)")),
//         backgroundColor: const Color(0xFFD4AF37),
//         elevation: 2,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: const Color(0xFFD4AF37),
//         onPressed: _currentDocs.isEmpty ? null : _printReport,
//         child: const Icon(Icons.print, color: Colors.white),
//       ),
//       body: Column(
//         children: [
//           _HeaderWithRangePicker(
//             title: '',
//             onPick: () async {
//               final picked = await showDateRangePicker(
//                 context: context,
//                 firstDate: DateTime(2020),
//                 lastDate: DateTime.now(),
//                 initialDateRange: _selectedRange,
//               );
//               if (picked != null) {
//                 setState(() {
//                   _selectedRange = picked;
//                   _visibleCount = 20; // إعادة ضبط السكرول
//                   _isLoadingMore = false;
//                 });
//               }
//             },
//             range: _selectedRange,
//             gradientColors: const [Colors.blue, Color(0xFF64B5F6)],
//             icon: Icons.inventory_2_rounded,
//           ),
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: q.snapshots(),
//               builder: (ctx, snap) {
//                 if (!snap.hasData) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 final docs = snap.data!.docs;

//                 // ✅ المفقود = ما في الداتابيز، المجرود = الإجمالي - المفقود
//                 final missingCount = docs.length;
//                 final scannedCount = _isLoadingTags
//                     ? 0
//                     : (_allTags.length - missingCount)
//                         .clamp(0, _allTags.length);

//                 if (docs.isEmpty && _allTags.isEmpty) {
//                   return _buildEmptyState(
//                     icon: Icons.inventory_2_outlined,
//                     title: _t('لا توجد عمليات جرد', 'No inventory actions'),
//                     subtitle: _t('ابدأ بعملية جرد جديدة',
//                         'Start a new inventory action'),
//                   );
//                 }

//                 final filteredDocs = _applyClientFilters(docs);
//                 final totals = _getTotals(filteredDocs);

//                 final allCategories = docs
//                     .map((e) => (e.data() as Map<String, dynamic>)['category'])
//                     .whereType<String>()
//                     .toSet()
//                     .toList();
//                 final allKinds = docs
//                     .map((e) =>
//                         (e.data() as Map<String, dynamic>)['payload']?['kind'])
//                     .whereType<String>()
//                     .toSet()
//                     .toList();
//                 final allTypes = docs
//                     .map((e) =>
//                         (e.data() as Map<String, dynamic>)['payload']?['type'])
//                     .whereType<String>()
//                     .toSet()
//                     .toList();

//                 // ✅ تحديث المتغيرات لتعمل مع السكرول
//                 _totalFilteredCount = filteredDocs.length;

//                 if (!identical(_currentDocs, filteredDocs)) {
//                   WidgetsBinding.instance.addPostFrameCallback((_) {
//                     if (mounted) setState(() => _currentDocs = filteredDocs);
//                   });
//                 }

//                 // ✅ تحديد العناصر التي سيتم عرضها بناءً على السكرول
//                 final displayDocs = filteredDocs.take(_visibleCount).toList();

//                 return ListView.builder(
//                   controller: _scrollController, // ✅ ربط السكرول
//                   padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
//                   // ✅ إضافة 1 لو اللودر شغال عشان يظهر تحت آخر عنصر
//                   itemCount: displayDocs.length + 1 + (_isLoadingMore ? 1 : 0),
//                   itemBuilder: (ctx, i) {
//                     if (i == 0) {
//                       return _buildHeaderSection(allCategories, allKinds,
//                           allTypes, totals, scannedCount, missingCount);
//                     }
//                     // ✅ لو وصلنا لآخر عنصر واللودر شغال، نعرض الدائرة
//                     if (i == displayDocs.length + 1) {
//                       return const Padding(
//                         padding: EdgeInsets.symmetric(vertical: 20),
//                         child: Center(
//                           child: SizedBox(
//                             width: 30,
//                             height: 30,
//                             child: CircularProgressIndicator(
//                               color: Color(0xFFD4AF37),
//                               strokeWidth: 3,
//                             ),
//                           ),
//                         ),
//                       );
//                     }

//                     final doc = displayDocs[i - 1];
//                     final data = doc.data() as Map<String, dynamic>;
//                     return RepaintBoundary(
//                       child: _buildItemCard(
//                         context: context,
//                         epcHex: data['epcHex'] ?? '',
//                         category: data['category'] as String?,
//                         createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
//                         payload: data['payload'] as Map<String, dynamic>?,
//                         payment: data['payment'] as Map<String, dynamic>?,
//                         theme: theme,
//                         showPrice: false,
//                         lang: _lang,
//                       ),
//                     );
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeaderSection(
//       List<String> allCategories,
//       List<String> allKinds,
//       List<String> allTypes,
//       Map<String, dynamic> totals,
//       int scannedCount,
//       int missingCount) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(
//               flex: 2,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.green.withOpacity(0.3)),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.inventory_2,
//                         color: Colors.green, size: 22),
//                     const SizedBox(width: 8),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(_t('تم جردها', 'Scanned'),
//                             style: const TextStyle(
//                                 color: Colors.green,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.bold)),
//                         Text('$scannedCount',
//                             style: const TextStyle(
//                                 color: Colors.green,
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Expanded(
//               flex: 2,
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: Colors.red.withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: Colors.red.withOpacity(0.3)),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.warning_amber_rounded,
//                         color: Colors.red, size: 22),
//                     const SizedBox(width: 8),
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(_t('مفقود', 'Missing'),
//                             style: const TextStyle(
//                                 color: Colors.red,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.bold)),
//                         Text('$missingCount',
//                             style: const TextStyle(
//                                 color: Colors.red,
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold)),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             // Expanded(
//             //   flex: 3,
//             //   child: ElevatedButton.icon(
//             //     style: ElevatedButton.styleFrom(
//             //       backgroundColor: Colors.red,
//             //       minimumSize: const Size.fromHeight(50),
//             //       shape: RoundedRectangleBorder(
//             //           borderRadius: BorderRadius.circular(12)),
//             //     ),
//             //     icon: _isLoadingTags
//             //         ? const SizedBox(
//             //             width: 16,
//             //             height: 16,
//             //             child: CircularProgressIndicator(
//             //                 color: Colors.white, strokeWidth: 2))
//             //         : const Icon(Icons.assignment_late,
//             //             color: Colors.white, size: 20),
//             //     label: Text(
//             //       _t("عرض المفقود", "Show Missing"),
//             //       style: const TextStyle(
//             //           color: Colors.white,
//             //           fontWeight: FontWeight.bold,
//             //           fontSize: 13),
//             //     ),
//             //     onPressed: _isLoadingTags ? null : _calculateAndShowMissing,
//             //   ),
//             // ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         TextField(
//           controller: _searchCtrl,
//           onChanged: (v) {
//             setState(() {
//               _searchQuery = v.trim();
//               _visibleCount = 20;
//               _isLoadingMore = false;
//             });
//           },
//           decoration: InputDecoration(
//             hintText: _t('بحث برقم الشريحة...', 'Search EPC...'),
//             prefixIcon: const Icon(Icons.search, size: 20),
//             suffixIcon: _searchQuery.isNotEmpty
//                 ? IconButton(
//                     icon: const Icon(Icons.clear, size: 18),
//                     onPressed: () {
//                       _searchCtrl.clear();
//                       setState(() {
//                         _searchQuery = '';
//                         _visibleCount = 20;
//                         _isLoadingMore = false;
//                       });
//                     })
//                 : null,
//             filled: true,
//             fillColor: Colors.white,
//             border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none),
//             contentPadding:
//                 const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//             isDense: true,
//           ),
//         ),
//         const SizedBox(height: 10),
//         if (allCategories.isNotEmpty) ...[
//           Text(_t('اختر القسم', 'Select Category'),
//               style:
//                   const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 6),
//           Wrap(
//             spacing: 8,
//             runSpacing: 4,
//             children: allCategories.map((cat) {
//               final selected = _selectedCategories.contains(cat);
//               return FilterChip(
//                 label: Text(translateCategory(cat)),
//                 selected: selected,
//                 selectedColor: const Color(0xFFD4AF37).withOpacity(0.25),
//                 checkmarkColor: const Color(0xFFD4AF37),
//                 onSelected: (val) {
//                   setState(() {
//                     if (val) {
//                       _selectedCategories.add(cat);
//                     } else {
//                       _selectedCategories.remove(cat);
//                     }
//                     _selectedKinds.clear();
//                     _selectedTypes.clear();
//                     _visibleCount = 20;
//                     _isLoadingMore = false;
//                   });
//                 },
//               );
//             }).toList(),
//           ),
//           const SizedBox(height: 8),
//         ],
//         if (_selectedCategories.isNotEmpty &&
//             (allKinds.isNotEmpty || allTypes.isNotEmpty)) ...[
//           InkWell(
//             onTap: () => setState(() => _isTypeExpanded = !_isTypeExpanded),
//             child: Padding(
//               padding: const EdgeInsets.symmetric(vertical: 4),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(_t('اختر النوع', 'Select Type'),
//                       style: const TextStyle(
//                           fontSize: 15, fontWeight: FontWeight.bold)),
//                   Icon(_isTypeExpanded
//                       ? Icons.keyboard_arrow_up
//                       : Icons.keyboard_arrow_down),
//                 ],
//               ),
//             ),
//           ),
//           AnimatedCrossFade(
//             duration: const Duration(milliseconds: 200),
//             crossFadeState: _isTypeExpanded
//                 ? CrossFadeState.showFirst
//                 : CrossFadeState.showSecond,
//             firstChild: Wrap(
//               spacing: 8,
//               runSpacing: 4,
//               children: [
//                 ...allKinds.map((kind) {
//                   final selected = _selectedKinds.contains(kind);
//                   return FilterChip(
//                       label: Text(kind),
//                       selected: selected,
//                       onSelected: (val) => setState(() {
//                             val
//                                 ? _selectedKinds.add(kind)
//                                 : _selectedKinds.remove(kind);
//                             _visibleCount = 20;
//                             _isLoadingMore = false;
//                           }));
//                 }),
//                 ...allTypes.map((type) {
//                   final selected = _selectedTypes.contains(type);
//                   return FilterChip(
//                       label: Text(type),
//                       selected: selected,
//                       onSelected: (val) => setState(() {
//                             val
//                                 ? _selectedTypes.add(type)
//                                 : _selectedTypes.remove(type);
//                             _visibleCount = 20;
//                             _isLoadingMore = false;
//                           }));
//                 }),
//               ],
//             ),
//             secondChild: const SizedBox(),
//           ),
//           const SizedBox(height: 12),
//         ],
//         _buildBarChart(totals, lang: _lang),
//         const SizedBox(height: 12),
//         _TotalsCard(totals: totals, lang: _lang),
//         const SizedBox(height: 8),
//         Row(
//           children: [
//             const Icon(Icons.list_alt, color: Color(0xFFD4AF37)),
//             const SizedBox(width: 8),
//             Text(
//                 _t('العناصر المفقودة (${_currentDocs.length})',
//                     'Missing Items (${_currentDocs.length})'),
//                 style:
//                     const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
//           ],
//         ),
//         const SizedBox(height: 8),
//       ],
//     );
//   }

//   // ✅ بناء الرسم البياني
//   Widget _buildBarChart(Map<String, dynamic> totals,
//       {bool showPrice = false, String lang = 'ar'}) {
//     String t(String ar, String en) => lang == 'ar' ? ar : en;
//     final colorMap = <String, Color>{
//       t('عيار 18', 'Carat 18'): Colors.green,
//       t('عيار 21', 'Carat 21'): Colors.blue,
//       t('عيار 22', 'Carat 22'): Colors.orange,
//       t('سبائك', 'Bullion'): Colors.brown,
//       t('أحجار', 'Gems'): Colors.purple
//     };
//     final allLabels = lang == 'ar'
//         ? ['عيار 18', 'عيار 21', 'عيار 22', 'سبائك', 'أحجار']
//         : ['Carat 18', 'Carat 21', 'Carat 22', 'Bullion', 'Gems'];
//     final counts = <double>[];
//     final weights = <double>[];

//     for (final label in allLabels) {
//       switch (label) {
//         case 'عيار 18':
//         case 'Carat 18':
//           counts.add((totals['carat18Count'] ?? 0).toDouble());
//           weights.add((totals['carat18'] ?? 0.0) as double);
//           break;
//         case 'عيار 21':
//         case 'Carat 21':
//           counts.add((totals['carat21Count'] ?? 0).toDouble());
//           weights.add((totals['carat21'] ?? 0.0) as double);
//           break;
//         case 'عيار 22':
//         case 'Carat 22':
//           counts.add((totals['carat22Count'] ?? 0).toDouble());
//           weights.add((totals['carat22'] ?? 0.0) as double);
//           break;
//         case 'سبائك':
//         case 'Bullion':
//           counts.add((totals['bullionCount'] ?? 0).toDouble());
//           weights.add((totals['bullionWeight'] ?? 0.0) as double);
//           break;
//         case 'أحجار':
//         case 'Gems':
//           counts.add((totals['gemCount'] ?? 0).toDouble());
//           weights.add(0.0);
//           break;
//       }
//     }

//     double maxY = 10;
//     for (var c in counts) {
//       if (c > maxY) maxY = c;
//     }
//     maxY *= 1.2;

//     return Container(
//       height: 250,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 6,
//               offset: const Offset(0, 3))
//         ],
//       ),
//       child: BarChart(
//         BarChartData(
//           alignment: BarChartAlignment.spaceAround,
//           maxY: maxY,
//           barTouchData: BarTouchData(
//             touchTooltipData: BarTouchTooltipData(
//               getTooltipItem: (group, groupIndex, rod, rodIndex) {
//                 final label = allLabels[group.x.toInt()];
//                 return BarTooltipItem(
//                   '$label\n${rod.toY.toInt()}',
//                   const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 12),
//                 );
//               },
//             ),
//           ),
//           titlesData: FlTitlesData(
//             show: true,
//             bottomTitles: AxisTitles(
//               sideTitles: SideTitles(
//                 showTitles: true,
//                 getTitlesWidget: (value, meta) {
//                   if (value.toInt() >= 0 && value.toInt() < allLabels.length) {
//                     return Padding(
//                       padding: const EdgeInsets.only(top: 8.0),
//                       child: Text(
//                         allLabels[value.toInt()],
//                         style: const TextStyle(
//                             fontSize: 10, fontWeight: FontWeight.bold),
//                       ),
//                     );
//                   }
//                   return const SizedBox();
//                 },
//               ),
//             ),
//             leftTitles:
//                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//             topTitles:
//                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//             rightTitles:
//                 const AxisTitles(sideTitles: SideTitles(showTitles: false)),
//           ),
//           gridData: const FlGridData(show: false),
//           borderData: FlBorderData(show: false),
//           barGroups: List.generate(allLabels.length, (i) {
//             final color = colorMap[allLabels[i]] ?? Colors.grey;
//             return BarChartGroupData(
//               x: i,
//               barRods: [
//                 BarChartRodData(
//                   toY: counts[i],
//                   color: color,
//                   width: 22,
//                   borderRadius: BorderRadius.circular(6),
//                 ),
//               ],
//             );
//           }),
//         ),
//       ),
//     );
//   }

//   // ✅ بناء كارت الإجماليات
//   Widget _buildEmptyState(
//       {required IconData icon,
//       required String title,
//       required String subtitle}) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(icon, size: 80, color: Colors.grey.shade400),
//           const SizedBox(height: 16),
//           Text(title,
//               style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.grey.shade600)),
//           const SizedBox(height: 8),
//           Text(subtitle,
//               style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
//         ],
//       ),
//     );
//   }

//   // ✅ بناء كارت العنصر
//   Widget _buildItemCard({
//     required BuildContext context,
//     required String epcHex,
//     required String? category,
//     required DateTime? createdAt,
//     required Map<String, dynamic>? payload,
//     required Map<String, dynamic>? payment,
//     required ThemeData theme,
//     required bool showPrice,
//     required String lang,
//   }) {
//     String t(String ar, String en) => lang == 'ar' ? ar : en;
//     final cat = category ?? 'غير محدد';
//     final catName = translateCategory(cat);

//     IconData catIcon = Icons.help_outline;
//     Color catColor = Colors.grey;
//     switch (cat) {
//       case 'gold':
//         catIcon = Icons.workspace_premium;
//         catColor = const Color(0xFFD4AF37);
//         break;
//       case 'bullion':
//         catIcon = Icons.account_balance;
//         catColor = const Color(0xFFD4AF37);
//         break;
//       case 'gem':
//         catIcon = Icons.diamond;
//         catColor = Colors.purple;
//         break;
//       case 'scrap':
//         catIcon = Icons.recycling;
//         catColor = Colors.orange;
//         break;
//     }

//     return Container(
//       margin: const EdgeInsets.only(bottom: 10),
//       decoration: BoxDecoration(
//           color: Colors.black,
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: catColor.withOpacity(0.3))),
//       child: Theme(
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           iconColor: catColor,
//           collapsedIconColor: catColor,
//           leading: Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//                 color: catColor.withOpacity(0.15),
//                 borderRadius: BorderRadius.circular(8)),
//             child: Icon(catIcon, color: catColor, size: 20),
//           ),
//           title: Text(
//             epcHex.isNotEmpty ? epcHex : 'بدون شريحة',
//             style: const TextStyle(
//                 color: Colors.white,
//                 fontFamily: 'monospace',
//                 fontWeight: FontWeight.w600,
//                 fontSize: 14),
//           ),
//           subtitle: Padding(
//             padding: const EdgeInsets.only(top: 4),
//             child: Row(
//               children: [
//                 Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                   decoration: BoxDecoration(
//                       color: catColor.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(6)),
//                   child: Text(catName,
//                       style: TextStyle(
//                           color: catColor,
//                           fontSize: 10,
//                           fontWeight: FontWeight.bold)),
//                 ),
//                 const SizedBox(width: 8),
//                 if (createdAt != null)
//                   Text(DateFormat('yyyy/MM/dd - hh:mm a').format(createdAt),
//                       style:
//                           const TextStyle(color: Colors.white70, fontSize: 11)),
//               ],
//             ),
//           ),
//           children: [
//             Container(
//               padding: const EdgeInsets.all(14),
//               decoration: const BoxDecoration(
//                   color: Colors.black,
//                   borderRadius:
//                       BorderRadius.vertical(bottom: Radius.circular(12))),
//               child: Row(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Expanded(
//                     flex: 2,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         if (payload?['carat'] != null)
//                           _row(Icons.grade, 'العيار', '${payload!['carat']}',
//                               catColor),
//                         if (payload?['weight'] != null)
//                           _row(Icons.scale, 'الوزن', '${payload!['weight']} جم',
//                               catColor),
//                         if (payload?['wage'] != null)
//                           _row(Icons.attach_money, 'المصنعية',
//                               '${payload!['wage']}', catColor),
//                         if (payload?['cost'] != null)
//                           _row(Icons.payments, 'التكلفة', '${payload!['cost']}',
//                               catColor),
//                         if (payload?['type'] != null)
//                           _row(Icons.diamond, 'النوع', '${payload!['type']}',
//                               catColor),
//                         if (payload?['kind'] != null)
//                           _row(Icons.category, 'الصنف', '${payload!['kind']}',
//                               catColor),
//                         if (payload?['qrCode'] != null)
//                           _row(Icons.qr_code, 'الباركود',
//                               '${payload!['qrCode']}', catColor),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     flex: 1,
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         if (payload?['qrCode'] != null)
//                           Center(
//                             child: (payload!['showQr'] == true)
//                                 ? QrImageView(
//                                     data: payload['qrCode'],
//                                     version: QrVersions.auto,
//                                     size: 70.0,
//                                     backgroundColor: Colors.white)
//                                 : Container(
//                                     color: Colors.white,
//                                     padding: const EdgeInsets.all(3),
//                                     child: BarcodeWidget(
//                                         barcode: Barcode.code128(),
//                                         data: payload['qrCode'],
//                                         width: 80,
//                                         height: 30)),
//                           ),
//                         const SizedBox(height: 8),
//                         GestureDetector(
//                           onTap: () => _showItemImages(epcHex),
//                           child: Column(
//                             children: [
//                               Container(
//                                   padding: const EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                       color: Colors.grey.withOpacity(0.2),
//                                       shape: BoxShape.circle),
//                                   child: const Icon(Icons.image,
//                                       color: Colors.white, size: 20)),
//                               const SizedBox(height: 4),
//                               const Text('الصور',
//                                   style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.bold)),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _row(IconData icon, String label, String value, Color color) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 3),
//       child: Row(
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 6),
//           Text('$label: ',
//               style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 12,
//                   color: Colors.white70)),
//           Expanded(
//               child: Text(value,
//                   style: const TextStyle(
//                       fontSize: 13,
//                       color: Colors.white,
//                       fontWeight: FontWeight.w600))),
//         ],
//       ),
//     );
//   }
// }

// // ============ Widgets المساعدة (خارج الكلاس) ============

// class _HeaderWithRangePicker extends StatelessWidget {
//   final String title;
//   final VoidCallback onPick;
//   final DateTimeRange? range;
//   final List<Color> gradientColors;
//   final IconData icon;

//   const _HeaderWithRangePicker({
//     required this.title,
//     required this.onPick,
//     required this.range,
//     required this.gradientColors,
//     required this.icon,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: onPick,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: gradientColors,
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius:
//               const BorderRadius.vertical(bottom: Radius.circular(16)),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: Colors.white),
//             const SizedBox(width: 10),
//             Expanded(
//               child: Text(
//                 range != null
//                     ? '${DateFormat('yyyy/MM/dd').format(range!.start)} - ${DateFormat('yyyy/MM/dd').format(range!.end)}'
//                     : 'اختر التاريخ',
//                 style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14),
//               ),
//             ),
//             const Icon(Icons.date_range, color: Colors.white),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _TotalsCard extends StatelessWidget {
//   final Map<String, dynamic> totals;
//   final String lang;

//   const _TotalsCard({required this.totals, required this.lang});

//   String t(String ar, String en) => lang == 'ar' ? ar : en;

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       color: Colors.black,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Theme(
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           iconColor: const Color(0xFFD4AF37),
//           collapsedIconColor: const Color(0xFFD4AF37),
//           tilePadding: const EdgeInsets.symmetric(horizontal: 16),
//           title: Row(
//             children: [
//               const Icon(Icons.analytics, color: Color(0xFFD4AF37)),
//               const SizedBox(width: 8),
//               Text(
//                 t('📊 إحصائيات المفقودات', '📊 Missing Stats'),
//                 style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16),
//               ),
//             ],
//           ),
//           children: [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFD4AF37).withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Column(
//                       children: [
//                         _buildDetailRow(
//                             Icons.format_list_numbered,
//                             t('إجمالي المفقود', 'Total Missing'),
//                             totals['count'].toString()),
//                         _buildDetailRow(
//                             Icons.scale,
//                             t('إجمالي الوزن', 'Total Weight'),
//                             '${totals['totalWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'),
//                         _buildDetailRow(
//                             Icons.attach_money,
//                             t('إجمالي الأجر', 'Total Wage'),
//                             totals['totalWage'].toStringAsFixed(2)),
//                         _buildDetailRow(
//                             Icons.attach_money,
//                             t('إجمالي التكلفة', 'Total Cost'),
//                             totals['totalCost'].toStringAsFixed(2)),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   _buildDeptBreakdown('⭐ عيار 18', [
//                     [t('عدد', 'Count'), totals['carat18Count'].toString()],
//                     [
//                       t('وزن', 'Weight'),
//                       '${totals['carat18'].toStringAsFixed(2)} ${t('جم', 'g')}'
//                     ],
//                   ]),
//                   _buildDeptBreakdown('⭐ عيار 21', [
//                     [t('عدد', 'Count'), totals['carat21Count'].toString()],
//                     [
//                       t('وزن', 'Weight'),
//                       '${totals['carat21'].toStringAsFixed(2)} ${t('جم', 'g')}'
//                     ],
//                   ]),
//                   _buildDeptBreakdown('⭐ عيار 22', [
//                     [t('عدد', 'Count'), totals['carat22Count'].toString()],
//                     [
//                       t('وزن', 'Weight'),
//                       '${totals['carat22'].toStringAsFixed(2)} ${t('جم', 'g')}'
//                     ],
//                   ]),
//                   _buildDeptBreakdown('🏅 سبائك', [
//                     [t('عدد', 'Count'), totals['bullionCount'].toString()],
//                     [
//                       t('وزن', 'Weight'),
//                       '${totals['bullionWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'
//                     ],
//                   ]),
//                   _buildDeptBreakdown('💎 أحجار', [
//                     [t('عدد', 'Count'), totals['gemCount'].toString()],
//                   ]),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildDetailRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 3),
//       child: Row(
//         children: [
//           Icon(icon, size: 15, color: const Color(0xFFD4AF37)),
//           const SizedBox(width: 8),
//           Text('$label: ',
//               style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 14,
//                   color: Colors.white)),
//           Expanded(
//             child: Text(value,
//                 style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14,
//                     color: Colors.white)),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDeptBreakdown(String title, List<List<String>> rows) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 8),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(title,
//               style: const TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 14)),
//           const SizedBox(height: 4),
//           ...rows.map((r) => _buildDetailRow(Icons.circle, r[0], r[1])),
//           const Divider(color: Colors.white24, height: 16),
//         ],
//       ),
//     );
//   }
// }
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../services/firestore_service.dart';

class GardPage extends StatefulWidget {
  const GardPage({super.key});

  @override
  State<GardPage> createState() => _GardPageState();
}

class _GardPageState extends State<GardPage> {
  DateTimeRange? _selectedRange;
  final Set<String> _selectedCategories = {};
  final Set<String> _selectedKinds = {};
  final Set<String> _selectedTypes = {};
  bool _isTypeExpanded = false;

  String _lang = 'ar';
  String _t(String ar, String en) => _lang == 'ar' ? ar : en;
  List<QueryDocumentSnapshot> _currentDocs = [];

  // ✅ كاش
  Map<String, dynamic>? _cachedTotals;
  String _cachedTotalsKey = '';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  // ✅ بيانات المفقود
  List<Map<String, dynamic>> _allTags = [];
  bool _isLoadingTags = false;

  // ✅ متغيرات التحميل التدريجي (20 عنصر)
  int _visibleCount = 20;
  bool _isLoadingMore = false;
  int _totalFilteredCount = 0;
  final ScrollController _scrollController = ScrollController();

  // ✅ كاش روابط الصور (static عشان يفضل شغال حتى لو خرجت ودخلت الصفحة تاني)
  static final Map<String, List<String>> _imagesCache = {};

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _fetchAllTags(); // جلب كل الشرائح للحساب
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    _selectedRange = DateTimeRange(start: startOfDay, end: endOfDay);

    _scrollController.addListener(_scrollListener);
  }

  // ✅ دالة مراقبة السكرول لتحميل 20 عنصر إضافية
  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 100) {
      if (!_isLoadingMore && _visibleCount < _totalFilteredCount) {
        // إظهار مؤشر التحميل
        setState(() => _isLoadingMore = true);

        // محاكاة وقت التحميل (نصف ثانية) لإظهار الدائرة
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _visibleCount += 20; // إضافة 20 عنصر جديدة
              _isLoadingMore = false; // إخفاء اللودر
            });
          }
        });
      }
    }
  }

  Future<void> _fetchAllTags() async {
    setState(() => _isLoadingTags = true);
    try {
      final tags = await FS.getAllEpcAndQr();
      if (mounted) {
        setState(() {
          _allTags = tags;
          _isLoadingTags = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingTags = false);
    }
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  static String translateCategory(String? category) {
    switch (category) {
      case 'bullion':
        return "سبائك";
      case 'gem':
        return "أحجار";
      case 'gold':
        return "ذهب";
      case 'scrap':
        return "كسر";
      default:
        return "غير محدد";
    }
  }

  // ✅ نحسب الإجماليات مرة واحدة ونعمل cache
  Map<String, dynamic> _getTotals(List<QueryDocumentSnapshot> docs) {
    final key = '${docs.length}_${identityHashCode(docs)}';
    if (_cachedTotals != null && _cachedTotalsKey == key) {
      return _cachedTotals!;
    }
    _cachedTotals = _calcTotalsFromDocs(docs);
    _cachedTotalsKey = key;
    return _cachedTotals!;
  }

  Map<String, dynamic> _calcTotalsFromDocs(List<QueryDocumentSnapshot> docs) {
    double totalWeight = 0, totalWage = 0, totalCost = 0;
    int totalCount = docs.length;
    int carat18Count = 0, carat21Count = 0, carat22Count = 0;
    double carat18Weight = 0, carat21Weight = 0, carat22Weight = 0;
    int bullionCount = 0, gemCount = 0, scrapCount = 0;
    double bullionWeight = 0, scrapWeight = 0;

    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final payload = data['payload'] as Map<String, dynamic>? ?? {};
      final category = data['category']?.toString();
      final weight = double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;
      final wage = double.tryParse(payload['wage']?.toString() ?? '0') ?? 0;
      final cost = double.tryParse(payload['cost']?.toString() ?? '0') ?? 0;

      totalWeight += weight;
      totalWage += wage;
      totalCost += cost;

      if (category == 'gold') {
        final carat = payload['carat']?.toString();
        if (carat == '18') {
          carat18Count++;
          carat18Weight += weight;
        }
        if (carat == '21') {
          carat21Count++;
          carat21Weight += weight;
        }
        if (carat == '22') {
          carat22Count++;
          carat22Weight += weight;
        }
      } else if (category == 'bullion') {
        bullionCount++;
        bullionWeight += weight;
      } else if (category == 'gem') {
        gemCount++;
      } else if (category == 'scrap') {
        scrapCount++;
        scrapWeight += weight;
      }
    }

    return {
      'count': totalCount,
      'totalWeight': totalWeight,
      'totalWage': totalWage,
      'totalCost': totalCost,
      'carat18Count': carat18Count,
      'carat21Count': carat21Count,
      'carat22Count': carat22Count,
      'carat18': carat18Weight,
      'carat21': carat21Weight,
      'carat22': carat22Weight,
      'bullionCount': bullionCount,
      'bullionWeight': bullionWeight,
      'gemCount': gemCount,
      'scrapCount': scrapCount,
      'scrapWeight': scrapWeight,
    };
  }

  // ================= المفقود =================
  void _calculateAndShowMissing() {
    if (_currentDocs.isEmpty) {
      _showNoMissingDialog();
      return;
    }

    final missingByDepartment = <String, List<Map<String, dynamic>>>{};

    for (var doc in _currentDocs) {
      final item = doc.data() as Map<String, dynamic>;
      final payload = item['payload'] as Map<String, dynamic>? ?? {};
      final kind = payload['kind']?.toString();
      final type = payload['type']?.toString();
      final category = item['category']?.toString().toLowerCase();

      String department = 'غير محدد';
      if (category == 'bullion') {
        department = 'سبائك';
      } else if (category == 'gem') {
        department = 'أحجار';
      } else if (kind != null && kind.trim().isNotEmpty) {
        department = kind;
      } else if (type != null && type.trim().isNotEmpty) {
        department = type;
      }

      missingByDepartment.putIfAbsent(department, () => []);
      missingByDepartment[department]!.add(item);
    }

    _showMissingDialog(missingByDepartment);
  }

  void _showNoMissingDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.verified, color: Colors.green, size: 60),
            SizedBox(height: 12),
            Text("لا يوجد عناصر مفقودة",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text("تم جرد جميع العناصر بنجاح", textAlign: TextAlign.center),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("حسناً"))
        ],
      ),
    );
  }

  void _showMissingDialog(
      Map<String, List<Map<String, dynamic>>> missingByDept) {
    final flatList = <Map<String, dynamic>>[];

    final entries = missingByDept.entries.toList();
    entries.sort((a, b) {
      if (a.key == 'غير محدد' && b.key != 'غير محدد') return 1;
      if (a.key != 'غير محدد' && b.key == 'غير محدد') return -1;
      return 0;
    });

    for (final entry in entries) {
      flatList.add(
          {'type': 'header', 'dept': entry.key, 'count': entry.value.length});
      for (final item in entry.value) {
        flatList.add({'type': 'item', 'data': item});
      }
    }

    showDialog(
      context: context,
      builder: (_) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: Dialog(
          insetPadding: const EdgeInsets.all(12),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.85,
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                      color: Color(0xFFD4AF37),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16))),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(
                              'العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16))),
                      IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context)),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: flatList.length,
                    itemBuilder: (ctx, i) {
                      final row = flatList[i];
                      if (row['type'] == 'header') {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                          child: Row(
                            children: [
                              const Icon(Icons.folder,
                                  color: Colors.red, size: 20),
                              const SizedBox(width: 6),
                              Text('${row['dept']} (${row['count']})',
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.red)),
                            ],
                          ),
                        );
                      }
                      return _buildMissingItemTile(
                          row['data'] as Map<String, dynamic>);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMissingItemTile(Map<String, dynamic> item) {
    final payload = item['payload'] as Map<String, dynamic>? ?? {};
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      elevation: 1,
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.qr_code, color: Color(0xFFD4AF37)),
        title: Text(item['epcHex']?.toString() ?? '-',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        subtitle: Text(
          [
            if (payload['carat'] != null) "عيار: ${payload['carat']}",
            if (payload['weight'] != null) "وزن: ${payload['weight']}",
            if (payload['type'] != null) "نوع: ${payload['type']}",
            if (payload['kind'] != null) "صنف: ${payload['kind']}",
          ].join(' • '),
          style: const TextStyle(fontSize: 11),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.image, color: Colors.blue, size: 20),
          onPressed: () => _showItemImages(item['epcHex']?.toString()),
        ),
      ),
    );
  }

  // ✅ تحميل روابط الصور مع كاش (لو الشريحة اتفتحت قبل كده تفتح فوراً)
  Future<List<String>> _loadImageUrls(String epcHex) async {
    final cached = _imagesCache[epcHex];
    if (cached != null) return cached;

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final ref = FirebaseStorage.instance
        .ref()
        .child('images')
        .child('users')
        .child(uid)
        .child(epcHex);

    final result = await ref.listAll();
    final urls = await Future.wait(result.items.map((r) => r.getDownloadURL()));
    _imagesCache[epcHex] = urls;
    return urls;
  }

  // ✅ الـ Dialog بيفتح فوراً، والتحميل بيحصل جواه مع لودر
  Future<void> _showItemImages(String? epcHex) async {
    if (epcHex == null || epcHex.isEmpty) return;

    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Container(
          padding: const EdgeInsets.all(8),
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("صور الشريحة",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              SizedBox(
                height: 400,
                child: FutureBuilder<List<String>>(
                  future: _loadImageUrls(epcHex),
                  builder: (ctx, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFFD4AF37)));
                    }
                    if (snap.hasError) {
                      return const Center(child: Text("فشل تحميل الصور"));
                    }
                    final urls = snap.data ?? [];
                    if (urls.isEmpty) {
                      return const Center(child: Text("لا يوجد صور محفوظة"));
                    }
                    return ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: urls.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.all(4),
                        child: Image.network(
                          urls[i],
                          // ✅ تصغير الصورة في الذاكرة بدل فك الحجم الكامل
                          cacheWidth: 800,
                          loadingBuilder: (c, child, progress) {
                            if (progress == null) return child;
                            return SizedBox(
                              width: 300,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: const Color(0xFFD4AF37),
                                  value: progress.expectedTotalBytes != null
                                      ? progress.cumulativeBytesLoaded /
                                          progress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => const SizedBox(
                              width: 250,
                              child: Icon(Icons.broken_image, size: 48)),
                        ),
                      ),
                    );
                  },
                ),
              ),
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("إغلاق")),
            ],
          ),
        ),
      ),
    );
  }
  // ================= نهاية المفقود =================

  Future<void> _printReport() async {
    if (_currentDocs.isEmpty) return;
    final arabicFont = pw.Font.ttf(
        await rootBundle.load("assets/fonts/NotoSansArabic-Regular.ttf"));
    final arabicFontBold = pw.Font.ttf(
        await rootBundle.load("assets/fonts/NotoSansArabic-Bold.ttf"));
    final pdf = pw.Document();
    final items =
        _currentDocs.map((e) => e.data() as Map<String, dynamic>).toList();

    double totalWeight = 0, totalWage = 0, totalCost = 0;
    int totalCount = 0;
    int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
    double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;

    for (var doc in _currentDocs) {
      final item = doc.data() as Map<String, dynamic>;
      final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
      final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
      final wage = double.tryParse(payload['wage']?.toString() ?? "0") ?? 0;
      final cost = double.tryParse(payload['cost']?.toString() ?? "0") ?? 0;
      final carat = payload['carat']?.toString();
      final category = item['category']?.toString();
      totalCount++;
      totalWeight += weight;
      totalWage += wage;
      totalCost += cost;
      if (carat == "18") {
        count18++;
        weight18 += weight;
      }
      if (carat == "21") {
        count21++;
        weight21 += weight;
      }
      if (carat == "22") {
        count22++;
        weight22 += weight;
      }
      if (category == "bullion") {
        countBullion++;
        weightBullion += weight;
      }
      if (category == "gem") {
        countGem++;
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
        build: (context) => [
          pw.Text("تقرير المفقودات",
              style:
                  pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            columnWidths: const {
              0: pw.FlexColumnWidth(3.5),
              1: pw.FlexColumnWidth(1),
              2: pw.FlexColumnWidth(1.5),
              3: pw.FlexColumnWidth(1),
              4: pw.FlexColumnWidth(1),
              5: pw.FlexColumnWidth(0.8),
              6: pw.FlexColumnWidth(1.2),
              7: pw.FlexColumnWidth(1.2),
              8: pw.FlexColumnWidth(1.5),
              9: pw.FlexColumnWidth(1.5)
            },
            children: [
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  "كود",
                  "قسم",
                  "تاريخ",
                  "وزن",
                  "أجر",
                  "عيار",
                  "نوع",
                  "تكلفة",
                  "مكونات",
                  "ملاحظات"
                ]
                    .map((e) => pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(e,
                              textAlign: pw.TextAlign.center,
                              style: pw.TextStyle(
                                  fontSize: 10,
                                  fontWeight: pw.FontWeight.bold)),
                        ))
                    .toList(),
              ),
              ...items.map((item) {
                final date = (item['lastSeenAt'] as Timestamp?)?.toDate();
                final payload = (item['payload'] ?? {}) as Map<String, dynamic>;
                final epc = item['epcHex']?.toString() ?? '';
                final codeFontSize = epc.length > 28 ? 6.0 : 8.0;
                final codeWidget = pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: epc.isEmpty
                      ? [
                          pw.Text("—",
                              style: pw.TextStyle(fontSize: codeFontSize))
                        ]
                      : epc.runes
                          .map((digit) => pw.Text(String.fromCharCode(digit),
                              style: pw.TextStyle(fontSize: codeFontSize)))
                          .toList(),
                );
                return pw.TableRow(
                  children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(2), child: codeWidget),
                    pw.Text(translateCategory(item['category']),
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(
                        date != null
                            ? DateFormat('yyyy/MM/dd').format(date)
                            : "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(payload['weight']?.toString() ?? "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(payload['wage']?.toString() ?? "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(payload['carat']?.toString() ?? "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(
                        payload['type']?.toString().isNotEmpty == true
                            ? payload['type'].toString()
                            : (payload['kind']?.toString() ?? "—"),
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(payload['cost']?.toString() ?? "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(payload['setComponents']?.toString() ?? "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                    pw.Text(payload['notes']?.toString() ?? "—",
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 8)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400)),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text("إجماليات المفقودات",
                    style: pw.TextStyle(
                        fontSize: 12, fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Bullet(
                    text: "إجمالي عدد الشرائح المفقودة: $totalCount",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text:
                        "عدد شرائح عيار 18: $count18 (وزن: ${weight18.toStringAsFixed(2)})",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text:
                        "عدد شرائح عيار 21: $count21 (وزن: ${weight21.toStringAsFixed(2)})",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text:
                        "عدد شرائح عيار 22: $count22 (وزن: ${weight22.toStringAsFixed(2)})",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text:
                        "عدد السبائك: $countBullion (وزن: ${weightBullion.toStringAsFixed(2)})",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text: "عدد الأحجار الكريمة: $countGem",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text: "إجمالي الوزن: ${totalWeight.toStringAsFixed(2)}",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text: "إجمالي الأجر: ${totalWage.toStringAsFixed(2)}",
                    style: pw.TextStyle(fontSize: 8)),
                pw.Bullet(
                    text: "إجمالي التكلفة: ${totalCost.toStringAsFixed(2)}",
                    style: pw.TextStyle(fontSize: 8)),
              ],
            ),
          ),
        ],
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  List<QueryDocumentSnapshot> _applyClientFilters(
      List<QueryDocumentSnapshot> docs) {
    var filtered = docs;
    if (_selectedKinds.isNotEmpty) {
      filtered = filtered.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final kind = data['payload']?['kind'];
        return _selectedKinds.contains(kind);
      }).toList();
    }
    if (_selectedTypes.isNotEmpty) {
      filtered = filtered.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final type = data['payload']?['type'];
        return _selectedTypes.contains(type);
      }).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toUpperCase();
      filtered = filtered.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final epc = data['epcHex']?.toString().toUpperCase() ?? '';
        final qr = data['payload']?['qrCode']?.toString().toUpperCase() ?? '';
        return epc.contains(q) || qr.contains(q);
      }).toList();
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Query q = FS.invCol().orderBy('lastSeenAt', descending: true);
    if (_selectedRange != null) {
      final startDate = DateTime(_selectedRange!.start.year,
          _selectedRange!.start.month, _selectedRange!.start.day);
      final endDate = DateTime(_selectedRange!.end.year,
          _selectedRange!.end.month, _selectedRange!.end.day, 23, 59, 59);
      q = q
          .where('lastSeenAt', isGreaterThanOrEqualTo: startDate)
          .where('lastSeenAt', isLessThanOrEqualTo: endDate);
    }
    if (_selectedCategories.isNotEmpty) {
      q = q.where('category', whereIn: _selectedCategories.toList());
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title:
            Text(_t("تقارير الجرد (المفقودات)", "Inventory Reports (Missing)")),
        backgroundColor: const Color(0xFFD4AF37),
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD4AF37),
        onPressed: _currentDocs.isEmpty ? null : _printReport,
        child: const Icon(Icons.print, color: Colors.white),
      ),
      body: Column(
        children: [
          _HeaderWithRangePicker(
            title: '',
            onPick: () async {
              final picked = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(),
                initialDateRange: _selectedRange,
              );
              if (picked != null) {
                setState(() {
                  _selectedRange = picked;
                  _visibleCount = 20; // إعادة ضبط السكرول
                  _isLoadingMore = false;
                });
              }
            },
            range: _selectedRange,
            gradientColors: const [Colors.blue, Color(0xFF64B5F6)],
            icon: Icons.inventory_2_rounded,
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: q.snapshots(),
              builder: (ctx, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data!.docs;

                // ✅ المفقود = ما في الداتابيز، المجرود = الإجمالي - المفقود
                final missingCount = docs.length;
                final scannedCount = _isLoadingTags
                    ? 0
                    : (_allTags.length - missingCount)
                        .clamp(0, _allTags.length);

                if (docs.isEmpty && _allTags.isEmpty) {
                  return _buildEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: _t('لا توجد عمليات جرد', 'No inventory actions'),
                    subtitle: _t('ابدأ بعملية جرد جديدة',
                        'Start a new inventory action'),
                  );
                }

                final filteredDocs = _applyClientFilters(docs);
                final totals = _getTotals(filteredDocs);

                final allCategories = docs
                    .map((e) => (e.data() as Map<String, dynamic>)['category'])
                    .whereType<String>()
                    .toSet()
                    .toList();
                final allKinds = docs
                    .map((e) =>
                        (e.data() as Map<String, dynamic>)['payload']?['kind'])
                    .whereType<String>()
                    .toSet()
                    .toList();
                final allTypes = docs
                    .map((e) =>
                        (e.data() as Map<String, dynamic>)['payload']?['type'])
                    .whereType<String>()
                    .toSet()
                    .toList();

                // ✅ تحديث المتغيرات لتعمل مع السكرول
                _totalFilteredCount = filteredDocs.length;

                if (!identical(_currentDocs, filteredDocs)) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _currentDocs = filteredDocs);
                  });
                }

                // ✅ تحديد العناصر التي سيتم عرضها بناءً على السكرول
                final displayDocs = filteredDocs.take(_visibleCount).toList();

                return ListView.builder(
                  controller: _scrollController, // ✅ ربط السكرول
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                  // ✅ إضافة 1 لو اللودر شغال عشان يظهر تحت آخر عنصر
                  itemCount: displayDocs.length + 1 + (_isLoadingMore ? 1 : 0),
                  itemBuilder: (ctx, i) {
                    if (i == 0) {
                      return _buildHeaderSection(allCategories, allKinds,
                          allTypes, totals, scannedCount, missingCount);
                    }
                    // ✅ لو وصلنا لآخر عنصر واللودر شغال، نعرض الدائرة
                    if (i == displayDocs.length + 1) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: SizedBox(
                            width: 30,
                            height: 30,
                            child: CircularProgressIndicator(
                              color: Color(0xFFD4AF37),
                              strokeWidth: 3,
                            ),
                          ),
                        ),
                      );
                    }

                    final doc = displayDocs[i - 1];
                    final data = doc.data() as Map<String, dynamic>;
                    return RepaintBoundary(
                      child: _buildItemCard(
                        context: context,
                        epcHex: data['epcHex'] ?? '',
                        category: data['category'] as String?,
                        createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
                        payload: data['payload'] as Map<String, dynamic>?,
                        payment: data['payment'] as Map<String, dynamic>?,
                        theme: theme,
                        showPrice: false,
                        lang: _lang,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(
      List<String> allCategories,
      List<String> allKinds,
      List<String> allTypes,
      Map<String, dynamic> totals,
      int scannedCount,
      int missingCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.inventory_2,
                        color: Colors.green, size: 22),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t('تم جردها', 'Scanned'),
                            style: const TextStyle(
                                color: Colors.green,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                        Text('$scannedCount',
                            style: const TextStyle(
                                color: Colors.green,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: Colors.red, size: 22),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_t('مفقود', 'Missing'),
                            style: const TextStyle(
                                color: Colors.red,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                        Text('$missingCount',
                            style: const TextStyle(
                                color: Colors.red,
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Expanded(
            //   flex: 3,
            //   child: ElevatedButton.icon(
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: Colors.red,
            //       minimumSize: const Size.fromHeight(50),
            //       shape: RoundedRectangleBorder(
            //           borderRadius: BorderRadius.circular(12)),
            //     ),
            //     icon: _isLoadingTags
            //         ? const SizedBox(
            //             width: 16,
            //             height: 16,
            //             child: CircularProgressIndicator(
            //                 color: Colors.white, strokeWidth: 2))
            //         : const Icon(Icons.assignment_late,
            //             color: Colors.white, size: 20),
            //     label: Text(
            //       _t("عرض المفقود", "Show Missing"),
            //       style: const TextStyle(
            //           color: Colors.white,
            //           fontWeight: FontWeight.bold,
            //           fontSize: 13),
            //     ),
            //     onPressed: _isLoadingTags ? null : _calculateAndShowMissing,
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _searchCtrl,
          onChanged: (v) {
            setState(() {
              _searchQuery = v.trim();
              _visibleCount = 20;
              _isLoadingMore = false;
            });
          },
          decoration: InputDecoration(
            hintText: _t('بحث برقم الشريحة...', 'Search EPC...'),
            prefixIcon: const Icon(Icons.search, size: 20),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() {
                        _searchQuery = '';
                        _visibleCount = 20;
                        _isLoadingMore = false;
                      });
                    })
                : null,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            isDense: true,
          ),
        ),
        const SizedBox(height: 10),
        if (allCategories.isNotEmpty) ...[
          Text(_t('اختر القسم', 'Select Category'),
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: allCategories.map((cat) {
              final selected = _selectedCategories.contains(cat);
              return FilterChip(
                label: Text(translateCategory(cat)),
                selected: selected,
                selectedColor: const Color(0xFFD4AF37).withOpacity(0.25),
                checkmarkColor: const Color(0xFFD4AF37),
                onSelected: (val) {
                  setState(() {
                    if (val) {
                      _selectedCategories.add(cat);
                    } else {
                      _selectedCategories.remove(cat);
                    }
                    _selectedKinds.clear();
                    _selectedTypes.clear();
                    _visibleCount = 20;
                    _isLoadingMore = false;
                  });
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 8),
        ],
        if (_selectedCategories.isNotEmpty &&
            (allKinds.isNotEmpty || allTypes.isNotEmpty)) ...[
          InkWell(
            onTap: () => setState(() => _isTypeExpanded = !_isTypeExpanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_t('اختر النوع', 'Select Type'),
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold)),
                  Icon(_isTypeExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down),
                ],
              ),
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 200),
            crossFadeState: _isTypeExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            firstChild: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ...allKinds.map((kind) {
                  final selected = _selectedKinds.contains(kind);
                  return FilterChip(
                      label: Text(kind),
                      selected: selected,
                      onSelected: (val) => setState(() {
                            val
                                ? _selectedKinds.add(kind)
                                : _selectedKinds.remove(kind);
                            _visibleCount = 20;
                            _isLoadingMore = false;
                          }));
                }),
                ...allTypes.map((type) {
                  final selected = _selectedTypes.contains(type);
                  return FilterChip(
                      label: Text(type),
                      selected: selected,
                      onSelected: (val) => setState(() {
                            val
                                ? _selectedTypes.add(type)
                                : _selectedTypes.remove(type);
                            _visibleCount = 20;
                            _isLoadingMore = false;
                          }));
                }),
              ],
            ),
            secondChild: const SizedBox(),
          ),
          const SizedBox(height: 12),
        ],
        _buildBarChart(totals, lang: _lang),
        const SizedBox(height: 12),
        _TotalsCard(totals: totals, lang: _lang),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.list_alt, color: Color(0xFFD4AF37)),
            const SizedBox(width: 8),
            Text(
                _t('العناصر المفقودة (${_currentDocs.length})',
                    'Missing Items (${_currentDocs.length})'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // ✅ بناء الرسم البياني
  Widget _buildBarChart(Map<String, dynamic> totals,
      {bool showPrice = false, String lang = 'ar'}) {
    String t(String ar, String en) => lang == 'ar' ? ar : en;
    final colorMap = <String, Color>{
      t('عيار 18', 'Carat 18'): Colors.green,
      t('عيار 21', 'Carat 21'): Colors.blue,
      t('عيار 22', 'Carat 22'): Colors.orange,
      t('سبائك', 'Bullion'): Colors.brown,
      t('أحجار', 'Gems'): Colors.purple
    };
    final allLabels = lang == 'ar'
        ? ['عيار 18', 'عيار 21', 'عيار 22', 'سبائك', 'أحجار']
        : ['Carat 18', 'Carat 21', 'Carat 22', 'Bullion', 'Gems'];
    final counts = <double>[];
    final weights = <double>[];

    for (final label in allLabels) {
      switch (label) {
        case 'عيار 18':
        case 'Carat 18':
          counts.add((totals['carat18Count'] ?? 0).toDouble());
          weights.add((totals['carat18'] ?? 0.0) as double);
          break;
        case 'عيار 21':
        case 'Carat 21':
          counts.add((totals['carat21Count'] ?? 0).toDouble());
          weights.add((totals['carat21'] ?? 0.0) as double);
          break;
        case 'عيار 22':
        case 'Carat 22':
          counts.add((totals['carat22Count'] ?? 0).toDouble());
          weights.add((totals['carat22'] ?? 0.0) as double);
          break;
        case 'سبائك':
        case 'Bullion':
          counts.add((totals['bullionCount'] ?? 0).toDouble());
          weights.add((totals['bullionWeight'] ?? 0.0) as double);
          break;
        case 'أحجار':
        case 'Gems':
          counts.add((totals['gemCount'] ?? 0).toDouble());
          weights.add(0.0);
          break;
      }
    }

    double maxY = 10;
    for (var c in counts) {
      if (c > maxY) maxY = c;
    }
    maxY *= 1.2;

    return Container(
      height: 250,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 3))
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final label = allLabels[group.x.toInt()];
                return BarTooltipItem(
                  '$label\n${rod.toY.toInt()}',
                  const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 && value.toInt() < allLabels.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        allLabels[value.toInt()],
                        style: const TextStyle(
                            fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(allLabels.length, (i) {
            final color = colorMap[allLabels[i]] ?? Colors.grey;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: counts[i],
                  color: color,
                  width: 22,
                  borderRadius: BorderRadius.circular(6),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  // ✅ بناء كارت الإجماليات
  Widget _buildEmptyState(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(title,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text(subtitle,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  // ✅ بناء كارت العنصر
  Widget _buildItemCard({
    required BuildContext context,
    required String epcHex,
    required String? category,
    required DateTime? createdAt,
    required Map<String, dynamic>? payload,
    required Map<String, dynamic>? payment,
    required ThemeData theme,
    required bool showPrice,
    required String lang,
  }) {
    String t(String ar, String en) => lang == 'ar' ? ar : en;
    final cat = category ?? 'غير محدد';
    final catName = translateCategory(cat);

    IconData catIcon = Icons.help_outline;
    Color catColor = Colors.grey;
    switch (cat) {
      case 'gold':
        catIcon = Icons.workspace_premium;
        catColor = const Color(0xFFD4AF37);
        break;
      case 'bullion':
        catIcon = Icons.account_balance;
        catColor = const Color(0xFFD4AF37);
        break;
      case 'gem':
        catIcon = Icons.diamond;
        catColor = Colors.purple;
        break;
      case 'scrap':
        catIcon = Icons.recycling;
        catColor = Colors.orange;
        break;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: catColor.withOpacity(0.3))),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: catColor,
          collapsedIconColor: catColor,
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: catColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8)),
            child: Icon(catIcon, color: catColor, size: 20),
          ),
          title: Text(
            epcHex.isNotEmpty ? epcHex : 'بدون شريحة',
            style: const TextStyle(
                color: Colors.white,
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
                fontSize: 14),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: catColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6)),
                  child: Text(catName,
                      style: TextStyle(
                          color: catColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 8),
                if (createdAt != null)
                  Text(DateFormat('yyyy/MM/dd - hh:mm a').format(createdAt),
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(12))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (payload?['carat'] != null)
                          _row(Icons.grade, 'العيار', '${payload!['carat']}',
                              catColor),
                        if (payload?['weight'] != null)
                          _row(Icons.scale, 'الوزن', '${payload!['weight']} جم',
                              catColor),
                        if (payload?['wage'] != null)
                          _row(Icons.attach_money, 'المصنعية',
                              '${payload!['wage']}', catColor),
                        if (payload?['cost'] != null)
                          _row(Icons.payments, 'التكلفة', '${payload!['cost']}',
                              catColor),
                        if (payload?['type'] != null)
                          _row(Icons.diamond, 'النوع', '${payload!['type']}',
                              catColor),
                        if (payload?['kind'] != null)
                          _row(Icons.category, 'الصنف', '${payload!['kind']}',
                              catColor),
                        if (payload?['qrCode'] != null)
                          _row(Icons.qr_code, 'الباركود',
                              '${payload!['qrCode']}', catColor),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (payload?['qrCode'] != null)
                          Center(
                            child: (payload!['showQr'] == true)
                                ? QrImageView(
                                    data: payload['qrCode'],
                                    version: QrVersions.auto,
                                    size: 70.0,
                                    backgroundColor: Colors.white)
                                : Container(
                                    color: Colors.white,
                                    padding: const EdgeInsets.all(3),
                                    child: BarcodeWidget(
                                        barcode: Barcode.code128(),
                                        data: payload['qrCode'],
                                        width: 80,
                                        height: 30)),
                          ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () => _showItemImages(epcHex),
                          child: Column(
                            children: [
                              Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      color: Colors.grey.withOpacity(0.2),
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.image,
                                      color: Colors.white, size: 20)),
                              const SizedBox(height: 4),
                              const Text('الصور',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text('$label: ',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.white70)),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

// ============ Widgets المساعدة (خارج الكلاس) ============

class _HeaderWithRangePicker extends StatelessWidget {
  final String title;
  final VoidCallback onPick;
  final DateTimeRange? range;
  final List<Color> gradientColors;
  final IconData icon;

  const _HeaderWithRangePicker({
    required this.title,
    required this.onPick,
    required this.range,
    required this.gradientColors,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPick,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius:
              const BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                range != null
                    ? '${DateFormat('yyyy/MM/dd').format(range!.start)} - ${DateFormat('yyyy/MM/dd').format(range!.end)}'
                    : 'اختر التاريخ',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ),
            const Icon(Icons.date_range, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _TotalsCard extends StatelessWidget {
  final Map<String, dynamic> totals;
  final String lang;

  const _TotalsCard({required this.totals, required this.lang});

  String t(String ar, String en) => lang == 'ar' ? ar : en;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.only(bottom: 12),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: const Color(0xFFD4AF37),
          collapsedIconColor: const Color(0xFFD4AF37),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          title: Row(
            children: [
              const Icon(Icons.analytics, color: Color(0xFFD4AF37)),
              const SizedBox(width: 8),
              Text(
                t('📊 إحصائيات المفقودات', '📊 Missing Stats'),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16),
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFD4AF37).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _buildDetailRow(
                            Icons.format_list_numbered,
                            t('إجمالي المفقود', 'Total Missing'),
                            totals['count'].toString()),
                        _buildDetailRow(
                            Icons.scale,
                            t('إجمالي الوزن', 'Total Weight'),
                            '${totals['totalWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'),
                        _buildDetailRow(
                            Icons.attach_money,
                            t('إجمالي الأجر', 'Total Wage'),
                            totals['totalWage'].toStringAsFixed(2)),
                        _buildDetailRow(
                            Icons.attach_money,
                            t('إجمالي التكلفة', 'Total Cost'),
                            totals['totalCost'].toStringAsFixed(2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildDeptBreakdown('⭐ عيار 18', [
                    [t('عدد', 'Count'), totals['carat18Count'].toString()],
                    [
                      t('وزن', 'Weight'),
                      '${totals['carat18'].toStringAsFixed(2)} ${t('جم', 'g')}'
                    ],
                  ]),
                  _buildDeptBreakdown('⭐ عيار 21', [
                    [t('عدد', 'Count'), totals['carat21Count'].toString()],
                    [
                      t('وزن', 'Weight'),
                      '${totals['carat21'].toStringAsFixed(2)} ${t('جم', 'g')}'
                    ],
                  ]),
                  _buildDeptBreakdown('⭐ عيار 22', [
                    [t('عدد', 'Count'), totals['carat22Count'].toString()],
                    [
                      t('وزن', 'Weight'),
                      '${totals['carat22'].toStringAsFixed(2)} ${t('جم', 'g')}'
                    ],
                  ]),
                  _buildDeptBreakdown('🏅 سبائك', [
                    [t('عدد', 'Count'), totals['bullionCount'].toString()],
                    [
                      t('وزن', 'Weight'),
                      '${totals['bullionWeight'].toStringAsFixed(2)} ${t('جم', 'g')}'
                    ],
                  ]),
                  _buildDeptBreakdown('💎 أحجار', [
                    [t('عدد', 'Count'), totals['gemCount'].toString()],
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 15, color: const Color(0xFFD4AF37)),
          const SizedBox(width: 8),
          Text('$label: ',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Colors.white)),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildDeptBreakdown(String title, List<List<String>> rows) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14)),
          const SizedBox(height: 4),
          ...rows.map((r) => _buildDetailRow(Icons.circle, r[0], r[1])),
          const Divider(color: Colors.white24, height: 16),
        ],
      ),
    );
  }
}
