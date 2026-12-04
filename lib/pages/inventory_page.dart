// // import 'dart:async';
// // import 'package:flutter/material.dart';
// // import '../services/seuic_uhf_service.dart';
// // import '../services/firestore_service.dart';
// // import 'package:wakelock_plus/wakelock_plus.dart';
// // import 'dart:convert';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'dart:ui' as ui;
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:firebase_storage/firebase_storage.dart';
// // import 'package:qr_flutter/qr_flutter.dart';
// // import 'package:barcode_widget/barcode_widget.dart';

// // class InventoryPage extends StatefulWidget {
// //   const InventoryPage({super.key});

// //   @override
// //   State<InventoryPage> createState() => _InventoryPageState();
// // }

// // class _InventoryPageState extends State<InventoryPage> {
// //   List<String> epcs = [];
// //   Map<String, Map<String, dynamic>?> itemsData = {};
// //   bool isReading = false;
// //   bool busy = false;
// //   String? msg;
// //   StreamSubscription<String>? _tagSubscription;
// //   int itemsCount = 0;
// //   double saveProgress = 0.0;
// //   int savedCount = 0;
// //   String _lang = 'ar';
// //   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
// //   int _readerPower = 26; // القيمة الحالية
// //   int _tempPower = 26; // قيمة السلايدر المؤقتة
// //   List<Map<String, dynamic>> AllTags = [];
// //   Timer? _uiUpdateTimer;
// //   final Set<String> _pendingEpcs = {};
// //   Map<String, Map<String, dynamic>> tagsLookup = {};
// //   String get _draftKey {
// //     final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
// //     return 'inventory_page_draft_$uid';
// //   }

// //   @override
// //   void initState() {
// //     super.initState();
// //     //SeuicUhfService.sendBoolean(true);
// //     //SeuicUhfService.listenForInitStatus(context);
// //     _loadLanguage();
// //     //_setPagePower();
// //     _loadItemsCount();
// //     //_loadSavedReaderPower();
// //     GetAllEpcAndQr();
// //     _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
// //       if (!mounted) return;

// //       if (_pendingEpcs.isNotEmpty) {
// //         setState(() {
// //           epcs.addAll(_pendingEpcs);
// //           _pendingEpcs.clear();
// //         });
// //         _persistDraft();
// //       }
// //     });

// //     _tagSubscription = SeuicUhfService.tagStream.listen((tag) async {
// //       if (!mounted) return;

// //       final tags =
// //           tag.split("ENTER").where((t) => t.trim().isNotEmpty).toList();

// //       for (final raw in tags) {
// //         final epc = raw;

// //         /*final result = AllTags.firstWhere(
// //               (e) =>
// //           e['epcHex'] == epc.toUpperCase() ||
// //               e['qrCode'] == epc,
// //           orElse: () => {},
// //         );
// //         if (result.isEmpty) continue;*/
// //         final result = tagsLookup[epc.toUpperCase()];
// //         if (result == null) continue;

// //         if (!epcs.contains(epc) &&
// //             !epcs.contains(result['epcHex']) &&
// //             !epcs.contains(result['qrCode'])) {
// //           /*setState(() {
// //             epcs.add(epc);
// //             itemsData[epc] = result;
// //           });*/
// //           _pendingEpcs.add(epc);
// //           itemsData[epc] = result;
// //           _persistDraft();

// //           /*final itemData = await FS.findItemByEpc(epc);
// //           if (!mounted) return;
// //           setState(() {
// //             itemsData[epc] = itemData;
// //           });*/
// //         }
// //       }
// //     });

// //     SeuicUhfService.open();
// //   }

// //   Future<void> GetAllEpcAndQr() async {
// //     final allTags = await FS.getAllEpcAndQr();
// //     tagsLookup = {};

// //     for (var item in allTags) {
// //       final epc = item['epcHex']?.toString().toUpperCase();
// //       final qr = item['qrCode']?.toString().toUpperCase();

// //       if (epc != null) {
// //         tagsLookup[epc] = item;
// //       }

// //       if (qr != null) {
// //         tagsLookup[qr] = item;
// //       }
// //     }

// //     setState(() {
// //       AllTags = allTags;
// //     });
// //     await _restoreDraft();
// //   }

// //   Future<void> _persistDraft() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final draftEpcs = {...epcs, ..._pendingEpcs}.toList();
// //     if (draftEpcs.isEmpty) {
// //       await prefs.remove(_draftKey);
// //       return;
// //     }
// //     await prefs.setString(_draftKey, jsonEncode(draftEpcs));
// //   }

// //   Future<void> _restoreDraft() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final raw = prefs.getString(_draftKey);
// //     if (raw == null || !mounted) return;
// //     try {
// //       final savedEpcs = (jsonDecode(raw) as List).map((e) => e.toString());
// //       setState(() {
// //         for (final savedEpc in savedEpcs) {
// //           final item = tagsLookup[savedEpc.toUpperCase()];
// //           if (item == null) continue;
// //           final epc = item['epcHex']?.toString() ?? savedEpc;
// //           if (!epcs.contains(epc)) epcs.add(epc);
// //           itemsData[epc] = item;
// //         }
// //       });
// //     } catch (_) {
// //       await prefs.remove(_draftKey);
// //     }
// //   }

// //   Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

// //   void _calculateMissingItems() {
// //     missingByDepartment.clear();

// //     //if (selectedDepartments.isEmpty) return;

// //     //final selectedSet = selectedDepartments.toSet();
// //     final scannedEpcs = itemsData.keys.toSet();

// //     for (var item in AllTags) {
// //       final epc = item['epcHex']?.toString().toUpperCase();
// //       if (epc == null) continue;

// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       final QR = payload?['qrCode']?.toString();
// //       if (payload == null) continue;

// //       final kind = payload['kind']?.toString();
// //       final type = payload['type']?.toString();
// //       final category = item['category']?.toString().toLowerCase();

// //       String? department;

// //       // تحديد القسم
// //       if (category == 'bullion') {
// //         department = 'سبائك';
// //       } else if (kind != null) {
// //         department = kind;
// //       } else if (type != null) {
// //         department = type;
// //       }

// //       if (department == null) continue;

// //       // لو مش متجرد يبقى مفقود
// //       if (!scannedEpcs.contains(epc) && !scannedEpcs.contains(QR)) {
// //         missingByDepartment.putIfAbsent(department, () => []);
// //         missingByDepartment[department]!.add(item);
// //       }
// //     }

// //     setState(() {});
// //   }

// //   void _showMissingDialog() {
// //     showDialog(
// //       context: context,
// //       builder: (_) {
// //         return Directionality(
// //           textDirection: TextDirection.rtl,
// //           child: Dialog(
// //             child: SizedBox(
// //               height: 600,
// //               child: ListView(
// //                 padding: const EdgeInsets.all(16),
// //                 children: missingByDepartment.entries.map((entry) {
// //                   final department = entry.key;
// //                   final items = entry.value;

// //                   return Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       Text(
// //                         "$department (${items.length})",
// //                         style: const TextStyle(
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                           color: Colors.red,
// //                         ),
// //                       ),
// //                       const SizedBox(height: 8),
// //                       ...items.map((item) {
// //                         final payload =
// //                             item['payload'] as Map<String, dynamic>? ?? {};

// //                         return Card(
// //                           child: ListTile(
// //                             subtitle: Text(
// //                               [
// //                                 if (item['epcHex'] != null &&
// //                                     item['epcHex'].toString().isNotEmpty)
// //                                   "رقم الشريحة: ${item['epcHex']}",
// //                                 if (payload['carat'] != null &&
// //                                     payload['carat'].toString().isNotEmpty)
// //                                   "العيار: ${payload['carat']}",
// //                                 if (payload['size'] != null &&
// //                                     payload['size'].toString().isNotEmpty)
// //                                   "المقاس: ${payload['size']}",
// //                                 if (payload['weight'] != null)
// //                                   "الوزن: ${payload['weight']}",
// //                                 if (payload['wage'] != null)
// //                                   "الاجر: ${payload['wage']}",
// //                                 if (payload['notes'] != null)
// //                                   "الملاحظات: ${payload['notes']}",
// //                                 if (item['createdAt'] != null)
// //                                   "تاريخ الادخال: ${_formatDate(item['createdAt'])}",
// //                                 if (payload['qrCode'] != null &&
// //                                     payload['qrCode'].toString().isNotEmpty)
// //                                   "الكود: ${payload['qrCode']}",
// //                               ].join("\n"),
// //                             ),

// //                             /// 👇 زرار عرض الصور
// //                             trailing: item['epcHex'] != null
// //                                 ? IconButton(
// //                                     icon: const Icon(Icons.image,
// //                                         color: Colors.blue),
// //                                     onPressed: () async {
// //                                       final epcHex = item['epcHex'];
// //                                       final uid = FirebaseAuth
// //                                           .instance.currentUser!.uid;

// //                                       final storageRef = FirebaseStorage
// //                                           .instance
// //                                           .ref()
// //                                           .child('images')
// //                                           .child('users')
// //                                           .child(uid)
// //                                           .child(epcHex);

// //                                       try {
// //                                         final result =
// //                                             await storageRef.listAll();

// //                                         if (result.items.isEmpty) {
// //                                           ScaffoldMessenger.of(context)
// //                                               .showSnackBar(
// //                                             const SnackBar(
// //                                                 content:
// //                                                     Text("لا يوجد صور محفوظة")),
// //                                           );
// //                                           return;
// //                                         }

// //                                         final urls = await Future.wait(
// //                                           result.items.map(
// //                                               (ref) => ref.getDownloadURL()),
// //                                         );

// //                                         showDialog(
// //                                           context: context,
// //                                           builder: (_) => Dialog(
// //                                             child: Container(
// //                                               padding: const EdgeInsets.all(8),
// //                                               width: double.maxFinite,
// //                                               child: Column(
// //                                                 mainAxisSize: MainAxisSize.min,
// //                                                 children: [
// //                                                   const Text(
// //                                                     "صور الشريحة",
// //                                                     style: TextStyle(
// //                                                       fontWeight:
// //                                                           FontWeight.bold,
// //                                                       fontSize: 16,
// //                                                     ),
// //                                                   ),
// //                                                   const SizedBox(height: 8),
// //                                                   SizedBox(
// //                                                     height: 400,
// //                                                     child: ListView.builder(
// //                                                       scrollDirection:
// //                                                           Axis.horizontal,
// //                                                       itemCount: urls.length,
// //                                                       itemBuilder: (_, i) =>
// //                                                           Padding(
// //                                                         padding:
// //                                                             const EdgeInsets
// //                                                                 .all(4),
// //                                                         child: Image.network(
// //                                                             urls[i]),
// //                                                       ),
// //                                                     ),
// //                                                   ),
// //                                                   TextButton(
// //                                                     onPressed: () =>
// //                                                         Navigator.pop(context),
// //                                                     child: const Text("إغلاق"),
// //                                                   ),
// //                                                 ],
// //                                               ),
// //                                             ),
// //                                           ),
// //                                         );
// //                                       } catch (e) {
// //                                         ScaffoldMessenger.of(context)
// //                                             .showSnackBar(
// //                                           const SnackBar(
// //                                               content: Text("فشل تحميل الصور")),
// //                                         );
// //                                       }
// //                                     },
// //                                   )
// //                                 : null,
// //                           ),
// //                         );
// //                       }),
// //                       const SizedBox(height: 16),
// //                     ],
// //                   );
// //                 }).toList(),
// //               ),
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   String _formatDate(dynamic timestamp) {
// //     if (timestamp == null) return "";

// //     final date = timestamp.toDate(); // تحويل من Timestamp لـ DateTime

// //     return "${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} "
// //         "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
// //   }

// //   void _showNoMissingDialog() {
// //     showDialog(
// //       context: context,
// //       builder: (_) {
// //         return AlertDialog(
// //           shape: RoundedRectangleBorder(
// //             borderRadius: BorderRadius.circular(16),
// //           ),
// //           content: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: const [
// //               Icon(
// //                 Icons.verified,
// //                 color: Colors.green,
// //                 size: 60,
// //               ),
// //               SizedBox(height: 12),
// //               Text(
// //                 "لا يوجد عناصر مفقودة",
// //                 textAlign: TextAlign.center,
// //                 style: TextStyle(
// //                   fontSize: 16,
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //               SizedBox(height: 6),
// //               Text(
// //                 "تم جرد جميع العناصر بنجاح",
// //                 textAlign: TextAlign.center,
// //               ),
// //             ],
// //           ),
// //           actions: [
// //             TextButton(
// //               onPressed: () => Navigator.pop(context),
// //               child: const Text("حسناً"),
// //             )
// //           ],
// //         );
// //       },
// //     );
// //   }

// //   Future<void> _loadLanguage() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     setState(() {
// //       _lang = prefs.getString('languageCode') ?? 'ar';
// //     });
// //   }

// //   Future<void> _loadSavedReaderPower() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final powerJson = prefs.getString('pagePowers');

// //     if (powerJson != null) {
// //       final Map<String, dynamic> pagePowers =
// //           Map<String, dynamic>.from(json.decode(powerJson));

// //       final savedPower = pagePowers['inventory'];
// //       if (savedPower != null) {
// //         setState(() {
// //           _readerPower = savedPower;
// //           _tempPower = savedPower;
// //         });

// //         // تطبيق القوة فعليًا على القارئ
// //         await SeuicUhfService.setPower(savedPower);
// //       }
// //     }
// //   }

// //   void _showPowerSheet() {
// //     _tempPower = _readerPower;
// //     showModalBottomSheet(
// //       context: context,
// //       shape: const RoundedRectangleBorder(
// //         borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
// //       ),
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setModalState) {
// //             return Padding(
// //               padding: const EdgeInsets.all(20),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   Text(
// //                     _t('قوة قارئ RFID', 'RFID Reader Power'),
// //                     style: const TextStyle(
// //                         fontSize: 18, fontWeight: FontWeight.bold),
// //                   ),
// //                   const SizedBox(height: 16),
// //                   Text(
// //                     '$_tempPower dBm',
// //                     style: const TextStyle(
// //                         fontSize: 22, fontWeight: FontWeight.bold),
// //                   ),
// //                   Slider(
// //                     min: 1,
// //                     max: 33,
// //                     divisions: 25,
// //                     value: _tempPower.toDouble(),
// //                     label: _tempPower.toString(),
// //                     onChanged: (v) {
// //                       setModalState(() {
// //                         _tempPower = v.round();
// //                       });
// //                     },
// //                   ),
// //                   const SizedBox(height: 12),
// //                   Row(
// //                     children: [
// //                       Expanded(
// //                         child: OutlinedButton(
// //                           onPressed: () => Navigator.pop(context),
// //                           child: Text(_t('إلغاء', 'Cancel')),
// //                         ),
// //                       ),
// //                       const SizedBox(width: 12),
// //                       Expanded(
// //                         child: ElevatedButton(
// //                           style: ElevatedButton.styleFrom(
// //                             backgroundColor: const Color(0xFFD4AF37),
// //                           ),
// //                           onPressed: () async {
// //                             setState(() {
// //                               _readerPower = _tempPower;
// //                             });

// //                             // تطبيق القوة فورًا
// //                             await SeuicUhfService.setPower(_readerPower);

// //                             // حفظها للصفحة
// //                             final prefs = await SharedPreferences.getInstance();
// //                             final powerJson = prefs.getString('pagePowers');
// //                             Map<String, int> pagePowers = {};

// //                             if (powerJson != null) {
// //                               pagePowers =
// //                                   Map<String, int>.from(json.decode(powerJson));
// //                             }

// //                             pagePowers['inventory'] = _readerPower;
// //                             await prefs.setString(
// //                                 'pagePowers', json.encode(pagePowers));

// //                             Navigator.pop(context);
// //                             showAppMessage(
// //                                 context,
// //                                 _t('تم ضبط قوة القارئ بنجاح',
// //                                     'Reader power updated'));
// //                           },
// //                           child: Text(_t('حفظ', 'Save')),
// //                         ),
// //                       ),
// //                     ],
// //                   ),
// //                 ],
// //               ),
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   void showAppMessage(BuildContext context, String msg) {
// //     final isSuccess = msg.contains('تمت') ||
// //         msg.contains('تم') ||
// //         msg.contains('written') ||
// //         msg.contains('Saved');

// //     ScaffoldMessenger.of(context).clearSnackBars();

// //     ScaffoldMessenger.of(context).showSnackBar(
// //       SnackBar(
// //         content: Directionality(
// //           textDirection: ui.TextDirection.rtl,
// //           child: Text(msg),
// //         ),
// //         backgroundColor: isSuccess ? Colors.green : Colors.red,
// //         duration: const Duration(seconds: 2),
// //         behavior: SnackBarBehavior.floating,
// //         margin: const EdgeInsets.all(16),
// //         shape: RoundedRectangleBorder(
// //           borderRadius: BorderRadius.circular(8),
// //         ),
// //       ),
// //     );
// //   }

// //   Future<void> _setPagePower() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final powerJson = prefs.getString('pagePowers');
// //     if (powerJson != null) {
// //       final decoded = json.decode(powerJson);
// //       final pagePowers = Map<String, int>.from(decoded);
// //       final pagePower =
// //           pagePowers['inventory'] ?? 26; // استبدل 'sales' حسب الصفحة
// //       await SeuicUhfService.setPower(pagePower);
// //       print('✅ قوة القارئ تم ضبطها على: $pagePower dBm');
// //     }
// //   }

// //   @override
// //   void dispose() {
// //     _tagSubscription?.cancel();
// //     _uiUpdateTimer?.cancel();
// //     super.dispose();
// //   }

// //   Future<void> _loadItemsCount() async {
// //     final count = await FS.getItemsCount();
// //     setState(() {
// //       itemsCount = count;
// //     });
// //   }

// //   Future<void> _saveInventory() async {
// //     if (epcs.isEmpty) {
// //       setState(() => msg = _t(
// //           'يجب قراءة شريحة واحدة على الأقل', 'At least one chip must be read'));

// //       return;
// //     }

// //     setState(() {
// //       busy = true;
// //       msg = null;
// //       saveProgress = 0.0;
// //       savedCount = 0;
// //     });
// //     // ✅ تشغيل وضع إبقاء الشاشة مفتوحة
// //     await WakelockPlus.enable();

// //     try {
// //       final total = epcs.length;
// //       int done = 0;
// //       for (final epc in epcs) {
// //         final itemData = itemsData[epc]; // ✅ البيانات الخاصة بالشريحة
// //         if (itemData != null && itemData.isNotEmpty) {
// //           await FS.upsertInventory(
// //               itemData['epcHex'], itemData); // ✅ ابعتها مع الحفظ
// //         }
// //         done++;
// //         setState(() {
// //           savedCount = done;
// //           saveProgress = done / total;
// //         });
// //       }
// //       setState(() {
// //         msg = _t('تم حفظ عملية جرد بنجاح', 'Inventory saved successfully');
// //         epcs.clear();
// //         itemsData.clear();
// //         saveProgress = 1.0;
// //       });
// //       final prefs = await SharedPreferences.getInstance();
// //       await prefs.remove(_draftKey);
// //     } catch (e) {
// //       setState(() => msg = _t('فشل الحفظ: $e', 'Save failed: $e'));
// //     } finally {
// //       // ✅ إيقاف إبقاء الشاشة بعد الانتهاء
// //       await WakelockPlus.disable();
// //       setState(() => busy = false);
// //     }
// //   }

// //   // ✅ حساب الإجماليات
// //   Map<String, dynamic> _calculateTotals() {
// //     double totalWeight = 0;
// //     double totalWage = 0;
// //     double totalCost = 0;

// //     double bullionWeight = 0;
// //     double bullionWage = 0;
// //     int bullionCount = 0;

// //     double carat18 = 0, carat18Wage = 0;
// //     int carat18Count = 0;

// //     double carat21 = 0, carat21Wage = 0;
// //     int carat21Count = 0;

// //     double carat22 = 0, carat22Wage = 0;
// //     int carat22Count = 0;

// //     double scrapWeight = 0;
// //     double scrapWage = 0;
// //     int scrapCount = 0;

// //     int gemsCount = 0;
// //     double gemsCost = 0;

// //     for (var item in itemsData.values) {
// //       if (item == null) continue;
// //       final payload = (item['payload'] as Map<String, dynamic>?) ?? {};
// //       final category = item['category'] as String?;

// //       if (category == 'gold') {
// //         final weight = (payload['weight'] ?? 0).toDouble();
// //         final wage = (payload['wage'] ?? 0).toDouble();
// //         final carat = payload['carat']?.toString();

// //         totalWeight += weight;
// //         totalWage += wage;

// //         if (carat == '18') {
// //           carat18 += weight;
// //           carat18Wage += wage;
// //           carat18Count++;
// //         }
// //         if (carat == '21') {
// //           carat21 += weight;
// //           carat21Wage += wage;
// //           carat21Count++;
// //         }
// //         if (carat == '22') {
// //           carat22 += weight;
// //           carat22Wage += wage;
// //           carat22Count++;
// //         }
// //       } else if (category == 'gem') {
// //         final cost = (payload['cost'] ?? 0).toDouble();
// //         totalCost += cost;
// //         gemsCost += cost;
// //         gemsCount++;
// //       } else if (category == 'scrap') {
// //         final weight = (payload['weight'] ?? 0).toDouble();
// //         final wage = (payload['wage'] ?? 0).toDouble();
// //         scrapWeight += weight;
// //         scrapWage += wage;
// //         scrapCount++;
// //         totalWeight += weight;
// //       } else if (category == 'bullion') {
// //         final weight = (payload['weight'] ?? 0).toDouble();
// //         final wage = (payload['wage'] ?? 0).toDouble();
// //         totalWeight += weight;
// //         totalWage += wage;
// //         bullionWeight += weight;
// //         bullionWage += wage;
// //         bullionCount++;
// //       }
// //     }

// //     return {
// //       'count': itemsData.values.where((item) => item != null).length,
// //       'totalWeight': totalWeight,
// //       'totalWage': totalWage,
// //       'totalCost': totalCost,
// //       'bullionWeight': bullionWeight,
// //       'bullionWage': bullionWage,
// //       'bullionCount': bullionCount,
// //       'carat18': carat18,
// //       'carat18Wage': carat18Wage,
// //       'carat18Count': carat18Count,
// //       'carat21': carat21,
// //       'carat21Wage': carat21Wage,
// //       'carat21Count': carat21Count,
// //       'carat22': carat22,
// //       'carat22Wage': carat22Wage,
// //       'carat22Count': carat22Count,
// //       'scrapWeight': scrapWeight,
// //       'scrapWage': scrapWage,
// //       'scrapCount': scrapCount,
// //       'gemsCount': gemsCount,
// //       'gemsCost': gemsCost,
// //     };
// //   }

// //   double _percent(int value, int totalcount) {
// //     if (totalcount == 0) return 0;
// //     return (value / totalcount) * 100;
// //   }

// //   Widget _caratRow(String title, int count, int totalcount, Color color) {
// //     final percent = _percent(count, totalcount);

// //     return Padding(
// //       padding: const EdgeInsets.symmetric(),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Row(
// //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //             children: [
// //               Text(title,
// //                   style: TextStyle(color: color, fontWeight: FontWeight.bold)),
// //               Text(
// //                 '${count.toStringAsFixed(0)}   •  ${percent.toStringAsFixed(1)}%',
// //                 style: TextStyle(color: color, fontWeight: FontWeight.bold),
// //               ),
// //             ],
// //           ),
// //           const SizedBox(height: 6),
// //           LinearProgressIndicator(
// //             value: percent / 100,
// //             backgroundColor: color.withOpacity(.15),
// //             valueColor: AlwaysStoppedAnimation(color),
// //             minHeight: 8,
// //             borderRadius: BorderRadius.circular(8),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget sectionCard(String title, Widget child) {
// //     return Container(
// //       padding: const EdgeInsets.all(16),
// //       decoration: BoxDecoration(
// //         color: Colors.white.withOpacity(0.9),
// //         borderRadius: BorderRadius.circular(18),
// //         boxShadow: [
// //           BoxShadow(
// //             color: Colors.black.withOpacity(.05),
// //             blurRadius: 8,
// //           ),
// //         ],
// //       ),
// //       child: Column(
// //         crossAxisAlignment: CrossAxisAlignment.start,
// //         children: [
// //           Text(title,
// //               style:
// //                   const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
// //           const SizedBox(height: 12),
// //           child,
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildTotalsCard() {
// //     final totals = _calculateTotals();

// //     return Directionality(
// //       textDirection: TextDirection.rtl,
// //       child: Card(
// //         color: Colors.black,
// //         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
// //         elevation: 4,
// //         margin: const EdgeInsets.only(bottom: 16),
// //         child: Padding(
// //           padding: const EdgeInsets.all(16),
// //           child: Column(
// //             crossAxisAlignment: CrossAxisAlignment.end, // 👈 على اليمين
// //             children: [
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("📊 الإجماليات", "Totals"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontSize: 20,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               const Divider(),
// //               sectionCard(
// //                 'توزيع الاقسام حسب عدد الشرائح',
// //                 Column(
// //                   children: [
// //                     _caratRow(
// //                       'عيار 18',
// //                       totals['carat18Count']!,
// //                       totals['count'],
// //                       Colors.orange,
// //                     ),
// //                     _caratRow(
// //                       'عيار 21',
// //                       totals['carat21Count']!,
// //                       totals['count'],
// //                       Colors.green,
// //                     ),
// //                     _caratRow(
// //                       'عيار 22',
// //                       totals['carat22Count']!,
// //                       totals['count'],
// //                       Colors.blueAccent,
// //                     ),
// //                     _caratRow(
// //                       'سبائك',
// //                       totals['bullionCount']!,
// //                       totals['count'],
// //                       Colors.red,
// //                     ),
// //                     _caratRow(
// //                       'احجار',
// //                       totals['gemsCount']!,
// //                       totals['count'],
// //                       Colors.purple,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //               const Divider(),

// //               // 🟢 الملخص العام
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("📌 الملخص العام", "📌 General Summary"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 18,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               _buildDetailRow(
// //                 Icons.format_list_numbered,
// //                 _t('إجمالي عدد الشرائح', 'Total number of chips'),
// //                 totals['count'].toString(),
// //               ),
// //               _buildDetailRow(
// //                 Icons.scale,
// //                 _t('إجمالي الوزن الكلي', 'Total weight'),
// //                 '${totals['totalWeight'].toStringAsFixed(2)} ${_t('جم', 'g')}',
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي الأجر الكلي', 'Total wage'),
// //                 '${totals['totalWage'].toStringAsFixed(2)}',
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي التكلفة الكلية', 'Total cost'),
// //                 '${totals['totalCost'].toStringAsFixed(2)}',
// //               ),

// //               const Divider(),

// //               // 🟢 عيار 18
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("⭐ عيار 18", "⭐ Carat 18"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               _buildDetailRow(
// //                 Icons.format_list_numbered,
// //                 _t('عدد الشرائح', 'Number of chips'),
// //                 totals['carat18Count'].toString(),
// //               ),
// //               _buildDetailRow(
// //                 Icons.scale,
// //                 _t('إجمالي الوزن', 'Total weight'),
// //                 '${totals['carat18'].toStringAsFixed(2)} ${_t('جم', 'g')}',
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي الأجر', 'Total wage'),
// //                 '${totals['carat18Wage'].toStringAsFixed(2)}',
// //               ),

// //               const Divider(),

// //               // 🟢 عيار 21
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("⭐ عيار 21", "⭐ Carat 21"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               _buildDetailRow(
// //                 Icons.format_list_numbered,
// //                 _t('عدد الشرائح', 'Number of chips'),
// //                 totals['carat21Count'].toString(),
// //               ),
// //               _buildDetailRow(
// //                 Icons.scale,
// //                 _t('إجمالي الوزن', 'Total weight'),
// //                 '${totals['carat21'].toStringAsFixed(2)} ${_t('جم', 'g')}',
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي الأجر', 'Total wage'),
// //                 '${totals['carat21Wage'].toStringAsFixed(2)}',
// //               ),

// //               const Divider(),

// //               // 🟢 عيار 22
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("⭐ عيار 22", "⭐ Carat 22"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               _buildDetailRow(
// //                 Icons.format_list_numbered,
// //                 _t('عدد الشرائح', 'Number of chips'),
// //                 totals['carat22Count'].toString(),
// //               ),
// //               _buildDetailRow(
// //                 Icons.scale,
// //                 _t('إجمالي الوزن', 'Total weight'),
// //                 '${totals['carat22'].toStringAsFixed(2)} ${_t('جم', 'g')}',
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي الأجر', 'Total wage'),
// //                 '${totals['carat22Wage'].toStringAsFixed(2)}',
// //               ),

// //               const Divider(),

// //               // 🟢 السبائك
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("🏅 السبائك", "🏅 Bullions"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               _buildDetailRow(
// //                 Icons.format_list_numbered,
// //                 _t('عدد الشرائح', 'Number of chips'),
// //                 totals['bullionCount'].toString(),
// //               ),
// //               _buildDetailRow(
// //                 Icons.scale,
// //                 _t('إجمالي الوزن', 'Total weight'),
// //                 '${totals['bullionWeight'].toStringAsFixed(2)} ${_t('جم', 'g')}',
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي الأجر', 'Total wage'),
// //                 '${totals['bullionWage'].toStringAsFixed(2)}',
// //               ),

// //               const Divider(),

// //               // 🟢 الأحجار
// //               SizedBox(
// //                 width: double.infinity,
// //                 child: Text(
// //                   _t("💎 الأحجار", "💎 Gems"),
// //                   textAlign: TextAlign.right,
// //                   style: const TextStyle(
// //                     fontWeight: FontWeight.bold,
// //                     fontSize: 16,
// //                     color: Colors.white,
// //                   ),
// //                 ),
// //               ),

// //               _buildDetailRow(
// //                 Icons.format_list_numbered,
// //                 _t('عدد الشرائح (أحجار)', 'Number of chips (Gems)'),
// //                 totals['gemsCount'].toString(),
// //               ),
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('إجمالي التكلفة', 'Total cost'),
// //                 '${totals['gemsCost'].toStringAsFixed(2)}',
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }

// //   Widget _buildItemDetailsCard() {
// //     return Expanded(
// //       child: ListView(
// //         children: [
// //           _buildTotalsCard(), // ✅ يظهر في الأول
// //           ...epcs.where((epc) => itemsData[epc] != null).map((epc) {
// //             final itemData = itemsData[epc]!;
// //             return Card(
// //               color: Colors.black,
// //               margin: const EdgeInsets.only(bottom: 12),
// //               shape: RoundedRectangleBorder(
// //                 borderRadius: BorderRadius.circular(12),
// //               ),
// //               elevation: 3,
// //               child: Padding(
// //                 padding: const EdgeInsets.all(16),
// //                 child: Column(
// //                   crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Row(
// //                       children: [
// //                         const Icon(Icons.qr_code, color: Color(0xFFD4AF37)),
// //                         const SizedBox(width: 8),
// //                         Expanded(
// //                           child: Text(
// //                             'EPC: $epc',
// //                             style: const TextStyle(
// //                               color: Colors.white,
// //                               fontSize: 16,
// //                               fontWeight: FontWeight.bold,
// //                             ),
// //                           ),
// //                         ),
// //                         IconButton(
// //                           icon: const Icon(Icons.clear, color: Colors.red),
// //                           onPressed: () {
// //                             setState(() {
// //                               epcs.remove(epc);
// //                               itemsData.remove(epc);
// //                             });
// //                             _persistDraft();
// //                           },
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 12),
// //                     _buildItemDetails(itemData),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           }),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildCodeWithImages(
// //     BuildContext context,
// //     Map<String, dynamic> payload,
// //     String epcHex,
// //   ) {
// //     if (payload['qrCode'] == null) {
// //       return _buildDetailRow(
// //         Icons.qr_code_2,
// //         _t('الكود', 'Code'),
// //         _t('غير محدد', 'Not specified'),
// //       );
// //     }

// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 8),
// //       child: Row(
// //         crossAxisAlignment: CrossAxisAlignment.center,
// //         children: [
// //           // QR أو Barcode
// //           Container(
// //             padding: const EdgeInsets.all(6),
// //             decoration: BoxDecoration(
// //               color: Colors.white,
// //               borderRadius: BorderRadius.circular(8),
// //             ),
// //             child: payload['showQr'] == true
// //                 ? QrImageView(
// //                     data: payload['qrCode'],
// //                     version: QrVersions.auto,
// //                     size: 90,
// //                   )
// //                 : BarcodeWidget(
// //                     barcode: Barcode.code128(),
// //                     data: payload['qrCode'],
// //                     width: 120,
// //                     height: 45,
// //                   ),
// //           ),

// //           const SizedBox(width: 16),

// //           // زرار عرض الصور
// //           GestureDetector(
// //             onTap: () async {
// //               final uid = FirebaseAuth.instance.currentUser!.uid;
// //               final storageRef = FirebaseStorage.instance
// //                   .ref()
// //                   .child('images')
// //                   .child('users')
// //                   .child(uid)
// //                   .child(epcHex.toUpperCase());

// //               try {
// //                 final result = await storageRef.listAll();
// //                 if (result.items.isEmpty) {
// //                   ScaffoldMessenger.of(context).showSnackBar(
// //                     SnackBar(
// //                       content:
// //                           Text(_t('لا يوجد صور محفوظة', 'No saved images')),
// //                     ),
// //                   );
// //                   return;
// //                 }

// //                 final urls = await Future.wait(
// //                   result.items.map((e) => e.getDownloadURL()),
// //                 );

// //                 showDialog(
// //                   context: context,
// //                   builder: (_) => Dialog(
// //                     child: Column(
// //                       mainAxisSize: MainAxisSize.min,
// //                       children: [
// //                         Padding(
// //                           padding: const EdgeInsets.all(8),
// //                           child: Text(
// //                             _t('صور الشريحة', 'Chip Images'),
// //                             style: const TextStyle(fontWeight: FontWeight.bold),
// //                           ),
// //                         ),
// //                         SizedBox(
// //                           height: 300,
// //                           child: ListView.builder(
// //                             scrollDirection: Axis.horizontal,
// //                             itemCount: urls.length,
// //                             itemBuilder: (_, i) => Padding(
// //                               padding: const EdgeInsets.all(6),
// //                               child: GestureDetector(
// //                                 onTap: () {
// //                                   showDialog(
// //                                     context: context,
// //                                     barrierColor: Colors.black.withOpacity(0.9),
// //                                     builder: (_) => GestureDetector(
// //                                       onTap: () => Navigator.pop(context),
// //                                       child: Dialog(
// //                                         backgroundColor: Colors.transparent,
// //                                         insetPadding: const EdgeInsets.all(10),
// //                                         child: InteractiveViewer(
// //                                           minScale: 0.8,
// //                                           maxScale: 4,
// //                                           child: Image.network(urls[i],
// //                                               fit: BoxFit.contain),
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   );
// //                                 },
// //                                 child: ClipRRect(
// //                                   borderRadius: BorderRadius.circular(8),
// //                                   child: Image.network(
// //                                     urls[i],
// //                                     width: 250,
// //                                     fit: BoxFit.cover,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                         TextButton(
// //                           onPressed: () => Navigator.pop(context),
// //                           child: Text(_t('إغلاق', 'Close')),
// //                         )
// //                       ],
// //                     ),
// //                   ),
// //                 );
// //               } catch (e) {
// //                 ScaffoldMessenger.of(context).showSnackBar(
// //                   SnackBar(
// //                     content:
// //                         Text(_t('فشل تحميل الصور', 'Failed to load images')),
// //                   ),
// //                 );
// //               }
// //             },
// //             child: Column(
// //               mainAxisSize: MainAxisSize.min,
// //               children: [
// //                 Container(
// //                   padding: const EdgeInsets.all(12),
// //                   decoration: BoxDecoration(
// //                     color: Colors.grey.withOpacity(0.25),
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: const Icon(Icons.image, color: Colors.white, size: 28),
// //                 ),
// //                 const SizedBox(height: 6),
// //                 Text(
// //                   _t('عرض الصور', 'View Images'),
// //                   style: const TextStyle(
// //                       color: Colors.white, fontWeight: FontWeight.bold),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildItemDetails(Map<String, dynamic> itemData) {
// //     final payload = (itemData['payload'] as Map<String, dynamic>?) ?? {};
// //     final category = itemData['category'] as String?;

// //     if (category == 'gold') {
// //       return Directionality(
// //         textDirection: TextDirection.rtl,
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildDetailRow(Icons.workspace_premium, _t('التصنيف', 'Category'),
// //                 _t('ذهب', 'Gold')),
// //             _buildDetailRow(
// //                 Icons.grade,
// //                 _t('العيار', 'Carat'),
// //                 payload['carat']?.toString() ??
// //                     _t('غير محدد', 'Not specified')),
// //             _buildDetailRow(
// //                 Icons.scale,
// //                 _t('الوزن', 'Weight'),
// //                 payload['weight'] != null
// //                     ? '${payload['weight']} جم'
// //                     : _t('غير محدد', 'Not specified')),
// //             if (payload['wage'] != null)
// //               _buildDetailRow(Icons.attach_money, _t('الأجر', 'Wage'),
// //                   payload['wage'].toString()),
// //             if (payload['size'] != null)
// //               _buildDetailRow(
// //                 Icons.photo_size_select_small_sharp,
// //                 _t('المقاس', 'size'),
// //                 payload['size'].toString(),
// //               ),
// //             _buildDetailRow(
// //                 Icons.qr_code_2,
// //                 _t('الكود', 'Code'),
// //                 payload['qrCode']?.toString() ??
// //                     _t('غير محدد', 'Not specified')),
// //             _buildCodeWithImages(context, payload, itemData['epcHex']),
// //           ],
// //         ),
// //       );
// //     } else if (category == 'gem') {
// //       return Directionality(
// //         textDirection: TextDirection.rtl,
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildDetailRow(
// //               Icons.diamond,
// //               _t('التصنيف', 'Category'),
// //               _t('أحجار كريمة', 'Gemstones'),
// //             ),
// //             _buildDetailRow(
// //               Icons.auto_awesome,
// //               _t('نوع الحجر', 'Stone Type'),
// //               payload['type']?.toString() ?? _t('غير محدد', 'Not specified'),
// //             ),
// //             _buildDetailRow(
// //               Icons.attach_money,
// //               _t('التكلفة', 'Cost'),
// //               payload['cost']?.toString() ?? _t('غير محدد', 'Not specified'),
// //             ),
// //             _buildDetailRow(
// //               Icons.qr_code_2,
// //               _t('الكود', 'Code'),
// //               payload['qrCode']?.toString() ?? _t('غير محدد', 'Not specified'),
// //             ),
// //             _buildCodeWithImages(context, payload, itemData['epcHex']),
// //           ],
// //         ),
// //       );
// //     } else if (category == 'scrap') {
// //       return Directionality(
// //         textDirection: TextDirection.rtl,
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildDetailRow(
// //               Icons.recycling,
// //               _t('التصنيف', 'Category'),
// //               _t('كسر', 'Scrap'),
// //             ),
// //             _buildDetailRow(
// //               Icons.grade,
// //               _t('العيار', 'Carat'),
// //               payload['carat']?.toString() ?? _t('غير محدد', 'Not specified'),
// //             ),
// //             _buildDetailRow(
// //               Icons.scale,
// //               _t('الوزن', 'Weight'),
// //               payload['weight'] != null
// //                   ? '${payload['weight']} g'
// //                   : _t('غير محدد', 'Not specified'),
// //             ),
// //             if (payload['wage'] != null)
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('الأجر', 'Wage'),
// //                 payload['wage'].toString(),
// //               ),
// //             _buildDetailRow(
// //               Icons.qr_code_2,
// //               _t('الكود', 'Code'),
// //               payload['qrCode']?.toString() ?? _t('غير محدد', 'Not specified'),
// //             ),
// //             _buildCodeWithImages(context, payload, itemData['epcHex']),
// //           ],
// //         ),
// //       );
// //     } else if (category == 'bullion') {
// //       return Directionality(
// //         textDirection: TextDirection.rtl,
// //         child: Column(
// //           crossAxisAlignment: CrossAxisAlignment.start,
// //           children: [
// //             _buildDetailRow(
// //               Icons.workspace_premium,
// //               _t('التصنيف', 'Category'),
// //               _t('سبائك', 'Bullion'),
// //             ),
// //             _buildDetailRow(
// //               Icons.scale,
// //               _t('الوزن', 'Weight'),
// //               payload['weight'] != null
// //                   ? '${payload['weight']} g'
// //                   : _t('غير محدد', 'Not specified'),
// //             ),
// //             if (payload['wage'] != null)
// //               _buildDetailRow(
// //                 Icons.attach_money,
// //                 _t('الأجر', 'Wage'),
// //                 payload['wage'].toString(),
// //               ),
// //             _buildDetailRow(
// //               Icons.qr_code_2,
// //               _t('الكود', 'Code'),
// //               payload['qrCode']?.toString() ?? _t('غير محدد', 'Not specified'),
// //             ),
// //             _buildCodeWithImages(context, payload, itemData['epcHex']),
// //           ],
// //         ),
// //       );
// //     }

// //     return Text(
// //       _t('تفاصيل غير متوفرة', 'Details not available'),
// //       style: const TextStyle(color: Colors.grey),
// //     );
// //   }

// //   Widget _buildDetailRow(IconData icon, String label, String value) {
// //     return Padding(
// //       padding: const EdgeInsets.symmetric(vertical: 4),
// //       child: Row(
// //         children: [
// //           Icon(icon, size: 16, color: const Color(0xFFD4AF37)),
// //           const SizedBox(width: 8),
// //           Text('$label: ',
// //               style: const TextStyle(
// //                   fontWeight: FontWeight.bold,
// //                   fontSize: 15,
// //                   color: Colors.white)),
// //           Expanded(
// //               child: Text(value,
// //                   style: const TextStyle(
// //                       fontWeight: FontWeight.w600,
// //                       fontSize: 15,
// //                       color: Colors.white))),
// //         ],
// //       ),
// //     );
// //   }

// //   void _showMsg(String text, bool success) {
// //     setState(() {
// //       msg = success ? '✅ $text' : '❌ $text';
// //     });
// //     // اختفاء الرسالة بعد 4 ثواني
// //     Future.delayed(const Duration(seconds: 4), () {
// //       if (mounted) setState(() => msg = null);
// //     });
// //   }

// //   void _showManualEpcDialog() {
// //     final controller = TextEditingController();

// //     showDialog(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         title: Text(_t("إدخال الشريحة يدويًا", "Enter Tag Manually")),
// //         content: TextField(
// //           controller: controller,
// //           decoration: InputDecoration(
// //             labelText: _t("رقم الشريحة (EPC)", "Tag EPC"),
// //           ),
// //         ),
// //         actions: [
// //           TextButton(
// //             onPressed: () => Navigator.pop(ctx),
// //             child: Text(_t("إلغاء", "Cancel")),
// //           ),
// //           ElevatedButton(
// //             onPressed: () {
// //               Navigator.pop(ctx);
// //               _addEpc(controller.text);
// //             },
// //             child: Text(_t("إضافة", "Add")),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   void _addEpc(String epc) async {
// //     //epc = epc.trim().toUpperCase();

// //     if (epc.isEmpty) return;

// //     final result = await FS.epcandcode(epc);
// //     print(epcs);

// //     if (epcs.contains(epc) &&
// //             epcs.contains(epc.trim().toUpperCase()) &&
// //             epcs.contains(result?['epcHex']) ||
// //         epcs.contains(result?['qrCode'])) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(
// //             content: Text(_t("تمت اضافة الشريحة من قبل", "Tag already added"))),
// //       );
// //       return;
// //     }

// //     if (!epcs.contains(epc)) {
// //       setState(() {
// //         epcs.add(epc);
// //       });
// //       await _persistDraft();

// //       final itemData = await FS.findItemByEpc(epc);
// //       if (!mounted) return;
// //       setState(() {
// //         itemsData[epc] = itemData;
// //       });
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],
// //       appBar: AppBar(
// //         title: Text(_t('الجرد', 'Inventory')),
// //         backgroundColor: const Color(0xFFD4AF37),
// //         /*actions: [
// //           IconButton(
// //             icon: const Icon(Icons.tune),
// //             tooltip: _t('قوة القارئ', 'Reader Power'),
// //             onPressed: _showPowerSheet,
// //           ),
// //         ],*/
// //         elevation: 2,
// //         shape: const RoundedRectangleBorder(
// //           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
// //         ),
// //       ),
// //       floatingActionButton: FloatingActionButton(
// //         backgroundColor: const Color(0xFFD4AF37),
// //         tooltip: _t("إدخال شريحة يدوي", "Manual Tag"),
// //         onPressed: _showManualEpcDialog,
// //         child: const Icon(Icons.add),
// //       ),
// //       body: Padding(
// //         padding: const EdgeInsets.all(16),
// //         child: Column(
// //           children: [
// //             if (msg != null)
// //               Padding(
// //                 padding: const EdgeInsets.only(bottom: 12),
// //                 child: Text(
// //                   msg!,
// //                   style: const TextStyle(
// //                     color: Colors.green,
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.w600,
// //                   ),
// //                 ),
// //               ),
// //             Row(
// //               mainAxisAlignment:
// //                   MainAxisAlignment.end, // يخلي النص دايمًا في اليمين
// //               children: [
// //                 if (busy)
// //                   Row(
// //                     children: [
// //                       SizedBox(
// //                         width: 100,
// //                         child: LinearProgressIndicator(
// //                           value: saveProgress,
// //                           backgroundColor: Colors.grey[300],
// //                           color: Colors.green,
// //                           minHeight: 6,
// //                           borderRadius: BorderRadius.circular(8),
// //                         ),
// //                       ),
// //                       const SizedBox(width: 8),
// //                       Text(
// //                         '${(saveProgress * 100).toStringAsFixed(0)}%',
// //                         style: const TextStyle(
// //                           color: Colors.green,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                       const SizedBox(width: 16), // مسافة بسيطة قبل العداد
// //                     ],
// //                   ),
// //                 Text(
// //                   "${_t("العناصر المسجلة مسبقا", "Previously registered items")}: $itemsCount",
// //                   style: const TextStyle(
// //                     fontSize: 18,
// //                     fontWeight: FontWeight.bold,
// //                     color: Colors.black87,
// //                   ),
// //                 ),
// //               ],
// //             ),
// //             _buildItemDetailsCard(),
// //             const SizedBox(height: 8),
// //             ElevatedButton.icon(
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: Colors.red,
// //                 minimumSize: const Size.fromHeight(45),
// //                 shape: RoundedRectangleBorder(
// //                   borderRadius: BorderRadius.circular(12),
// //                 ),
// //               ),
// //               icon: const Icon(Icons.warning, color: Colors.white),
// //               label: const Text(
// //                 "عرض المفقود",
// //                 style: TextStyle(color: Colors.white),
// //               ),
// //               onPressed: () {
// //                 _calculateMissingItems();

// //                 if (missingByDepartment.isEmpty) {
// //                   _showNoMissingDialog();
// //                 } else {
// //                   _showMissingDialog();
// //                 }
// //               },
// //             ),
// //             const SizedBox(height: 16),
// //             ElevatedButton.icon(
// //               style: ElevatedButton.styleFrom(
// //                 backgroundColor: Colors.green,
// //                 minimumSize: const Size.fromHeight(50),
// //                 shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12)),
// //               ),
// //               icon: const Icon(Icons.save, color: Colors.white),
// //               onPressed: busy ? null : _saveInventory,
// //               label: Text(
// //                 busy
// //                     ? _t("جارٍ الحفظ...", "Saving...")
// //                     : _t("حفظ في الجرد", "Save Inventory"),
// //                 style: const TextStyle(fontSize: 16, color: Colors.white),
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }
// import 'dart:async';
// import 'package:flutter/material.dart';
// import '../services/seuic_uhf_service.dart';
// import '../services/firestore_service.dart';
// import 'package:wakelock_plus/wakelock_plus.dart';
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'dart:ui' as ui;
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:barcode_widget/barcode_widget.dart';

// class InventoryPage extends StatefulWidget {
//   const InventoryPage({super.key});
//   @override
//   State<InventoryPage> createState() => _InventoryPageState();
// }

// class _InventoryPageState extends State<InventoryPage> {
//   final List<String> epcs = [];
//   final Map<String, Map<String, dynamic>> itemsData = {};
//   Map<String, Map<String, dynamic>> tagsLookup = {};

//   bool isReading = false;
//   bool busy = false;
//   bool loadingTags = true;
//   int loadedTagsCount = 0;
//   String? msg;
//   StreamSubscription<String>? _tagSubscription;
//   int itemsCount = 0;
//   double saveProgress = 0.0;
//   int savedCount = 0;
//   String _lang = 'ar';
//   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
//   int _readerPower = 26;
//   int _tempPower = 26;

//   Timer? _uiUpdateTimer;
//   Timer? _persistTimer;
//   final Set<String> _pendingEpcs = {};

//   // ✅ كاش للإجماليات
//   Map<String, dynamic>? _cachedTotals;
//   bool _totalsDirty = true;

//   String _searchQuery = '';
//   final TextEditingController _searchCtrl = TextEditingController();

//   String get _draftKey {
//     final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
//     return 'inventory_page_draft_$uid';
//   }

//   @override
//   void initState() {
//     super.initState();
//     _loadLanguage();
//     _loadItemsCount();
//     GetAllEpcAndQr();

//     _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
//       if (!mounted) return;
//       if (_pendingEpcs.isNotEmpty) {
//         setState(() {
//           epcs.addAll(_pendingEpcs);
//           _pendingEpcs.clear();
//           _totalsDirty = true;
//         });
//         _schedulePersist();
//       }
//     });

//     _tagSubscription = SeuicUhfService.tagStream.listen((tag) async {
//       if (!mounted) return;
//       final tags =
//           tag.split("ENTER").where((t) => t.trim().isNotEmpty).toList();
//       for (final raw in tags) {
//         final epc = raw;
//         final result = tagsLookup[epc.toUpperCase()];
//         if (result == null) continue;

//         if (!epcs.contains(epc) &&
//             !epcs.contains(result['epcHex']) &&
//             !epcs.contains(result['qrCode'])) {
//           _pendingEpcs.add(epc);
//           itemsData[epc] = result;
//           _totalsDirty = true;
//         }
//       }
//     });

//     SeuicUhfService.open();
//   }

//   void _schedulePersist() {
//     _persistTimer?.cancel();
//     _persistTimer = Timer(const Duration(seconds: 2), _persistDraft);
//   }

//   Future<void> GetAllEpcAndQr() async {
//     setState(() {
//       loadingTags = true;
//       loadedTagsCount = 0;
//     });

//     final allTags = await FS.getAllEpcAndQr();
//     final newLookup = <String, Map<String, dynamic>>{};
//     for (var item in allTags) {
//       final epc = item['epcHex']?.toString().toUpperCase();
//       final qr = item['qrCode']?.toString().toUpperCase();
//       if (epc != null) newLookup[epc] = item;
//       if (qr != null) newLookup[qr] = item;
//     }

//     tagsLookup = newLookup;

//     if (!mounted) return;
//     setState(() {
//       loadedTagsCount = allTags.length;
//       loadingTags = false;
//     });
//     await _restoreDraft();
//   }

//   Future<void> _persistDraft() async {
//     final prefs = await SharedPreferences.getInstance();
//     final draftEpcs = {...epcs, ..._pendingEpcs}.toList();
//     if (draftEpcs.isEmpty) {
//       await prefs.remove(_draftKey);
//       return;
//     }
//     await prefs.setString(_draftKey, jsonEncode(draftEpcs));
//   }

//   Future<void> _restoreDraft() async {
//     final prefs = await SharedPreferences.getInstance();
//     final raw = prefs.getString(_draftKey);
//     if (raw == null || !mounted) return;
//     try {
//       final savedEpcs = (jsonDecode(raw) as List).map((e) => e.toString());
//       setState(() {
//         for (final savedEpc in savedEpcs) {
//           final item = tagsLookup[savedEpc.toUpperCase()];
//           if (item == null) continue;
//           final epc = item['epcHex']?.toString() ?? savedEpc;
//           if (!epcs.contains(epc)) epcs.add(epc);
//           itemsData[epc] = item;
//         }
//         _totalsDirty = true;
//       });
//     } catch (_) {
//       await prefs.remove(_draftKey);
//     }
//   }

//   Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

//   void _calculateMissingItems() {
//     missingByDepartment.clear();
//     final scannedUpper = itemsData.keys.map((e) => e.toUpperCase()).toSet();

//     // ✅ Set عشان نمنع تكرار الشرائح (لأن العنصر متخزن مرتين: EPC و QR)
//     final seenEpcs = <String>{};

//     for (var item in tagsLookup.values) {
//       final epc = item['epcHex']?.toString().toUpperCase();
//       if (epc == null) continue;

//       // لو الشريحة دي اتعدت قبل كده نتخطاها
//       if (seenEpcs.contains(epc)) continue;
//       seenEpcs.add(epc);

//       final payload = item['payload'] as Map<String, dynamic>?;
//       if (payload == null) continue;
//       final QR = payload['qrCode']?.toString().toUpperCase();

//       final kind = payload['kind']?.toString();
//       final type = payload['type']?.toString();
//       final category = item['category']?.toString().toLowerCase();

//       String? department;
//       if (category == 'bullion') {
//         department = 'سبائك';
//       } else if (kind != null) {
//         department = kind;
//       } else if (type != null) {
//         department = type;
//       }
//       if (department == null) continue;

//       final isScanned = scannedUpper.contains(epc) ||
//           (QR != null && scannedUpper.contains(QR));

//       if (!isScanned) {
//         missingByDepartment.putIfAbsent(department, () => []);
//         missingByDepartment[department]!.add(item);
//       }
//     }
//   }

//   // void _calculateMissingItems() {
//   //   missingByDepartment.clear();
//   //   final scannedUpper = itemsData.keys.map((e) => e.toUpperCase()).toSet();

//   //   for (var item in tagsLookup.values) {
//   //     final epc = item['epcHex']?.toString().toUpperCase();
//   //     if (epc == null) continue;

//   //     final payload = item['payload'] as Map<String, dynamic>?;
//   //     if (payload == null) continue;
//   //     final QR = payload['qrCode']?.toString().toUpperCase();

//   //     final kind = payload['kind']?.toString();
//   //     final type = payload['type']?.toString();
//   //     final category = item['category']?.toString().toLowerCase();

//   //     String? department;
//   //     if (category == 'bullion') {
//   //       department = 'سبائك';
//   //     } else if (kind != null) {
//   //       department = kind;
//   //     } else if (type != null) {
//   //       department = type;
//   //     }
//   //     if (department == null) continue;

//   //     final isScanned = scannedUpper.contains(epc) ||
//   //         (QR != null && scannedUpper.contains(QR));
//   //     if (!isScanned) {
//   //       missingByDepartment.putIfAbsent(department, () => []);
//   //       missingByDepartment[department]!.add(item);
//   //     }
//   //   }
//   // }

//   void _showMissingDialog() {
//     // ✅ نفلطح البيانات لـ ListView.builder
//     final flatList = <Map<String, dynamic>>[];
//     missingByDepartment.forEach((dept, items) {
//       flatList.add({'type': 'header', 'dept': dept, 'count': items.length});
//       for (final item in items) {
//         flatList.add({'type': 'item', 'data': item});
//       }
//     });

//     showDialog(
//       context: context,
//       builder: (_) => Directionality(
//         textDirection: TextDirection.rtl,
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
//                     color: Color(0xFFD4AF37),
//                     borderRadius:
//                         BorderRadius.vertical(top: Radius.circular(16)),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.warning_amber_rounded,
//                           color: Colors.white),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           _t('العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
//                               'Missing Items (${flatList.where((e) => e['type'] == 'item').length})'),
//                           style: const TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.bold,
//                               fontSize: 16),
//                         ),
//                       ),
//                       IconButton(
//                         icon: const Icon(Icons.close, color: Colors.white),
//                         onPressed: () => Navigator.pop(context),
//                       ),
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
//                               Text(
//                                 '${row['dept']} (${row['count']})',
//                                 style: const TextStyle(
//                                     fontSize: 15,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.red),
//                               ),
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
//         title: Text(
//           item['epcHex']?.toString() ?? '-',
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
//         ),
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
//     if (epcHex == null) return;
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
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(_t('لا يوجد صور محفوظة', 'No saved images'))),
//         );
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
//                   height: 400,
//                   child: ListView.builder(
//                     scrollDirection: Axis.horizontal,
//                     itemCount: urls.length,
//                     itemBuilder: (_, i) => Padding(
//                       padding: const EdgeInsets.all(4),
//                       child: Image.network(urls[i]),
//                     ),
//                   ),
//                 ),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text("إغلاق"),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("فشل تحميل الصور")),
//       );
//     }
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
//             onPressed: () => Navigator.pop(context),
//             child: const Text("حسناً"),
//           )
//         ],
//       ),
//     );
//   }

//   Future<void> _loadLanguage() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
//   }

//   @override
//   void dispose() {
//     _tagSubscription?.cancel();
//     _uiUpdateTimer?.cancel();
//     _persistTimer?.cancel();
//     _searchCtrl.dispose();
//     super.dispose();
//   }

//   Future<void> _loadItemsCount() async {
//     final count = await FS.getItemsCount();
//     if (!mounted) return;
//     setState(() => itemsCount = count);
//   }

//   Future<void> _saveInventory() async {
//     if (epcs.isEmpty) {
//       setState(() => msg = _t(
//           'يجب قراءة شريحة واحدة على الأقل', 'At least one chip must be read'));
//       return;
//     }

//     setState(() {
//       busy = true;
//       msg = null;
//       saveProgress = 0.0;
//       savedCount = 0;
//     });
//     await WakelockPlus.enable();

//     try {
//       final total = epcs.length;
//       int done = 0;
//       for (final epc in epcs) {
//         final itemData = itemsData[epc];
//         if (itemData != null && itemData.isNotEmpty) {
//           await FS.upsertInventory(itemData['epcHex'], itemData);
//         }
//         done++;
//         if (!mounted) return;
//         setState(() {
//           savedCount = done;
//           saveProgress = done / total;
//         });
//       }
//       setState(() {
//         msg = _t('تم حفظ عملية جرد بنجاح', 'Inventory saved successfully');
//         epcs.clear();
//         itemsData.clear();
//         saveProgress = 1.0;
//         _totalsDirty = true;
//       });
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove(_draftKey);
//       _loadItemsCount();
//     } catch (e) {
//       if (mounted) {
//         setState(() => msg = _t('فشل الحفظ: $e', 'Save failed: $e'));
//       }
//     } finally {
//       await WakelockPlus.disable();
//       if (mounted) setState(() => busy = false);
//     }
//   }

//   // ✅ caching
//   Map<String, dynamic> _calculateTotals() {
//     if (!_totalsDirty && _cachedTotals != null) return _cachedTotals!;

//     double totalWeight = 0, totalWage = 0, totalCost = 0;
//     double bullionWeight = 0, bullionWage = 0;
//     int bullionCount = 0;
//     double carat18 = 0, carat18Wage = 0;
//     int carat18Count = 0;
//     double carat21 = 0, carat21Wage = 0;
//     int carat21Count = 0;
//     double carat22 = 0, carat22Wage = 0;
//     int carat22Count = 0;
//     double scrapWeight = 0, scrapWage = 0;
//     int scrapCount = 0;
//     int gemsCount = 0;
//     double gemsCost = 0;

//     for (var item in itemsData.values) {
//       if (item == null) continue;
//       final payload = (item['payload'] as Map<String, dynamic>?) ?? {};
//       final category = item['category'] as String?;

//       if (category == 'gold') {
//         final weight = (payload['weight'] ?? 0).toDouble();
//         final wage = (payload['wage'] ?? 0).toDouble();
//         final carat = payload['carat']?.toString();
//         totalWeight += weight;
//         totalWage += wage;
//         if (carat == '18') {
//           carat18 += weight;
//           carat18Wage += wage;
//           carat18Count++;
//         }
//         if (carat == '21') {
//           carat21 += weight;
//           carat21Wage += wage;
//           carat21Count++;
//         }
//         if (carat == '22') {
//           carat22 += weight;
//           carat22Wage += wage;
//           carat22Count++;
//         }
//       } else if (category == 'gem') {
//         final cost = (payload['cost'] ?? 0).toDouble();
//         totalCost += cost;
//         gemsCost += cost;
//         gemsCount++;
//       } else if (category == 'scrap') {
//         final weight = (payload['weight'] ?? 0).toDouble();
//         final wage = (payload['wage'] ?? 0).toDouble();
//         scrapWeight += weight;
//         scrapWage += wage;
//         scrapCount++;
//         totalWeight += weight;
//       } else if (category == 'bullion') {
//         final weight = (payload['weight'] ?? 0).toDouble();
//         final wage = (payload['wage'] ?? 0).toDouble();
//         totalWeight += weight;
//         totalWage += wage;
//         bullionWeight += weight;
//         bullionWage += wage;
//         bullionCount++;
//       }
//     }

//     final result = {
//       'count': itemsData.values.where((item) => item != null).length,
//       'totalWeight': totalWeight,
//       'totalWage': totalWage,
//       'totalCost': totalCost,
//       'bullionWeight': bullionWeight,
//       'bullionWage': bullionWage,
//       'bullionCount': bullionCount,
//       'carat18': carat18,
//       'carat18Wage': carat18Wage,
//       'carat18Count': carat18Count,
//       'carat21': carat21,
//       'carat21Wage': carat21Wage,
//       'carat21Count': carat21Count,
//       'carat22': carat22,
//       'carat22Wage': carat22Wage,
//       'carat22Count': carat22Count,
//       'scrapWeight': scrapWeight,
//       'scrapWage': scrapWage,
//       'scrapCount': scrapCount,
//       'gemsCount': gemsCount,
//       'gemsCost': gemsCost,
//     };
//     _cachedTotals = result;
//     _totalsDirty = false;
//     return result;
//   }

//   double _percent(int value, int totalcount) {
//     if (totalcount == 0) return 0;
//     return (value / totalcount) * 100;
//   }

//   Widget _caratRow(String title, int count, int totalcount, Color color) {
//     final percent = _percent(count, totalcount);
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(title,
//                   style: TextStyle(color: color, fontWeight: FontWeight.bold)),
//               Text(
//                 '${count.toStringAsFixed(0)}  •  ${percent.toStringAsFixed(1)}%',
//                 style: TextStyle(color: color, fontWeight: FontWeight.bold),
//               ),
//             ],
//           ),
//           const SizedBox(height: 6),
//           LinearProgressIndicator(
//             value: percent / 100,
//             backgroundColor: color.withOpacity(.15),
//             valueColor: AlwaysStoppedAnimation(color),
//             minHeight: 6,
//             borderRadius: BorderRadius.circular(8),
//           ),
//         ],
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

//   // ✅ Totals كـ ExpansionTile لتوفير المساحة
//   Widget _buildTotalsCard() {
//     final totals = _calculateTotals();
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
//                 _t('📊 الإجماليات', '📊 Totals'),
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
//                             _t('إجمالي الشرائح', 'Total Chips'),
//                             totals['count'].toString()),
//                         _buildDetailRow(
//                             Icons.scale,
//                             _t('إجمالي الوزن', 'Total Weight'),
//                             '${totals['totalWeight'].toStringAsFixed(2)} ${_t('جم', 'g')}'),
//                         _buildDetailRow(
//                             Icons.attach_money,
//                             _t('إجمالي الأجر', 'Total Wage'),
//                             totals['totalWage'].toStringAsFixed(2)),
//                         _buildDetailRow(
//                             Icons.attach_money,
//                             _t('إجمالي التكلفة', 'Total Cost'),
//                             totals['totalCost'].toStringAsFixed(2)),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 12),
//                   _caratRow('عيار 18', totals['carat18Count']!, totals['count'],
//                       Colors.orange),
//                   _caratRow('عيار 21', totals['carat21Count']!, totals['count'],
//                       Colors.green),
//                   _caratRow('عيار 22', totals['carat22Count']!, totals['count'],
//                       Colors.blueAccent),
//                   _caratRow('سبائك', totals['bullionCount']!, totals['count'],
//                       Colors.red),
//                   _caratRow('احجار', totals['gemsCount']!, totals['count'],
//                       Colors.purple),
//                   const SizedBox(height: 12),
//                   _buildDeptBreakdown('⭐ عيار 18', [
//                     [_t('عدد', 'Count'), totals['carat18Count'].toString()],
//                     [
//                       _t('وزن', 'Weight'),
//                       '${totals['carat18'].toStringAsFixed(2)} ${_t('جم', 'g')}'
//                     ],
//                     [
//                       _t('أجر', 'Wage'),
//                       totals['carat18Wage'].toStringAsFixed(2)
//                     ],
//                   ]),
//                   _buildDeptBreakdown('⭐ عيار 21', [
//                     [_t('عدد', 'Count'), totals['carat21Count'].toString()],
//                     [
//                       _t('وزن', 'Weight'),
//                       '${totals['carat21'].toStringAsFixed(2)} ${_t('جم', 'g')}'
//                     ],
//                     [
//                       _t('أجر', 'Wage'),
//                       totals['carat21Wage'].toStringAsFixed(2)
//                     ],
//                   ]),
//                   _buildDeptBreakdown('⭐ عيار 22', [
//                     [_t('عدد', 'Count'), totals['carat22Count'].toString()],
//                     [
//                       _t('وزن', 'Weight'),
//                       '${totals['carat22'].toStringAsFixed(2)} ${_t('جم', 'g')}'
//                     ],
//                     [
//                       _t('أجر', 'Wage'),
//                       totals['carat22Wage'].toStringAsFixed(2)
//                     ],
//                   ]),
//                   _buildDeptBreakdown('🏅 سبائك', [
//                     [_t('عدد', 'Count'), totals['bullionCount'].toString()],
//                     [
//                       _t('وزن', 'Weight'),
//                       '${totals['bullionWeight'].toStringAsFixed(2)} ${_t('جم', 'g')}'
//                     ],
//                     [
//                       _t('أجر', 'Wage'),
//                       totals['bullionWage'].toStringAsFixed(2)
//                     ],
//                   ]),
//                   _buildDeptBreakdown('💎 أحجار', [
//                     [_t('عدد', 'Count'), totals['gemsCount'].toString()],
//                     [
//                       _t('تكلفة', 'Cost'),
//                       totals['gemsCost'].toStringAsFixed(2)
//                     ],
//                   ]),
//                 ],
//               ),
//             ),
//           ],
//         ),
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

//   void _showMsg(String text, bool success) {
//     setState(() => msg = success ? '✅ $text' : '❌ $text');
//     Future.delayed(const Duration(seconds: 4), () {
//       if (mounted) setState(() => msg = null);
//     });
//   }

//   void _showManualEpcDialog() {
//     final controller = TextEditingController();
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
//         title: Text(_t("إدخال الشريحة يدويًا", "Enter Tag Manually")),
//         content: TextField(
//           controller: controller,
//           decoration: InputDecoration(
//             labelText: _t("رقم الشريحة (EPC)", "Tag EPC"),
//             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: Text(_t("إلغاء", "Cancel")),
//           ),
//           ElevatedButton(
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFFD4AF37),
//             ),
//             onPressed: () {
//               Navigator.pop(ctx);
//               _addEpc(controller.text);
//             },
//             child: Text(_t("إضافة", "Add")),
//           ),
//         ],
//       ),
//     );
//   }

//   void _addEpc(String epc) async {
//     if (epc.trim().isEmpty) return;
//     final epcUpper = epc.trim().toUpperCase();

//     final alreadyExists = epcs.any((e) =>
//         e.toUpperCase() == epcUpper ||
//         e.toUpperCase() ==
//             (itemsData[e]?['epcHex']?.toString().toUpperCase() ?? '') ||
//         e.toUpperCase() ==
//             (itemsData[e]?['qrCode']?.toString().toUpperCase() ?? ''));

//     if (alreadyExists) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//             content: Text(_t("تمت اضافة الشريحة من قبل", "Tag already added"))),
//       );
//       return;
//     }

//     setState(() {
//       epcs.add(epc);
//       _totalsDirty = true;
//     });
//     await _persistDraft();

//     final itemData = await FS.findItemByEpc(epc);
//     if (!mounted) return;

//     // ✅ الحل: نتحقق من null قبل الإضافة
//     if (itemData == null) {
//       setState(() {
//         epcs.remove(epc); // نشيلها لأنها مش موجودة في الداتابيز
//         _totalsDirty = true;
//       });
//       await _persistDraft();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(_t(
//               "الشريحة غير مسجلة في النظام", "Tag not registered in system")),
//           backgroundColor: Colors.red,
//         ),
//       );
//       return;
//     }

//     setState(() {
//       itemsData[epc] = itemData;
//       _totalsDirty = true;
//     });
//     await _persistDraft();
//   }

//   List<String> get _filteredEpcs {
//     if (_searchQuery.isEmpty) return epcs;
//     final q = _searchQuery.toUpperCase();
//     return epcs.where((e) {
//       final data = itemsData[e];
//       if (e.toUpperCase().contains(q)) return true;
//       if (data == null) return false;
//       return (data['epcHex']?.toString().toUpperCase().contains(q) ?? false) ||
//           (data['qrCode']?.toString().toUpperCase().contains(q) ?? false);
//     }).toList();
//   }

//   Widget _buildHeader() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(.05),
//             blurRadius: 6,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           if (loadingTags)
//             Padding(
//               padding: const EdgeInsets.only(bottom: 8),
//               child: Row(
//                 children: [
//                   const SizedBox(
//                     width: 16,
//                     height: 16,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                   const SizedBox(width: 8),
//                   Text(
//                     _t('جاري تحميل البيانات... ($loadedTagsCount)',
//                         'Loading data... ($loadedTagsCount)'),
//                     style: const TextStyle(fontSize: 12),
//                   ),
//                 ],
//               ),
//             ),
//           Row(
//             children: [
//               _statChip(Icons.inventory_2, _t('مسجل', 'Scanned'), epcs.length,
//                   Colors.green),
//               const SizedBox(width: 6),
//               _statChip(
//                   Icons.apps, _t('إجمالي', 'Total'), itemsCount, Colors.blue),
//               const SizedBox(width: 6),
//               _statChip(Icons.warning, _t('مفقود', 'Missing'),
//                   (itemsCount - epcs.length).clamp(0, itemsCount), Colors.red),
//             ],
//           ),
//           const SizedBox(height: 10),
//           TextField(
//             controller: _searchCtrl,
//             onChanged: (v) => setState(() => _searchQuery = v.trim()),
//             decoration: InputDecoration(
//               hintText:
//                   _t('بحث برقم الشريحة أو الكود...', 'Search EPC or code...'),
//               prefixIcon: const Icon(Icons.search, size: 20),
//               suffixIcon: _searchQuery.isNotEmpty
//                   ? IconButton(
//                       icon: const Icon(Icons.clear, size: 18),
//                       onPressed: () {
//                         _searchCtrl.clear();
//                         setState(() => _searchQuery = '');
//                       },
//                     )
//                   : null,
//               filled: true,
//               fillColor: Colors.grey[100],
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding:
//                   const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//               isDense: true,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _statChip(IconData icon, String label, int value, Color color) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
//         decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: color.withOpacity(0.3)),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, color: color, size: 16),
//             const SizedBox(width: 4),
//             Flexible(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(label,
//                       style: TextStyle(
//                           fontSize: 10, color: color.withOpacity(0.8)),
//                       overflow: TextOverflow.ellipsis),
//                   Text('$value',
//                       style: TextStyle(
//                           fontSize: 14,
//                           fontWeight: FontWeight.bold,
//                           color: color)),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildScannedItemCard(String epc, Map<String, dynamic> itemData) {
//     return Card(
//       color: Colors.black,
//       margin: const EdgeInsets.only(bottom: 8),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//         side: BorderSide(
//             color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1),
//       ),
//       child: Theme(
//         data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
//         child: ExpansionTile(
//           iconColor: const Color(0xFFD4AF37),
//           collapsedIconColor: const Color(0xFFD4AF37),
//           tilePadding: const EdgeInsets.symmetric(horizontal: 12),
//           title: Row(
//             children: [
//               const Icon(Icons.qr_code, color: Color(0xFFD4AF37), size: 18),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   'EPC: $epc',
//                   style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 14,
//                       fontWeight: FontWeight.bold),
//                 ),
//               ),
//               IconButton(
//                 icon: const Icon(Icons.clear, color: Colors.red, size: 20),
//                 onPressed: () {
//                   setState(() {
//                     epcs.remove(epc);
//                     itemsData.remove(epc);
//                     _totalsDirty = true;
//                   });
//                   _schedulePersist();
//                 },
//               ),
//             ],
//           ),
//           children: [
//             Padding(
//               padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
//               child: _buildItemDetails(itemData),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildItemDetails(Map<String, dynamic> itemData) {
//     final payload = (itemData['payload'] as Map<String, dynamic>?) ?? {};
//     final category = itemData['category'] as String?;
//     final epcHex = itemData['epcHex']?.toString() ?? '';

//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (category == 'gold') ...[
//             _buildDetailRow(Icons.workspace_premium, _t('التصنيف', 'Category'),
//                 _t('ذهب', 'Gold')),
//             _buildDetailRow(Icons.grade, _t('العيار', 'Carat'),
//                 payload['carat']?.toString() ?? '-'),
//             _buildDetailRow(Icons.scale, _t('الوزن', 'Weight'),
//                 payload['weight'] != null ? '${payload['weight']} جم' : '-'),
//             if (payload['wage'] != null)
//               _buildDetailRow(Icons.attach_money, _t('الأجر', 'Wage'),
//                   payload['wage'].toString()),
//             if (payload['size'] != null)
//               _buildDetailRow(Icons.photo_size_select_small_sharp,
//                   _t('المقاس', 'Size'), payload['size'].toString()),
//           ] else if (category == 'gem') ...[
//             _buildDetailRow(Icons.diamond, _t('التصنيف', 'Category'),
//                 _t('أحجار كريمة', 'Gemstones')),
//             _buildDetailRow(Icons.auto_awesome, _t('نوع الحجر', 'Stone Type'),
//                 payload['type']?.toString() ?? '-'),
//             _buildDetailRow(Icons.attach_money, _t('التكلفة', 'Cost'),
//                 payload['cost']?.toString() ?? '-'),
//           ] else if (category == 'scrap') ...[
//             _buildDetailRow(
//                 Icons.recycling, _t('التصنيف', 'Category'), _t('كسر', 'Scrap')),
//             _buildDetailRow(Icons.grade, _t('العيار', 'Carat'),
//                 payload['carat']?.toString() ?? '-'),
//             _buildDetailRow(Icons.scale, _t('الوزن', 'Weight'),
//                 payload['weight'] != null ? '${payload['weight']} g' : '-'),
//           ] else if (category == 'bullion') ...[
//             _buildDetailRow(Icons.workspace_premium, _t('التصنيف', 'Category'),
//                 _t('سبائك', 'Bullion')),
//             _buildDetailRow(Icons.scale, _t('الوزن', 'Weight'),
//                 payload['weight'] != null ? '${payload['weight']} g' : '-'),
//           ] else
//             Text(_t('تفاصيل غير متوفرة', 'Details not available'),
//                 style: const TextStyle(color: Colors.grey)),
//           const SizedBox(height: 8),
//           _buildCodeWithImages(context, payload, epcHex),
//         ],
//       ),
//     );
//   }

//   Widget _buildCodeWithImages(
//       BuildContext context, Map<String, dynamic> payload, String epcHex) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         if (payload['qrCode'] != null)
//           Container(
//             padding: const EdgeInsets.all(4),
//             decoration: BoxDecoration(
//               color: Colors.white,
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: payload['showQr'] == true
//                 ? QrImageView(
//                     data: payload['qrCode'],
//                     version: QrVersions.auto,
//                     size: 70,
//                   )
//                 : BarcodeWidget(
//                     barcode: Barcode.code128(),
//                     data: payload['qrCode'],
//                     width: 100,
//                     height: 36,
//                   ),
//           ),
//         const SizedBox(width: 12),
//         GestureDetector(
//           onTap: () => _showItemImages(epcHex),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: Colors.grey.withOpacity(0.25),
//                   shape: BoxShape.circle,
//                 ),
//                 child: const Icon(Icons.image, color: Colors.white, size: 22),
//               ),
//               const SizedBox(height: 4),
//               Text(_t('عرض الصور', 'View'),
//                   style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 11,
//                       fontWeight: FontWeight.bold)),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildItemsList() {
//     final filtered = _filteredEpcs;
//     // ✅ ListView.builder - العنصر 0 هو الإجماليات
//     return ListView.builder(
//       padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
//       itemCount: filtered.length + 1,
//       itemBuilder: (ctx, i) {
//         if (i == 0) {
//           if (epcs.isEmpty) {
//             return _buildEmptyState();
//           }
//           return RepaintBoundary(child: _buildTotalsCard());
//         }
//         final epc = filtered[i - 1];
//         final itemData = itemsData[epc];
//         if (itemData == null) return const SizedBox.shrink();
//         return RepaintBoundary(child: _buildScannedItemCard(epc, itemData));
//       },
//     );
//   }

//   Widget _buildEmptyState() {
//     return Container(
//       margin: const EdgeInsets.only(top: 40),
//       child: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade100,
//               shape: BoxShape.circle,
//             ),
//             child: Icon(Icons.inventory_2_outlined,
//                 size: 48, color: Colors.grey.shade400),
//           ),
//           const SizedBox(height: 16),
//           Text(_t('لم يتم قراءة أي شريحة بعد', 'No chips scanned yet'),
//               style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.grey.shade600)),
//           const SizedBox(height: 6),
//           Text(_t('ابدأ بمسح الشرائح بالقارئ', 'Start scanning with reader'),
//               style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomActions() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(.08),
//             blurRadius: 8,
//             offset: const Offset(0, -2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           if (busy)
//             Padding(
//               padding: const EdgeInsets.only(bottom: 8),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: LinearProgressIndicator(
//                       value: saveProgress,
//                       backgroundColor: Colors.grey[300],
//                       color: Colors.green,
//                       minHeight: 6,
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Text('${(saveProgress * 100).toStringAsFixed(0)}%',
//                       style: const TextStyle(
//                           color: Colors.green,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 13)),
//                 ],
//               ),
//             ),
//           Row(
//             children: [
//               Expanded(
//                 child: ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     minimumSize: const Size.fromHeight(46),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   icon: const Icon(Icons.warning_amber_rounded,
//                       color: Colors.white, size: 20),
//                   label: Text(_t("المفقود", "Missing"),
//                       style: const TextStyle(
//                           color: Colors.white, fontWeight: FontWeight.bold)),
//                   onPressed: () {
//                     _calculateMissingItems();
//                     if (missingByDepartment.isEmpty) {
//                       _showNoMissingDialog();
//                     } else {
//                       _showMissingDialog();
//                     }
//                   },
//                 ),
//               ),
//               const SizedBox(width: 10),
//               Expanded(
//                 flex: 2,
//                 child: ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.green,
//                     minimumSize: const Size.fromHeight(46),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   icon: const Icon(Icons.save, color: Colors.white, size: 20),
//                   onPressed: busy ? null : _saveInventory,
//                   label: Text(
//                     busy
//                         ? _t("جارٍ الحفظ...", "Saving...")
//                         : _t("حفظ (${epcs.length})", "Save (${epcs.length})"),
//                     style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 15),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: Text(_t('الجرد', 'Inventory')),
//         backgroundColor: const Color(0xFFD4AF37),
//         elevation: 2,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: const Color(0xFFD4AF37),
//         tooltip: _t("إدخال شريحة يدوي", "Manual Tag"),
//         onPressed: _showManualEpcDialog,
//         child: const Icon(Icons.add, color: Colors.white),
//       ),
//       body: Column(
//         children: [
//           _buildHeader(),
//           if (msg != null)
//             Container(
//               width: double.infinity,
//               color: msg!.startsWith('✅')
//                   ? Colors.green.withOpacity(0.1)
//                   : Colors.red.withOpacity(0.1),
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               child: Text(msg!,
//                   style: TextStyle(
//                       color: msg!.startsWith('✅')
//                           ? Colors.green.shade800
//                           : Colors.red.shade800,
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600)),
//             ),
//           Expanded(child: _buildItemsList()),
//           _buildBottomActions(),
//         ],
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/seuic_uhf_service.dart';
import '../services/firestore_service.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:ui' as ui;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode_widget/barcode_widget.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});
  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  final List<String> epcs = [];
  final Map<String, Map<String, dynamic>> itemsData = {};

  // ✅ القائمة الأصلية لكل الأصناف (عشان حساب المفقود بدقة)
  List<Map<String, dynamic>> AllTags = [];

  // ✅ للبحث السريع أثناء المسح
  Map<String, Map<String, dynamic>> tagsLookup = {};

  bool isReading = false;
  bool busy = false;
  bool loadingTags = true;
  int loadedTagsCount = 0;
  String? msg;
  StreamSubscription<String>? _tagSubscription;
  int itemsCount = 0;
  double saveProgress = 0.0;
  int savedCount = 0;
  String _lang = 'ar';
  String _t(String ar, String en) => _lang == 'ar' ? ar : en;

  int _readerPower = 26;
  int _tempPower = 26;

  Timer? _uiUpdateTimer;
  Timer? _persistTimer;
  final Set<String> _pendingEpcs = {};

  // ✅ كاش للإجماليات
  Map<String, dynamic>? _cachedTotals;
  bool _totalsDirty = true;

  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  String get _draftKey {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
    return 'inventory_page_draft_$uid';
  }

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _loadItemsCount();
    GetAllEpcAndQr();

    _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (!mounted) return;
      if (_pendingEpcs.isNotEmpty) {
        setState(() {
          epcs.addAll(_pendingEpcs);
          _pendingEpcs.clear();
          _totalsDirty = true;
        });
        _schedulePersist();
      }
    });

    _tagSubscription = SeuicUhfService.tagStream.listen((tag) async {
      if (!mounted) return;
      final tags =
          tag.split("ENTER").where((t) => t.trim().isNotEmpty).toList();
      for (final raw in tags) {
        final epc = raw;
        final result = tagsLookup[epc.toUpperCase()];
        if (result == null) continue;

        if (!epcs.contains(epc) &&
            !epcs.contains(result['epcHex']) &&
            !epcs.contains(result['qrCode'])) {
          _pendingEpcs.add(epc);
          itemsData[epc] = result;
          _totalsDirty = true;
        }
      }
    });

    SeuicUhfService.open();
  }

  void _schedulePersist() {
    _persistTimer?.cancel();
    _persistTimer = Timer(const Duration(seconds: 2), _persistDraft);
  }

  Future<void> GetAllEpcAndQr() async {
    setState(() {
      loadingTags = true;
      loadedTagsCount = 0;
    });

    final allTags = await FS.getAllEpcAndQr();
    final newLookup = <String, Map<String, dynamic>>{};

    for (var item in allTags) {
      final epc = item['epcHex']?.toString().trim().toUpperCase();
      final payload = item['payload'] as Map<String, dynamic>? ?? {};
      final qr = (payload['qrCode'] ?? item['qrCode'])
          ?.toString()
          .trim()
          .toUpperCase();

      if (epc != null && epc.isNotEmpty) {
        newLookup[epc] = item;
      }
      if (qr != null && qr.isNotEmpty) {
        newLookup[qr] = item;
      }
    }

    tagsLookup = newLookup;
    AllTags = allTags;

    if (!mounted) return;
    setState(() {
      loadedTagsCount = allTags.length;
      loadingTags = false;
    });
    await _restoreDraft();
  }

  Future<void> _persistDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draftEpcs = {...epcs, ..._pendingEpcs}.toList();
    if (draftEpcs.isEmpty) {
      await prefs.remove(_draftKey);
      return;
    }
    await prefs.setString(_draftKey, jsonEncode(draftEpcs));
  }

  Future<void> _restoreDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null || !mounted) return;
    try {
      final savedEpcs = (jsonDecode(raw) as List).map((e) => e.toString());
      setState(() {
        for (final savedEpc in savedEpcs) {
          final item = tagsLookup[savedEpc.toUpperCase()];
          if (item == null) continue;
          final epc = item['epcHex']?.toString() ?? savedEpc;
          if (!epcs.contains(epc)) epcs.add(epc);
          itemsData[epc] = item;
        }
        _totalsDirty = true;
      });
    } catch (_) {
      await prefs.remove(_draftKey);
    }
  }

  Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

  void _calculateMissingItems() {
    missingByDepartment.clear();
    final scannedUpper =
        itemsData.keys.map((e) => e.toString().toUpperCase()).toSet();

    for (var item in AllTags) {
      final epc = item['epcHex']?.toString().trim().toUpperCase();
      final payload = item['payload'] as Map<String, dynamic>? ?? {};
      final qr = (payload['qrCode'] ?? item['qrCode'])
          ?.toString()
          .trim()
          .toUpperCase();

      bool isScanned = false;
      if (epc != null && epc.isNotEmpty && scannedUpper.contains(epc))
        isScanned = true;
      if (qr != null && qr.isNotEmpty && scannedUpper.contains(qr))
        isScanned = true;
      if (item['epcHex'] != null && itemsData.containsKey(item['epcHex']))
        isScanned = true;
      if (epc != null && itemsData.containsKey(epc)) isScanned = true;
      if (qr != null && itemsData.containsKey(qr)) isScanned = true;

      if (!isScanned) {
        final kind = payload['kind']?.toString();
        final type = payload['type']?.toString();
        final category = item['category']?.toString().toLowerCase();

        String department = _t('غير محدد', 'Unspecified');

        if (category == 'bullion') {
          department = _t('سبائك', 'Bullion');
        } else if (category == 'gem') {
          department = _t('أحجار', 'Gems');
        } else if (kind != null && kind.trim().isNotEmpty) {
          department = kind;
        } else if (type != null && type.trim().isNotEmpty) {
          department = type;
        }

        missingByDepartment.putIfAbsent(department, () => []);
        missingByDepartment[department]!.add(item);
      }
    }
  }

  void _showMissingDialog() {
    final flatList = <Map<String, dynamic>>[];

    // ✅ ترتيب الأقسام بحيث "غير محدد" تكون في الآخر
    final entries = missingByDepartment.entries.toList();
    entries.sort((a, b) {
      final unspecifiedAr = 'غير محدد';
      final unspecifiedEn = 'Unspecified';
      final aIsUnspecified = a.key == unspecifiedAr || a.key == unspecifiedEn;
      final bIsUnspecified = b.key == unspecifiedAr || b.key == unspecifiedEn;

      if (aIsUnspecified && !bIsUnspecified) return 1;
      if (!aIsUnspecified && bIsUnspecified) return -1;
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
        textDirection: TextDirection.rtl,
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
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          color: Colors.white),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _t('العناصر المفقودة (${flatList.where((e) => e['type'] == 'item').length})',
                              'Missing Items (${flatList.where((e) => e['type'] == 'item').length})'),
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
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
                              Text(
                                '${row['dept']} (${row['count']})',
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.red),
                              ),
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
        title: Text(
          item['epcHex']?.toString() ?? '-',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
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

  Future<void> _showItemImages(String? epcHex) async {
    if (epcHex == null) return;
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('images')
        .child('users')
        .child(uid)
        .child(epcHex);

    try {
      final result = await storageRef.listAll();
      if (result.items.isEmpty) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_t('لا يوجد صور محفوظة', 'No saved images'))),
        );
        return;
      }
      final urls =
          await Future.wait(result.items.map((ref) => ref.getDownloadURL()));
      if (!mounted) return;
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
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 400,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: urls.length,
                    itemBuilder: (_, i) => Padding(
                      padding: const EdgeInsets.all(4),
                      child: Image.network(urls[i]),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("إغلاق"),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("فشل تحميل الصور")),
      );
    }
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
            child: const Text("حسناً"),
          )
        ],
      ),
    );
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _lang = prefs.getString('languageCode') ?? 'ar');
  }

  @override
  void dispose() {
    _tagSubscription?.cancel();
    _uiUpdateTimer?.cancel();
    _persistTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadItemsCount() async {
    final count = await FS.getItemsCount();
    if (!mounted) return;
    setState(() => itemsCount = count);
  }

  Future<void> _saveInventory() async {
    if (epcs.isEmpty) {
      setState(() => msg = _t(
          'يجب قراءة شريحة واحدة على الأقل', 'At least one chip must be read'));
      return;
    }

    setState(() {
      busy = true;
      msg = null;
      saveProgress = 0.0;
      savedCount = 0;
    });
    await WakelockPlus.enable();

    try {
      final total = epcs.length;
      int done = 0;
      for (final epc in epcs) {
        final itemData = itemsData[epc];
        if (itemData != null && itemData.isNotEmpty) {
          await FS.upsertInventory(itemData['epcHex'], itemData);
        }
        done++;
        if (!mounted) return;
        setState(() {
          savedCount = done;
          saveProgress = done / total;
        });
      }
      setState(() {
        msg = _t('تم حفظ عملية جرد بنجاح', 'Inventory saved successfully');
        epcs.clear();
        itemsData.clear();
        saveProgress = 1.0;
        _totalsDirty = true;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftKey);
      _loadItemsCount();
    } catch (e) {
      if (mounted) {
        setState(() => msg = _t('فشل الحفظ: $e', 'Save failed: $e'));
      }
    } finally {
      await WakelockPlus.disable();
      if (mounted) setState(() => busy = false);
    }
  }

  Map<String, dynamic> _calculateTotals() {
    if (!_totalsDirty && _cachedTotals != null) return _cachedTotals!;

    double totalWeight = 0, totalWage = 0, totalCost = 0;
    double bullionWeight = 0, bullionWage = 0;
    int bullionCount = 0;
    double carat18 = 0, carat18Wage = 0;
    int carat18Count = 0;
    double carat21 = 0, carat21Wage = 0;
    int carat21Count = 0;
    double carat22 = 0, carat22Wage = 0;
    int carat22Count = 0;
    double scrapWeight = 0, scrapWage = 0;
    int scrapCount = 0;
    int gemsCount = 0;
    double gemsCost = 0;

    for (var item in itemsData.values) {
      if (item == null) continue;
      final payload = (item['payload'] as Map<String, dynamic>?) ?? {};
      final category = item['category'] as String?;

      if (category == 'gold') {
        final weight = (payload['weight'] ?? 0).toDouble();
        final wage = (payload['wage'] ?? 0).toDouble();
        final carat = payload['carat']?.toString();
        totalWeight += weight;
        totalWage += wage;
        if (carat == '18') {
          carat18 += weight;
          carat18Wage += wage;
          carat18Count++;
        }
        if (carat == '21') {
          carat21 += weight;
          carat21Wage += wage;
          carat21Count++;
        }
        if (carat == '22') {
          carat22 += weight;
          carat22Wage += wage;
          carat22Count++;
        }
      } else if (category == 'gem') {
        final cost = (payload['cost'] ?? 0).toDouble();
        totalCost += cost;
        gemsCost += cost;
        gemsCount++;
      } else if (category == 'scrap') {
        final weight = (payload['weight'] ?? 0).toDouble();
        final wage = (payload['wage'] ?? 0).toDouble();
        scrapWeight += weight;
        scrapWage += wage;
        scrapCount++;
        totalWeight += weight;
      } else if (category == 'bullion') {
        final weight = (payload['weight'] ?? 0).toDouble();
        final wage = (payload['wage'] ?? 0).toDouble();
        totalWeight += weight;
        totalWage += wage;
        bullionWeight += weight;
        bullionWage += wage;
        bullionCount++;
      }
    }

    final result = {
      'count': itemsData.values.where((item) => item != null).length,
      'totalWeight': totalWeight,
      'totalWage': totalWage,
      'totalCost': totalCost,
      'bullionWeight': bullionWeight,
      'bullionWage': bullionWage,
      'bullionCount': bullionCount,
      'carat18': carat18,
      'carat18Wage': carat18Wage,
      'carat18Count': carat18Count,
      'carat21': carat21,
      'carat21Wage': carat21Wage,
      'carat21Count': carat21Count,
      'carat22': carat22,
      'carat22Wage': carat22Wage,
      'carat22Count': carat22Count,
      'scrapWeight': scrapWeight,
      'scrapWage': scrapWage,
      'scrapCount': scrapCount,
      'gemsCount': gemsCount,
      'gemsCost': gemsCost,
    };
    _cachedTotals = result;
    _totalsDirty = false;
    return result;
  }

  double _percent(int value, int totalcount) {
    if (totalcount == 0) return 0;
    return (value / totalcount) * 100;
  }

  Widget _caratRow(String title, int count, int totalcount, Color color) {
    final percent = _percent(count, totalcount);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              Text(
                '${count.toStringAsFixed(0)}  •  ${percent.toStringAsFixed(1)}%',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: percent / 100,
            backgroundColor: color.withOpacity(.15),
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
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

  Widget _buildTotalsCard() {
    final totals = _calculateTotals();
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
                _t('📊 الإجماليات', '📊 Totals'),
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
                            _t('إجمالي الشرائح', 'Total Chips'),
                            totals['count'].toString()),
                        _buildDetailRow(
                            Icons.scale,
                            _t('إجمالي الوزن', 'Total Weight'),
                            '${totals['totalWeight'].toStringAsFixed(2)} ${_t('جم', 'g')}'),
                        _buildDetailRow(
                            Icons.attach_money,
                            _t('إجمالي الأجر', 'Total Wage'),
                            totals['totalWage'].toStringAsFixed(2)),
                        _buildDetailRow(
                            Icons.attach_money,
                            _t('إجمالي التكلفة', 'Total Cost'),
                            totals['totalCost'].toStringAsFixed(2)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  _caratRow('عيار 18', totals['carat18Count']!, totals['count'],
                      Colors.orange),
                  _caratRow('عيار 21', totals['carat21Count']!, totals['count'],
                      Colors.green),
                  _caratRow('عيار 22', totals['carat22Count']!, totals['count'],
                      Colors.blueAccent),
                  _caratRow('سبائك', totals['bullionCount']!, totals['count'],
                      Colors.red),
                  _caratRow('احجار', totals['gemsCount']!, totals['count'],
                      Colors.purple),
                  const SizedBox(height: 12),
                  _buildDeptBreakdown('⭐ عيار 18', [
                    [_t('عدد', 'Count'), totals['carat18Count'].toString()],
                    [
                      _t('وزن', 'Weight'),
                      '${totals['carat18'].toStringAsFixed(2)} ${_t('جم', 'g')}'
                    ],
                    [
                      _t('أجر', 'Wage'),
                      totals['carat18Wage'].toStringAsFixed(2)
                    ],
                  ]),
                  _buildDeptBreakdown('⭐ عيار 21', [
                    [_t('عدد', 'Count'), totals['carat21Count'].toString()],
                    [
                      _t('وزن', 'Weight'),
                      '${totals['carat21'].toStringAsFixed(2)} ${_t('جم', 'g')}'
                    ],
                    [
                      _t('أجر', 'Wage'),
                      totals['carat21Wage'].toStringAsFixed(2)
                    ],
                  ]),
                  _buildDeptBreakdown('⭐ عيار 22', [
                    [_t('عدد', 'Count'), totals['carat22Count'].toString()],
                    [
                      _t('وزن', 'Weight'),
                      '${totals['carat22'].toStringAsFixed(2)} ${_t('جم', 'g')}'
                    ],
                    [
                      _t('أجر', 'Wage'),
                      totals['carat22Wage'].toStringAsFixed(2)
                    ],
                  ]),
                  _buildDeptBreakdown('🏅 سبائك', [
                    [_t('عدد', 'Count'), totals['bullionCount'].toString()],
                    [
                      _t('وزن', 'Weight'),
                      '${totals['bullionWeight'].toStringAsFixed(2)} ${_t('جم', 'g')}'
                    ],
                    [
                      _t('أجر', 'Wage'),
                      totals['bullionWage'].toStringAsFixed(2)
                    ],
                  ]),
                  _buildDeptBreakdown('💎 أحجار', [
                    [_t('عدد', 'Count'), totals['gemsCount'].toString()],
                    [
                      _t('تكلفة', 'Cost'),
                      totals['gemsCost'].toStringAsFixed(2)
                    ],
                  ]),
                ],
              ),
            ),
          ],
        ),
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

  void _showMsg(String text, bool success) {
    setState(() => msg = success ? '✅ $text' : '❌ $text');
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => msg = null);
    });
  }

  void _showManualEpcDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(_t("إدخال الشريحة يدويًا", "Enter Tag Manually")),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: _t("رقم الشريحة (EPC)", "Tag EPC"),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_t("إلغاء", "Cancel")),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD4AF37),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _addEpc(controller.text);
            },
            child: Text(_t("إضافة", "Add")),
          ),
        ],
      ),
    );
  }

  void _addEpc(String epc) async {
    if (epc.trim().isEmpty) return;
    final epcUpper = epc.trim().toUpperCase();

    final alreadyExists = epcs.any((e) =>
        e.toUpperCase() == epcUpper ||
        e.toUpperCase() ==
            (itemsData[e]?['epcHex']?.toString().toUpperCase() ?? '') ||
        e.toUpperCase() ==
            (itemsData[e]?['qrCode']?.toString().toUpperCase() ?? ''));

    if (alreadyExists) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_t("تمت اضافة الشريحة من قبل", "Tag already added"))),
      );
      return;
    }

    setState(() {
      epcs.add(epc);
      _totalsDirty = true;
    });
    await _persistDraft();

    final itemData = await FS.findItemByEpc(epc);
    if (!mounted) return;

    if (itemData == null) {
      setState(() {
        epcs.remove(epc);
        _totalsDirty = true;
      });
      await _persistDraft();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(_t("الشريحة غير مسجلة في النظام", "Tag not registered")),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      itemsData[epc] = itemData;
      _totalsDirty = true;
    });
    await _persistDraft();
  }

  List<String> get _filteredEpcs {
    if (_searchQuery.isEmpty) return epcs;
    final q = _searchQuery.toUpperCase();
    return epcs.where((e) {
      final data = itemsData[e];
      if (e.toUpperCase().contains(q)) return true;
      if (data == null) return false;
      return (data['epcHex']?.toString().toUpperCase().contains(q) ?? false) ||
          (data['qrCode']?.toString().toUpperCase().contains(q) ?? false);
    }).toList();
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (loadingTags)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _t('جاري تحميل البيانات... ($loadedTagsCount)',
                        'Loading data... ($loadedTagsCount)'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              _statChip(Icons.inventory_2, _t('مسجل', 'Scanned'), epcs.length,
                  Colors.green),
              const SizedBox(width: 6),
              _statChip(
                  Icons.apps, _t('إجمالي', 'Total'), itemsCount, Colors.blue),
              const SizedBox(width: 6),
              _statChip(Icons.warning, _t('مفقود', 'Missing'),
                  (itemsCount - epcs.length).clamp(0, itemsCount), Colors.red),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchQuery = v.trim()),
            decoration: InputDecoration(
              hintText:
                  _t('بحث برقم الشريحة أو الكود...', 'Search EPC or code...'),
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              isDense: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statChip(IconData icon, String label, int value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          fontSize: 10, color: color.withOpacity(0.8)),
                      overflow: TextOverflow.ellipsis),
                  Text('$value',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScannedItemCard(String epc, Map<String, dynamic> itemData) {
    return Card(
      color: Colors.black,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: const Color(0xFFD4AF37).withOpacity(0.3), width: 1),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          iconColor: const Color(0xFFD4AF37),
          collapsedIconColor: const Color(0xFFD4AF37),
          tilePadding: const EdgeInsets.symmetric(horizontal: 12),
          title: Row(
            children: [
              const Icon(Icons.qr_code, color: Color(0xFFD4AF37), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'EPC: $epc',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.clear, color: Colors.red, size: 20),
                onPressed: () {
                  setState(() {
                    epcs.remove(epc);
                    itemsData.remove(epc);
                    _totalsDirty = true;
                  });
                  _schedulePersist();
                },
              ),
            ],
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: _buildItemDetails(itemData),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemDetails(Map<String, dynamic> itemData) {
    final payload = (itemData['payload'] as Map<String, dynamic>?) ?? {};
    final category = itemData['category'] as String?;
    final epcHex = itemData['epcHex']?.toString() ?? '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (category == 'gold') ...[
            _buildDetailRow(Icons.workspace_premium, _t('التصنيف', 'Category'),
                _t('ذهب', 'Gold')),
            _buildDetailRow(Icons.grade, _t('العيار', 'Carat'),
                payload['carat']?.toString() ?? '-'),
            _buildDetailRow(Icons.scale, _t('الوزن', 'Weight'),
                payload['weight'] != null ? '${payload['weight']} جم' : '-'),
            if (payload['wage'] != null)
              _buildDetailRow(Icons.attach_money, _t('الأجر', 'Wage'),
                  payload['wage'].toString()),
            if (payload['size'] != null)
              _buildDetailRow(Icons.photo_size_select_small_sharp,
                  _t('المقاس', 'Size'), payload['size'].toString()),
          ] else if (category == 'gem') ...[
            _buildDetailRow(Icons.diamond, _t('التصنيف', 'Category'),
                _t('أحجار كريمة', 'Gemstones')),
            _buildDetailRow(Icons.auto_awesome, _t('نوع الحجر', 'Stone Type'),
                payload['type']?.toString() ?? '-'),
            _buildDetailRow(Icons.attach_money, _t('التكلفة', 'Cost'),
                payload['cost']?.toString() ?? '-'),
          ] else if (category == 'scrap') ...[
            _buildDetailRow(
                Icons.recycling, _t('التصنيف', 'Category'), _t('كسر', 'Scrap')),
            _buildDetailRow(Icons.grade, _t('العيار', 'Carat'),
                payload['carat']?.toString() ?? '-'),
            _buildDetailRow(Icons.scale, _t('الوزن', 'Weight'),
                payload['weight'] != null ? '${payload['weight']} g' : '-'),
          ] else if (category == 'bullion') ...[
            _buildDetailRow(Icons.workspace_premium, _t('التصنيف', 'Category'),
                _t('سبائك', 'Bullion')),
            _buildDetailRow(Icons.scale, _t('الوزن', 'Weight'),
                payload['weight'] != null ? '${payload['weight']} g' : '-'),
          ] else
            Text(_t('تفاصيل غير متوفرة', 'Details not available'),
                style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          _buildCodeWithImages(context, payload, epcHex),
        ],
      ),
    );
  }

  Widget _buildCodeWithImages(
      BuildContext context, Map<String, dynamic> payload, String epcHex) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (payload['qrCode'] != null)
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: payload['showQr'] == true
                ? QrImageView(
                    data: payload['qrCode'],
                    version: QrVersions.auto,
                    size: 70,
                  )
                : BarcodeWidget(
                    barcode: Barcode.code128(),
                    data: payload['qrCode'],
                    width: 100,
                    height: 36,
                  ),
          ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => _showItemImages(epcHex),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.image, color: Colors.white, size: 22),
              ),
              const SizedBox(height: 4),
              Text(_t('عرض الصور', 'View'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsList() {
    final filtered = _filteredEpcs;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
      itemCount: filtered.length + 1,
      itemBuilder: (ctx, i) {
        if (i == 0) {
          if (epcs.isEmpty) {
            return _buildEmptyState();
          }
          return RepaintBoundary(child: _buildTotalsCard());
        }
        final epc = filtered[i - 1];
        final itemData = itemsData[epc];
        if (itemData == null) return const SizedBox.shrink();
        return RepaintBoundary(child: _buildScannedItemCard(epc, itemData));
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.inventory_2_outlined,
                size: 48, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 16),
          Text(_t('لم يتم قراءة أي شريحة بعد', 'No chips scanned yet'),
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600)),
          const SizedBox(height: 6),
          Text(_t('ابدأ بمسح الشرائح بالقارئ', 'Start scanning with reader'),
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.08),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          if (busy)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: saveProgress,
                      backgroundColor: Colors.grey[300],
                      color: Colors.green,
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${(saveProgress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 13)),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.warning_amber_rounded,
                      color: Colors.white, size: 20),
                  label: Text(_t("المفقود", "Missing"),
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  onPressed: () {
                    _calculateMissingItems();
                    if (missingByDepartment.isEmpty) {
                      _showNoMissingDialog();
                    } else {
                      _showMissingDialog();
                    }
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    minimumSize: const Size.fromHeight(46),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.save, color: Colors.white, size: 20),
                  onPressed: busy ? null : _saveInventory,
                  label: Text(
                    busy
                        ? _t("جارٍ الحفظ...", "Saving...")
                        : _t("حفظ (${epcs.length})", "Save (${epcs.length})"),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_t('الجرد', 'Inventory')),
        backgroundColor: const Color(0xFFD4AF37),
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD4AF37),
        tooltip: _t("إدخال شريحة يدوي", "Manual Tag"),
        onPressed: _showManualEpcDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          _buildHeader(),
          if (msg != null)
            Container(
              width: double.infinity,
              color: msg!.startsWith('✅')
                  ? Colors.green.withOpacity(0.1)
                  : Colors.red.withOpacity(0.1),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(msg!,
                  style: TextStyle(
                      color: msg!.startsWith('✅')
                          ? Colors.green.shade800
                          : Colors.red.shade800,
                      fontSize: 13,
                      fontWeight: FontWeight.w600)),
            ),
          Expanded(child: _buildItemsList()),
          _buildBottomActions(),
        ],
      ),
    );
  }
}
