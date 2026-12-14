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

// // class InventoryDepartment extends StatefulWidget {
// //   const InventoryDepartment({super.key});

// //   @override
// //   State<InventoryDepartment> createState() => _InventoryDepartmentState();
// // }

// // class _InventoryDepartmentState extends State<InventoryDepartment> {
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
// //     return 'inventory_department_draft_$uid';
// //   }

// //   List<String> allDepartments = [];
// //   List<String> selectedDepartments = [];
// //   Map<String, Map<String, dynamic>> departmentsCount = {};
// //   Map<String, Map<String, dynamic>> scannedDepartmentsCount = {};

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
// //       if (selectedDepartments.isEmpty) return;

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
// //         final payload = result['payload'] as Map<String, dynamic>?;
// //         final kind = payload?['kind']?.toString();
// //         final type = payload?['type']?.toString();
// //         var category = result['category']?.toString();
// //         if (category == 'bullion') {
// //           category = 'سبائك';
// //         }

// //         if (!selectedDepartments.contains(kind) &&
// //             !selectedDepartments.contains(type) &&
// //             !selectedDepartments.contains(category)) {
// //           continue; // ⛔ تخطى العملية بالكامل
// //         }

// //         if (!epcs.contains(epc) &&
// //             !epcs.contains(result['epcHex']) &&
// //             !epcs.contains(result['qrCode'])) {
// //           /*setState(() {
// //             epcs.add(epc);
// //             itemsData[epc] = result;
// //           });*/
// //           _pendingEpcs.add(epc);
// //           itemsData[epc] = result;
// //           _calculateScannedDepartmentsCount();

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
// //     if (draftEpcs.isEmpty && selectedDepartments.isEmpty) {
// //       await prefs.remove(_draftKey);
// //       return;
// //     }
// //     await prefs.setString(_draftKey, jsonEncode({
// //       'epcs': draftEpcs,
// //       'departments': selectedDepartments,
// //     }));
// //   }

// //   Future<void> _restoreDraft() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final raw = prefs.getString(_draftKey);
// //     if (raw == null || !mounted) return;
// //     try {
// //       final draft = jsonDecode(raw) as Map<String, dynamic>;
// //       final savedEpcs = (draft['epcs'] as List? ?? []).map((e) => e.toString());
// //       final savedDepartments =
// //           (draft['departments'] as List? ?? []).map((e) => e.toString());
// //       setState(() {
// //         selectedDepartments = savedDepartments.toSet().toList();
// //         for (final savedEpc in savedEpcs) {
// //           final key = savedEpc.toUpperCase();
// //           final item = tagsLookup[key];
// //           if (item == null) continue;
// //           final epc = item['epcHex']?.toString() ?? savedEpc;
// //           if (!epcs.contains(epc)) epcs.add(epc);
// //           itemsData[epc] = item;
// //         }
// //       });
// //       _calculateDepartmentsCountFromLocal();
// //       _calculateScannedDepartmentsCount();
// //     } catch (_) {
// //       await prefs.remove(_draftKey);
// //     }
// //   }

// //   Future<void> _loadDepartments() async {
// //     final snapshot = await FS.itemsCol().get();

// //     final Set<String> kinds = {};
// //     kinds.add("سبائك");

// //     for (var doc in snapshot.docs) {
// //       final data = doc.data() as Map<String, dynamic>;

// //       final payload = data['payload'] ?? {};

// //       if (payload['kind'] != null && payload['kind'].toString().isNotEmpty) {
// //         kinds.add(payload['kind']);
// //       }

// //       if (payload['type'] != null && payload['type'].toString().isNotEmpty) {
// //         kinds.add(payload['type']);
// //       }
// //     }

// //     setState(() {
// //       allDepartments = kinds.toList();
// //     });
// //   }

// //   void _showDepartmentsDialog() async {
// //     await _loadDepartments();

// //     showDialog(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setDialogState) {
// //             return AlertDialog(
// //               title: Text(_t("اختر الأقسام", "Select Departments")),
// //               content: SizedBox(
// //                 width: double.maxFinite,
// //                 child: ListView(
// //                   shrinkWrap: true,
// //                   children: allDepartments.map((dept) {
// //                     final isSelected = selectedDepartments.contains(dept);

// //                     return CheckboxListTile(
// //                       value: isSelected,
// //                       title: Text(dept),
// //                       onChanged: (value) {
// //                         setDialogState(() {
// //                           if (value == true) {
// //                             selectedDepartments.add(dept);
// //                           } else {
// //                             selectedDepartments.remove(dept);
// //                           }
// //                         });
// //                       },
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context),
// //                   child: Text(_t("إلغاء", "Cancel")),
// //                 ),
// //                 ElevatedButton(
// //                   onPressed: () {
// //                     setState(() {}); // يحدث الشاشة الرئيسية
// //                     Navigator.pop(context);
// //                     _calculateDepartmentsCountFromLocal();
// //                   _persistDraft();
// //                   },
// //                   child: Text(_t("حفظ", "Save")),
// //                 ),
// //               ],
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   void _calculateDepartmentsCountFromLocal() {
// //     if (selectedDepartments.isEmpty) {
// //       setState(() => departmentsCount.clear());
// //       return;
// //     }

// //     final selectedSet = selectedDepartments.toSet();

// //     Map<String, Map<String, dynamic>> tempCounts = {
// //       for (var dept in selectedDepartments)
// //         dept: {
// //           "count": 0,
// //           "weight": 0.0,
// //         }
// //     };

// //     for (var item in AllTags) {
// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;

// //       final kind = payload['kind']?.toString();
// //       final type = payload['type']?.toString();
// //       if (item['category'] == "bullion" && selectedSet.contains('سبائك')) {
// //         tempCounts['سبائك']!["count"]++;
// //         tempCounts['سبائك']!["weight"] +=
// //             double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// //       }

// //       if (kind != null && selectedSet.contains(kind)) {
// //         tempCounts[kind]!["count"]++;
// //         tempCounts[kind]!["weight"] +=
// //             double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// //       }

// //       if (type != null && selectedSet.contains(type)) {
// //         tempCounts[type]!["count"]++;
// //       }
// //     }

// //     setState(() {
// //       departmentsCount = tempCounts;
// //     });
// //   }

// //   void _calculateScannedDepartmentsCount() {
// //     Map<String, Map<String, dynamic>> tempCounts = {};
// //     void addDept(String dept, double weight) {
// //       tempCounts.putIfAbsent(
// //         dept,
// //         () => {
// //           "count": 0,
// //           "weight": 0.0,
// //         },
// //       );

// //       tempCounts[dept]!["count"]++;
// //       tempCounts[dept]!["weight"] += weight;
// //     }

// //     for (var item in itemsData.values) {
// //       if (item == null) continue;

// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;
// //       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;

// //       final category = item['category']?.toString();
// //       print("CATEGORY: $category");

// //       final kind = payload['kind']?.toString();
// //       final type = payload['type']?.toString();
// //       if (category == 'bullion') {
// //         addDept('سبائك', weight);
// //       }

// //       if (kind != null) {
// //         addDept(kind, weight);
// //       }

// //       if (type != null) {
// //         addDept(type, weight);
// //       }
// //     }

// //     setState(() {
// //       scannedDepartmentsCount = tempCounts;
// //     });
// //   }

// //   Map<String, double> _calculateRegisteredCaratWeights() {
// //     Map<String, double> result = {
// //       '18': 0,
// //       '21': 0,
// //       '22': 0,
// //     };

// //     for (var item in AllTags) {
// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;

// //       final carat = payload['carat']?.toString() ?? '';

// //       if (carat == '18' || carat == '21' || carat == '22') {
// //         final weight =
// //             double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

// //         result[carat] = result[carat]! + weight;
// //       }
// //     }

// //     return result;
// //   }

// //   Map<String, double> _calculateScannedCaratWeights() {
// //     Map<String, double> result = {
// //       '18': 0,
// //       '21': 0,
// //       '22': 0,
// //     };

// //     for (var item in itemsData.values) {
// //       if (item == null) continue;

// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;

// //       final carat = payload['carat']?.toString() ?? '';

// //       if (carat == '18' || carat == '21' || carat == '22') {
// //         final weight =
// //             double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

// //         result[carat] = result[carat]! + weight;
// //       }
// //     }

// //     return result;
// //   }

// //   Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

// //   void _calculateMissingItems() {
// //     missingByDepartment.clear();

// //     if (selectedDepartments.isEmpty) return;

// //     final selectedSet = selectedDepartments.toSet();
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
// //       if (category == 'bullion' && selectedSet.contains('سبائك')) {
// //         department = 'سبائك';
// //       } else if (kind != null && selectedSet.contains(kind)) {
// //         department = kind;
// //       } else if (type != null && selectedSet.contains(type)) {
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
// //                           elevation: 3,
// //                           margin: const EdgeInsets.symmetric(
// //                               horizontal: 8, vertical: 6),
// //                           child: Padding(
// //                             padding: const EdgeInsets.all(10),
// //                             child: Row(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 /// البيانات
// //                                 Expanded(
// //                                   child: Column(
// //                                     crossAxisAlignment:
// //                                         CrossAxisAlignment.start,
// //                                     children: [
// //                                       if (item['epcHex'] != null &&
// //                                           item['epcHex'].toString().isNotEmpty)
// //                                         Text("رقم الشريحة: ${item['epcHex']}"),
// //                                       if (payload['carat'] != null &&
// //                                           payload['carat']
// //                                               .toString()
// //                                               .isNotEmpty)
// //                                         Text("العيار: ${payload['carat']}"),
// //                                       if (payload['size'] != null &&
// //                                           payload['size'].toString().isNotEmpty)
// //                                         Text("المقاس: ${payload['size']}"),
// //                                       if (payload['weight'] != null)
// //                                         Text("الوزن: ${payload['weight']}"),
// //                                       if (payload['wage'] != null)
// //                                         Text("الاجر: ${payload['wage']}"),
// //                                       if (payload['notes'] != null)
// //                                         Text("الملاحظات: ${payload['notes']}"),
// //                                       if (item['createdAt'] != null)
// //                                         Text(
// //                                             "تاريخ الادخال: ${_formatDate(item['createdAt'])}"),
// //                                       if (payload['qrCode'] != null &&
// //                                           payload['qrCode']
// //                                               .toString()
// //                                               .isNotEmpty)
// //                                         Text("الكود: ${payload['qrCode']}"),
// //                                     ],
// //                                   ),
// //                                 ),

// //                                 const SizedBox(width: 10),

// //                                 /// الكود + زر الصور
// //                                 Column(
// //                                   mainAxisSize: MainAxisSize.min,
// //                                   children: [
// //                                     /// QR او Barcode
// //                                     if (payload['qrCode'] != null &&
// //                                         payload['qrCode'].toString().isNotEmpty)
// //                                       payload['showQr'] == true
// //                                           ? QrImageView(
// //                                               data: payload['qrCode'],
// //                                               size: 70,
// //                                             )
// //                                           : BarcodeWidget(
// //                                               barcode: Barcode.code128(),
// //                                               data: payload['qrCode'],
// //                                               width: 100,
// //                                               height: 40,
// //                                               drawText: false,
// //                                             ),

// //                                     const SizedBox(height: 8),

// //                                     /// زر الصور
// //                                     if (item['epcHex'] != null)
// //                                       IconButton(
// //                                         iconSize: 45,
// //                                         icon: const Icon(Icons.image,
// //                                             color: Colors.blue),
// //                                         onPressed: () async {
// //                                           final epcHex = item['epcHex'];
// //                                           final uid = FirebaseAuth
// //                                               .instance.currentUser!.uid;

// //                                           final storageRef = FirebaseStorage
// //                                               .instance
// //                                               .ref()
// //                                               .child('images')
// //                                               .child('users')
// //                                               .child(uid)
// //                                               .child(epcHex);

// //                                           try {
// //                                             final result =
// //                                                 await storageRef.listAll();

// //                                             if (result.items.isEmpty) {
// //                                               ScaffoldMessenger.of(context)
// //                                                   .showSnackBar(
// //                                                 const SnackBar(
// //                                                     content: Text(
// //                                                         "لا يوجد صور محفوظة")),
// //                                               );
// //                                               return;
// //                                             }

// //                                             final urls = await Future.wait(
// //                                               result.items.map((ref) =>
// //                                                   ref.getDownloadURL()),
// //                                             );

// //                                             showDialog(
// //                                               context: context,
// //                                               builder: (_) => Dialog(
// //                                                 child: Container(
// //                                                   padding:
// //                                                       const EdgeInsets.all(10),
// //                                                   width: double.maxFinite,
// //                                                   child: Column(
// //                                                     mainAxisSize:
// //                                                         MainAxisSize.min,
// //                                                     children: [
// //                                                       const Text(
// //                                                         "صور الشريحة",
// //                                                         style: TextStyle(
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           fontSize: 16,
// //                                                         ),
// //                                                       ),
// //                                                       const SizedBox(
// //                                                           height: 10),
// //                                                       SizedBox(
// //                                                         height: 350,
// //                                                         child: ListView.builder(
// //                                                           scrollDirection:
// //                                                               Axis.horizontal,
// //                                                           itemCount:
// //                                                               urls.length,
// //                                                           itemBuilder: (_, i) =>
// //                                                               Padding(
// //                                                             padding:
// //                                                                 const EdgeInsets
// //                                                                     .all(6),
// //                                                             child:
// //                                                                 GestureDetector(
// //                                                               onTap: () {
// //                                                                 showDialog(
// //                                                                   context:
// //                                                                       context,
// //                                                                   barrierColor: Colors
// //                                                                       .black
// //                                                                       .withOpacity(
// //                                                                           0.9),
// //                                                                   builder: (_) =>
// //                                                                       GestureDetector(
// //                                                                     onTap: () =>
// //                                                                         Navigator.pop(
// //                                                                             context),
// //                                                                     child:
// //                                                                         Dialog(
// //                                                                       backgroundColor:
// //                                                                           Colors
// //                                                                               .transparent,
// //                                                                       insetPadding:
// //                                                                           const EdgeInsets
// //                                                                               .all(
// //                                                                               10),
// //                                                                       child:
// //                                                                           InteractiveViewer(
// //                                                                         minScale:
// //                                                                             0.8,
// //                                                                         maxScale:
// //                                                                             4,
// //                                                                         child: Image.network(
// //                                                                             urls[
// //                                                                                 i],
// //                                                                             fit:
// //                                                                                 BoxFit.contain),
// //                                                                       ),
// //                                                                     ),
// //                                                                   ),
// //                                                                 );
// //                                                               },
// //                                                               child: ClipRRect(
// //                                                                 borderRadius:
// //                                                                     BorderRadius
// //                                                                         .circular(
// //                                                                             10),
// //                                                                 child: Image
// //                                                                     .network(
// //                                                                   urls[i],
// //                                                                   width: 250,
// //                                                                   fit: BoxFit
// //                                                                       .cover,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                           ),
// //                                                         ),
// //                                                       ),
// //                                                       const SizedBox(
// //                                                           height: 10),
// //                                                       TextButton(
// //                                                         onPressed: () =>
// //                                                             Navigator.pop(
// //                                                                 context),
// //                                                         child:
// //                                                             const Text("إغلاق"),
// //                                                       ),
// //                                                     ],
// //                                                   ),
// //                                                 ),
// //                                               ),
// //                                             );
// //                                           } catch (e) {
// //                                             ScaffoldMessenger.of(context)
// //                                                 .showSnackBar(
// //                                               const SnackBar(
// //                                                   content:
// //                                                       Text("فشل تحميل الصور")),
// //                                             );
// //                                           }
// //                                         },
// //                                       ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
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

// //       final savedPower = pagePowers['inventoryDepartment'];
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
// //               AddEpcManualy(controller.text);
// //             },
// //             child: Text(_t("إضافة", "Add")),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   /*void _addEpc(String epc)  async{
// //     //epc = epc.trim().toUpperCase();

// //     if (epc.isEmpty) return;

// //     final result = await FS.epcandcode(epc);
// //     print(epcs);

// //     if (epcs.contains(epc) && epcs.contains(epc.trim().toUpperCase()) && epcs.contains(result?['epcHex'] ) || epcs.contains(result?['qrCode'] )) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text(_t("تمت اضافة الشريحة من قبل", "Tag already added"))),
// //       );
// //       return;
// //     }

// //     if (!epcs.contains(epc)) {
// //       setState(() {
// //         epcs.add(epc);
// //       });

// //       final itemData = await FS.findItemByEpc(epc);
// //       if (!mounted) return;
// //       setState(() {
// //         itemsData[epc] = itemData;
// //       });
// //     }
// //   }*/
// //   void AddEpcManualy(String Epc) {
// //     SeuicUhfService.addEpcManualy(Epc);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final registeredCarats = _calculateRegisteredCaratWeights();
// //     final scannedCarats = _calculateScannedCaratWeights();
// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],
// //       appBar: AppBar(
// //         title: Text(_t('جرد الاقسام', 'Inventory Departments')),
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
// //       body: SingleChildScrollView(
// //         physics: const BouncingScrollPhysics(),
// //         child: Padding(
// //           padding: const EdgeInsets.all(16),
// //           child: Column(
// //             children: [
// //               if (msg != null)
// //                 Padding(
// //                   padding: const EdgeInsets.only(bottom: 12),
// //                   child: Text(
// //                     msg!,
// //                     style: const TextStyle(
// //                       color: Colors.green,
// //                       fontSize: 16,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ),
// //               Row(
// //                 mainAxisAlignment:
// //                     MainAxisAlignment.end, // يخلي النص دايمًا في اليمين
// //                 children: [
// //                   if (busy)
// //                     Row(
// //                       children: [
// //                         SizedBox(
// //                           width: 100,
// //                           child: LinearProgressIndicator(
// //                             value: saveProgress,
// //                             backgroundColor: Colors.grey[300],
// //                             color: Colors.green,
// //                             minHeight: 6,
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                         ),
// //                         const SizedBox(width: 8),
// //                         Text(
// //                           '${(saveProgress * 100).toStringAsFixed(0)}%',
// //                           style: const TextStyle(
// //                             color: Colors.green,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                         const SizedBox(width: 16), // مسافة بسيطة قبل العداد
// //                       ],
// //                     ),
// //                   Text(
// //                     "${_t("كل العناصر المسجلة مسبقا", "Previously registered items")}: $itemsCount",
// //                     style: const TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.black87,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: const Color(0xFFD4AF37),
// //                   minimumSize: const Size.fromHeight(50),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                 ),
// //                 icon: const Icon(Icons.category, color: Colors.white),
// //                 onPressed: _showDepartmentsDialog,
// //                 label: Text(
// //                   _t("اختيار الأقسام", "Select Departments"),
// //                   style: const TextStyle(fontSize: 16, color: Colors.white),
// //                 ),
// //               ),

// //               if (departmentsCount.isNotEmpty) const SizedBox(height: 25),
// //               Padding(
// //                 padding: const EdgeInsets.only(),
// //                 child: Text(
// //                   _t("عدد الاقسام المسجة مسبقا", "Number of dept existed"),
// //                   style: const TextStyle(
// //                     color: Colors.black,
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ),
// //               Padding(
// //                 padding: const EdgeInsets.symmetric(vertical: 12),
// //                 child: Wrap(
// //                   spacing: 10,
// //                   runSpacing: 10,
// //                   children: departmentsCount.entries.map((entry) {
// //                     return Container(
// //                       padding: const EdgeInsets.symmetric(
// //                           horizontal: 16, vertical: 10),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFD4AF37).withOpacity(0.15),
// //                         borderRadius: BorderRadius.circular(20),
// //                         border: Border.all(color: const Color(0xFFD4AF37)),
// //                       ),
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           const Icon(Icons.category,
// //                               size: 18, color: Color(0xFFD4AF37)),
// //                           const SizedBox(width: 6),
// //                           Text(
// //                             "${entry.key}\n${entry.value['count']} قطعة\n${entry.value['weight'].toStringAsFixed(2)} جم",
// //                             style: const TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.black87,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //               const SizedBox(height: 16),

// //               if (scannedDepartmentsCount.isNotEmpty)
// //                 Column(
// //                   //crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Padding(
// //                       padding: const EdgeInsets.only(),
// //                       child: Text(
// //                         _t("العناصر التي تم جردها حسب القسم",
// //                             "Items inventoried by category"),
// //                         style: const TextStyle(
// //                           color: Colors.black,
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                     ),
// //                     const SizedBox(height: 16),

// //                     // 🔹 الكروت
// //                     Wrap(
// //                       spacing: 12,
// //                       runSpacing: 12,
// //                       children: scannedDepartmentsCount.entries.map((entry) {
// //                         final count = entry.value['count'];
// //                         final weight = entry.value['weight'];

// //                         return Container(
// //                           width: 130,
// //                           padding: const EdgeInsets.all(12),
// //                           decoration: BoxDecoration(
// //                             color: Colors.white,
// //                             borderRadius: BorderRadius.circular(16),
// //                             boxShadow: [
// //                               BoxShadow(
// //                                 color: Colors.black.withOpacity(0.05),
// //                                 blurRadius: 6,
// //                                 offset: const Offset(0, 3),
// //                               )
// //                             ],
// //                             border: Border.all(
// //                               color: const Color(0xFFD4AF37),
// //                               width: 1,
// //                             ),
// //                           ),
// //                           child: Column(
// //                             children: [
// //                               const Icon(
// //                                 Icons.inventory_2,
// //                                 color: Color(0xFFD4AF37),
// //                                 size: 20,
// //                               ),
// //                               const SizedBox(height: 8),
// //                               Text(
// //                                 entry.key,
// //                                 style: const TextStyle(
// //                                   fontWeight: FontWeight.bold,
// //                                   fontSize: 16,
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 1),
// //                               Column(
// //                                 children: [
// //                                   Text(
// //                                     "$count قطعة",
// //                                     style: const TextStyle(
// //                                       fontSize: 14,
// //                                       fontWeight: FontWeight.w600,
// //                                     ),
// //                                   ),
// //                                   const SizedBox(height: 1),
// //                                   Text(
// //                                     "${weight.toStringAsFixed(2)} جم",
// //                                     style: const TextStyle(
// //                                       fontSize: 14,
// //                                       fontWeight: FontWeight.w600,
// //                                     ),
// //                                   ),
// //                                 ],
// //                               )
// //                             ],
// //                           ),
// //                         );
// //                       }).toList(),
// //                     ),
// //                     Card(
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(0),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             Wrap(
// //                               spacing: 2,
// //                               runSpacing: 2,
// //                               children: [
// //                                 for (final carat in ['18', '21', '22'])
// //                                   SizedBox(
// //                                     width: 110,
// //                                     child: Card(
// //                                       elevation: 2,
// //                                       child: Padding(
// //                                         padding: const EdgeInsets.all(10),
// //                                         child: Column(
// //                                           children: [
// //                                             Text(
// //                                               "عيار $carat",
// //                                               style: const TextStyle(
// //                                                 fontWeight: FontWeight.bold,
// //                                                 fontSize: 16,
// //                                               ),
// //                                             ),
// //                                             const SizedBox(height: 8),
// //                                             Text(
// //                                               "المسجل",
// //                                               style: TextStyle(
// //                                                 fontSize: 12,
// //                                                 color: Colors.grey[600],
// //                                               ),
// //                                             ),
// //                                             Text(
// //                                               "${registeredCarats[carat]!.toStringAsFixed(2)} جم",
// //                                               style: const TextStyle(
// //                                                 fontWeight: FontWeight.bold,
// //                                               ),
// //                                             ),
// //                                             const SizedBox(height: 6),
// //                                             Text(
// //                                               "المجرود",
// //                                               style: TextStyle(
// //                                                 fontSize: 12,
// //                                                 color: Colors.grey[600],
// //                                               ),
// //                                             ),
// //                                             Text(
// //                                               "${scannedCarats[carat]!.toStringAsFixed(2)} جم",
// //                                               style: const TextStyle(
// //                                                 fontWeight: FontWeight.bold,
// //                                               ),
// //                                             ),
// //                                           ],
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ),
// //                               ],
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     )
// //                   ],
// //                 ),
// //               const SizedBox(height: 16),

// //               ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.red,
// //                   minimumSize: const Size.fromHeight(45),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                 ),
// //                 icon: const Icon(Icons.warning, color: Colors.white),
// //                 label: const Text(
// //                   "عرض المفقود",
// //                   style: TextStyle(color: Colors.white),
// //                 ),
// //                 onPressed: () {
// //                   _calculateMissingItems();

// //                   if (missingByDepartment.isEmpty) {
// //                     _showNoMissingDialog();
// //                   } else {
// //                     _showMissingDialog();
// //                   }
// //                 },
// //               ),

// //               //_buildItemDetailsCard(),

// //               const SizedBox(height: 16),

// //               ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.green,
// //                   minimumSize: const Size.fromHeight(50),
// //                   shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12)),
// //                 ),
// //                 icon: const Icon(Icons.save, color: Colors.white),
// //                 onPressed: busy ? null : _saveInventory,
// //                 label: Text(
// //                   busy
// //                       ? _t("جارٍ الحفظ...", "Saving...")
// //                       : _t("حفظ في الجرد", "Save Inventory"),
// //                   style: const TextStyle(fontSize: 16, color: Colors.white),
// //                 ),
// //               ),
// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // // }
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

// // class InventoryDepartment extends StatefulWidget {
// //   const InventoryDepartment({super.key});

// //   @override
// //   State<InventoryDepartment> createState() => _InventoryDepartmentState();
// // }

// // class _InventoryDepartmentState extends State<InventoryDepartment> {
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
// //     return 'inventory_department_draft_$uid';
// //   }

// //   List<String> allDepartments = [];
// //   List<String> selectedDepartments = [];
// //   Map<String, Map<String, dynamic>> departmentsCount = {};
// //   Map<String, Map<String, dynamic>> scannedDepartmentsCount = {};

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
// //       if (selectedDepartments.isEmpty) return;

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
// //         final payload = result['payload'] as Map<String, dynamic>?;
// //         final kind = payload?['kind']?.toString();
// //         final type = payload?['type']?.toString();
// //         var category = result['category']?.toString();
// //         if (category == 'bullion') {
// //           category = 'سبائك';
// //         }

// //         if (!selectedDepartments.contains(kind) &&
// //             !selectedDepartments.contains(type) &&
// //             !selectedDepartments.contains(category)) {
// //           continue; // ⛔ تخطى العملية بالكامل
// //         }

// //         if (!epcs.contains(epc) &&
// //             !epcs.contains(result['epcHex']) &&
// //             !epcs.contains(result['qrCode'])) {
// //           /*setState(() {
// //             epcs.add(epc);
// //             itemsData[epc] = result;
// //           });*/
// //           _pendingEpcs.add(epc);
// //           itemsData[epc] = result;
// //           _calculateScannedDepartmentsCount();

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
// //     if (draftEpcs.isEmpty && selectedDepartments.isEmpty) {
// //       await prefs.remove(_draftKey);
// //       return;
// //     }
// //     await prefs.setString(
// //         _draftKey,
// //         jsonEncode({
// //           'epcs': draftEpcs,
// //           'departments': selectedDepartments,
// //         }));
// //   }

// //   Future<void> _restoreDraft() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final raw = prefs.getString(_draftKey);
// //     if (raw == null || !mounted) return;
// //     try {
// //       final draft = jsonDecode(raw) as Map<String, dynamic>;
// //       final savedEpcs = (draft['epcs'] as List? ?? []).map((e) => e.toString());
// //       final savedDepartments =
// //           (draft['departments'] as List? ?? []).map((e) => e.toString());
// //       setState(() {
// //         selectedDepartments = savedDepartments.toSet().toList();
// //         for (final savedEpc in savedEpcs) {
// //           final key = savedEpc.toUpperCase();
// //           final item = tagsLookup[key];
// //           if (item == null) continue;
// //           final epc = item['epcHex']?.toString() ?? savedEpc;
// //           if (!epcs.contains(epc)) epcs.add(epc);
// //           itemsData[epc] = item;
// //         }
// //       });
// //       _calculateDepartmentsCountFromLocal();
// //       _calculateScannedDepartmentsCount();
// //     } catch (_) {
// //       await prefs.remove(_draftKey);
// //     }
// //   }

// //   Future<void> _loadDepartments() async {
// //     final snapshot = await FS.itemsCol().get();

// //     final Set<String> kinds = {};
// //     kinds.add("سبائك");

// //     for (var doc in snapshot.docs) {
// //       final data = doc.data() as Map<String, dynamic>;

// //       final payload = data['payload'] ?? {};

// //       if (payload['kind'] != null && payload['kind'].toString().isNotEmpty) {
// //         kinds.add(payload['kind']);
// //       }

// //       if (payload['type'] != null && payload['type'].toString().isNotEmpty) {
// //         kinds.add(payload['type']);
// //       }
// //     }

// //     setState(() {
// //       allDepartments = kinds.toList();
// //     });
// //   }

// //   void _showDepartmentsDialog() async {
// //     await _loadDepartments();

// //     showDialog(
// //       context: context,
// //       builder: (context) {
// //         return StatefulBuilder(
// //           builder: (context, setDialogState) {
// //             return AlertDialog(
// //               title: Text(_t("اختر الأقسام", "Select Departments")),
// //               content: SizedBox(
// //                 width: double.maxFinite,
// //                 child: ListView(
// //                   shrinkWrap: true,
// //                   children: allDepartments.map((dept) {
// //                     final isSelected = selectedDepartments.contains(dept);

// //                     return CheckboxListTile(
// //                       value: isSelected,
// //                       title: Text(dept),
// //                       onChanged: (value) {
// //                         setDialogState(() {
// //                           if (value == true) {
// //                             selectedDepartments.add(dept);
// //                           } else {
// //                             selectedDepartments.remove(dept);
// //                           }
// //                         });
// //                       },
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //               actions: [
// //                 TextButton(
// //                   onPressed: () => Navigator.pop(context),
// //                   child: Text(_t("إلغاء", "Cancel")),
// //                 ),
// //                 ElevatedButton(
// //                   onPressed: () {
// //                     setState(() {}); // يحدث الشاشة الرئيسية
// //                     Navigator.pop(context);
// //                     _calculateDepartmentsCountFromLocal();
// //                     _persistDraft();
// //                   },
// //                   child: Text(_t("حفظ", "Save")),
// //                 ),
// //               ],
// //             );
// //           },
// //         );
// //       },
// //     );
// //   }

// //   void _calculateDepartmentsCountFromLocal() {
// //     if (selectedDepartments.isEmpty) {
// //       setState(() => departmentsCount.clear());
// //       return;
// //     }

// //     final selectedSet = selectedDepartments.toSet();

// //     Map<String, Map<String, dynamic>> tempCounts = {
// //       for (var dept in selectedDepartments)
// //         dept: {
// //           "count": 0,
// //           "weight": 0.0,
// //         }
// //     };

// //     for (var item in AllTags) {
// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;

// //       final kind = payload['kind']?.toString();
// //       final type = payload['type']?.toString();
// //       if (item['category'] == "bullion" && selectedSet.contains('سبائك')) {
// //         tempCounts['سبائك']!["count"]++;
// //         tempCounts['سبائك']!["weight"] +=
// //             double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// //       }

// //       if (kind != null && selectedSet.contains(kind)) {
// //         tempCounts[kind]!["count"]++;
// //         tempCounts[kind]!["weight"] +=
// //             double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
// //       }

// //       if (type != null && selectedSet.contains(type)) {
// //         tempCounts[type]!["count"]++;
// //       }
// //     }

// //     setState(() {
// //       departmentsCount = tempCounts;
// //     });
// //   }

// //   void _calculateScannedDepartmentsCount() {
// //     Map<String, Map<String, dynamic>> tempCounts = {};
// //     void addDept(String dept, double weight) {
// //       tempCounts.putIfAbsent(
// //         dept,
// //         () => {
// //           "count": 0,
// //           "weight": 0.0,
// //         },
// //       );

// //       tempCounts[dept]!["count"]++;
// //       tempCounts[dept]!["weight"] += weight;
// //     }

// //     for (var item in itemsData.values) {
// //       if (item == null) continue;

// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;
// //       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;

// //       final category = item['category']?.toString();
// //       print("CATEGORY: $category");

// //       final kind = payload['kind']?.toString();
// //       final type = payload['type']?.toString();
// //       if (category == 'bullion') {
// //         addDept('سبائك', weight);
// //       }

// //       if (kind != null) {
// //         addDept(kind, weight);
// //       }

// //       if (type != null) {
// //         addDept(type, weight);
// //       }
// //     }

// //     setState(() {
// //       scannedDepartmentsCount = tempCounts;
// //     });
// //   }

// //   Map<String, double> _calculateRegisteredCaratWeights() {
// //     Map<String, double> result = {
// //       '18': 0,
// //       '21': 0,
// //       '22': 0,
// //     };

// //     for (var item in AllTags) {
// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;

// //       final carat = payload['carat']?.toString() ?? '';

// //       if (carat == '18' || carat == '21' || carat == '22') {
// //         final weight =
// //             double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

// //         result[carat] = result[carat]! + weight;
// //       }
// //     }

// //     return result;
// //   }

// //   Map<String, double> _calculateScannedCaratWeights() {
// //     Map<String, double> result = {
// //       '18': 0,
// //       '21': 0,
// //       '22': 0,
// //     };

// //     for (var item in itemsData.values) {
// //       if (item == null) continue;

// //       final payload = item['payload'] as Map<String, dynamic>?;
// //       if (payload == null) continue;

// //       final carat = payload['carat']?.toString() ?? '';

// //       if (carat == '18' || carat == '21' || carat == '22') {
// //         final weight =
// //             double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

// //         result[carat] = result[carat]! + weight;
// //       }
// //     }

// //     return result;
// //   }

// //   Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

// //   void _calculateMissingItems() {
// //     missingByDepartment.clear();

// //     if (selectedDepartments.isEmpty) return;

// //     final selectedSet = selectedDepartments.toSet();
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
// //       if (category == 'bullion' && selectedSet.contains('سبائك')) {
// //         department = 'سبائك';
// //       } else if (kind != null && selectedSet.contains(kind)) {
// //         department = kind;
// //       } else if (type != null && selectedSet.contains(type)) {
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
// //                           elevation: 3,
// //                           margin: const EdgeInsets.symmetric(
// //                               horizontal: 8, vertical: 6),
// //                           child: Padding(
// //                             padding: const EdgeInsets.all(10),
// //                             child: Row(
// //                               crossAxisAlignment: CrossAxisAlignment.start,
// //                               children: [
// //                                 /// البيانات
// //                                 Expanded(
// //                                   child: Column(
// //                                     crossAxisAlignment:
// //                                         CrossAxisAlignment.start,
// //                                     children: [
// //                                       if (item['epcHex'] != null &&
// //                                           item['epcHex'].toString().isNotEmpty)
// //                                         Text("رقم الشريحة: ${item['epcHex']}"),
// //                                       if (payload['carat'] != null &&
// //                                           payload['carat']
// //                                               .toString()
// //                                               .isNotEmpty)
// //                                         Text("العيار: ${payload['carat']}"),
// //                                       if (payload['size'] != null &&
// //                                           payload['size'].toString().isNotEmpty)
// //                                         Text("المقاس: ${payload['size']}"),
// //                                       if (payload['weight'] != null)
// //                                         Text("الوزن: ${payload['weight']}"),
// //                                       if (payload['wage'] != null)
// //                                         Text("الاجر: ${payload['wage']}"),
// //                                       if (payload['notes'] != null)
// //                                         Text("الملاحظات: ${payload['notes']}"),
// //                                       if (item['createdAt'] != null)
// //                                         Text(
// //                                             "تاريخ الادخال: ${_formatDate(item['createdAt'])}"),
// //                                       if (payload['qrCode'] != null &&
// //                                           payload['qrCode']
// //                                               .toString()
// //                                               .isNotEmpty)
// //                                         Text("الكود: ${payload['qrCode']}"),
// //                                     ],
// //                                   ),
// //                                 ),

// //                                 const SizedBox(width: 10),

// //                                 /// الكود + زر الصور
// //                                 Column(
// //                                   mainAxisSize: MainAxisSize.min,
// //                                   children: [
// //                                     /// QR او Barcode
// //                                     if (payload['qrCode'] != null &&
// //                                         payload['qrCode'].toString().isNotEmpty)
// //                                       payload['showQr'] == true
// //                                           ? QrImageView(
// //                                               data: payload['qrCode'],
// //                                               size: 70,
// //                                             )
// //                                           : BarcodeWidget(
// //                                               barcode: Barcode.code128(),
// //                                               data: payload['qrCode'],
// //                                               width: 100,
// //                                               height: 40,
// //                                               drawText: false,
// //                                             ),

// //                                     const SizedBox(height: 8),

// //                                     /// زر الصور
// //                                     if (item['epcHex'] != null)
// //                                       IconButton(
// //                                         iconSize: 45,
// //                                         icon: const Icon(Icons.image,
// //                                             color: Colors.blue),
// //                                         onPressed: () async {
// //                                           final epcHex = item['epcHex'];
// //                                           final uid = FirebaseAuth
// //                                               .instance.currentUser!.uid;

// //                                           final storageRef = FirebaseStorage
// //                                               .instance
// //                                               .ref()
// //                                               .child('images')
// //                                               .child('users')
// //                                               .child(uid)
// //                                               .child(epcHex);

// //                                           try {
// //                                             final result =
// //                                                 await storageRef.listAll();

// //                                             if (result.items.isEmpty) {
// //                                               ScaffoldMessenger.of(context)
// //                                                   .showSnackBar(
// //                                                 const SnackBar(
// //                                                     content: Text(
// //                                                         "لا يوجد صور محفوظة")),
// //                                               );
// //                                               return;
// //                                             }

// //                                             final urls = await Future.wait(
// //                                               result.items.map((ref) =>
// //                                                   ref.getDownloadURL()),
// //                                             );

// //                                             showDialog(
// //                                               context: context,
// //                                               builder: (_) => Dialog(
// //                                                 child: Container(
// //                                                   padding:
// //                                                       const EdgeInsets.all(10),
// //                                                   width: double.maxFinite,
// //                                                   child: Column(
// //                                                     mainAxisSize:
// //                                                         MainAxisSize.min,
// //                                                     children: [
// //                                                       const Text(
// //                                                         "صور الشريحة",
// //                                                         style: TextStyle(
// //                                                           fontWeight:
// //                                                               FontWeight.bold,
// //                                                           fontSize: 16,
// //                                                         ),
// //                                                       ),
// //                                                       const SizedBox(
// //                                                           height: 10),
// //                                                       SizedBox(
// //                                                         height: 350,
// //                                                         child: ListView.builder(
// //                                                           scrollDirection:
// //                                                               Axis.horizontal,
// //                                                           itemCount:
// //                                                               urls.length,
// //                                                           itemBuilder: (_, i) =>
// //                                                               Padding(
// //                                                             padding:
// //                                                                 const EdgeInsets
// //                                                                     .all(6),
// //                                                             child:
// //                                                                 GestureDetector(
// //                                                               onTap: () {
// //                                                                 showDialog(
// //                                                                   context:
// //                                                                       context,
// //                                                                   barrierColor: Colors
// //                                                                       .black
// //                                                                       .withOpacity(
// //                                                                           0.9),
// //                                                                   builder: (_) =>
// //                                                                       GestureDetector(
// //                                                                     onTap: () =>
// //                                                                         Navigator.pop(
// //                                                                             context),
// //                                                                     child:
// //                                                                         Dialog(
// //                                                                       backgroundColor:
// //                                                                           Colors
// //                                                                               .transparent,
// //                                                                       insetPadding:
// //                                                                           const EdgeInsets
// //                                                                               .all(
// //                                                                               10),
// //                                                                       child:
// //                                                                           InteractiveViewer(
// //                                                                         minScale:
// //                                                                             0.8,
// //                                                                         maxScale:
// //                                                                             4,
// //                                                                         child: Image.network(
// //                                                                             urls[
// //                                                                                 i],
// //                                                                             fit:
// //                                                                                 BoxFit.contain),
// //                                                                       ),
// //                                                                     ),
// //                                                                   ),
// //                                                                 );
// //                                                               },
// //                                                               child: ClipRRect(
// //                                                                 borderRadius:
// //                                                                     BorderRadius
// //                                                                         .circular(
// //                                                                             10),
// //                                                                 child: Image
// //                                                                     .network(
// //                                                                   urls[i],
// //                                                                   width: 250,
// //                                                                   fit: BoxFit
// //                                                                       .cover,
// //                                                                 ),
// //                                                               ),
// //                                                             ),
// //                                                           ),
// //                                                         ),
// //                                                       ),
// //                                                       const SizedBox(
// //                                                           height: 10),
// //                                                       TextButton(
// //                                                         onPressed: () =>
// //                                                             Navigator.pop(
// //                                                                 context),
// //                                                         child:
// //                                                             const Text("إغلاق"),
// //                                                       ),
// //                                                     ],
// //                                                   ),
// //                                                 ),
// //                                               ),
// //                                             );
// //                                           } catch (e) {
// //                                             ScaffoldMessenger.of(context)
// //                                                 .showSnackBar(
// //                                               const SnackBar(
// //                                                   content:
// //                                                       Text("فشل تحميل الصور")),
// //                                             );
// //                                           }
// //                                         },
// //                                       ),
// //                                   ],
// //                                 ),
// //                               ],
// //                             ),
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

// //       final savedPower = pagePowers['inventoryDepartment'];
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
// //               AddEpcManualy(controller.text);
// //             },
// //             child: Text(_t("إضافة", "Add")),
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   void AddEpcManualy(String Epc) {
// //     SeuicUhfService.addEpcManualy(Epc);
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     final registeredCarats = _calculateRegisteredCaratWeights();
// //     final scannedCarats = _calculateScannedCaratWeights();
// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],
// //       appBar: AppBar(
// //         title: Text(_t('جرد الاقسام', 'Inventory Departments')),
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
// //       body: SingleChildScrollView(
// //         physics: const BouncingScrollPhysics(),
// //         child: Padding(
// //           padding: const EdgeInsets.all(16),
// //           child: Column(
// //             children: [
// //               if (msg != null)
// //                 Padding(
// //                   padding: const EdgeInsets.only(bottom: 12),
// //                   child: Text(
// //                     msg!,
// //                     style: const TextStyle(
// //                       color: Colors.green,
// //                       fontSize: 16,
// //                       fontWeight: FontWeight.w600,
// //                     ),
// //                   ),
// //                 ),
// //               Row(
// //                 mainAxisAlignment:
// //                     MainAxisAlignment.end, // يخلي النص دايمًا في اليمين
// //                 children: [
// //                   if (busy)
// //                     Row(
// //                       children: [
// //                         SizedBox(
// //                           width: 100,
// //                           child: LinearProgressIndicator(
// //                             value: saveProgress,
// //                             backgroundColor: Colors.grey[300],
// //                             color: Colors.green,
// //                             minHeight: 6,
// //                             borderRadius: BorderRadius.circular(8),
// //                           ),
// //                         ),
// //                         const SizedBox(width: 8),
// //                         Text(
// //                           '${(saveProgress * 100).toStringAsFixed(0)}%',
// //                           style: const TextStyle(
// //                             color: Colors.green,
// //                             fontWeight: FontWeight.bold,
// //                           ),
// //                         ),
// //                         const SizedBox(width: 16), // مسافة بسيطة قبل العداد
// //                       ],
// //                     ),
// //                   Text(
// //                     "${_t("كل العناصر المسجلة مسبقا", "Previously registered items")}: $itemsCount",
// //                     style: const TextStyle(
// //                       fontSize: 18,
// //                       fontWeight: FontWeight.bold,
// //                       color: Colors.black87,
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //               ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: const Color(0xFFD4AF37),
// //                   minimumSize: const Size.fromHeight(50),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                 ),
// //                 icon: const Icon(Icons.category, color: Colors.white),
// //                 onPressed: _showDepartmentsDialog,
// //                 label: Text(
// //                   _t("اختيار الأقسام", "Select Departments"),
// //                   style: const TextStyle(fontSize: 16, color: Colors.white),
// //                 ),
// //               ),

// //               if (departmentsCount.isNotEmpty) const SizedBox(height: 25),
// //               Padding(
// //                 padding: const EdgeInsets.only(),
// //                 child: Text(
// //                   _t("عدد الاقسام المسجة مسبقا", "Number of dept existed"),
// //                   style: const TextStyle(
// //                     color: Colors.black,
// //                     fontSize: 16,
// //                     fontWeight: FontWeight.bold,
// //                   ),
// //                 ),
// //               ),
// //               Padding(
// //                 padding: const EdgeInsets.symmetric(vertical: 12),
// //                 child: Wrap(
// //                   spacing: 10,
// //                   runSpacing: 10,
// //                   children: departmentsCount.entries.map((entry) {
// //                     return Container(
// //                       padding: const EdgeInsets.symmetric(
// //                           horizontal: 16, vertical: 10),
// //                       decoration: BoxDecoration(
// //                         color: const Color(0xFFD4AF37).withOpacity(0.15),
// //                         borderRadius: BorderRadius.circular(20),
// //                         border: Border.all(color: const Color(0xFFD4AF37)),
// //                       ),
// //                       child: Row(
// //                         mainAxisSize: MainAxisSize.min,
// //                         children: [
// //                           const Icon(Icons.category,
// //                               size: 18, color: Color(0xFFD4AF37)),
// //                           const SizedBox(width: 6),
// //                           Text(
// //                             "${entry.key}\n${entry.value['count']} قطعة\n${entry.value['weight'].toStringAsFixed(2)} جم",
// //                             style: const TextStyle(
// //                               fontWeight: FontWeight.bold,
// //                               color: Colors.black87,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     );
// //                   }).toList(),
// //                 ),
// //               ),
// //               const SizedBox(height: 16),

// //               if (scannedDepartmentsCount.isNotEmpty)
// //                 Column(
// //                   //crossAxisAlignment: CrossAxisAlignment.start,
// //                   children: [
// //                     Padding(
// //                       padding: const EdgeInsets.only(),
// //                       child: Text(
// //                         _t("العناصر التي تم جردها حسب القسم",
// //                             "Items inventoried by category"),
// //                         style: const TextStyle(
// //                           color: Colors.black,
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                     ),
// //                     const SizedBox(height: 16),

// //                     // 🔹 الكروت
// //                     Wrap(
// //                       spacing: 12,
// //                       runSpacing: 12,
// //                       children: scannedDepartmentsCount.entries.map((entry) {
// //                         final count = entry.value['count'];
// //                         final weight = entry.value['weight'];

// //                         return Container(
// //                           width: 130,
// //                           padding: const EdgeInsets.all(12),
// //                           decoration: BoxDecoration(
// //                             color: Colors.white,
// //                             borderRadius: BorderRadius.circular(16),
// //                             boxShadow: [
// //                               BoxShadow(
// //                                 color: Colors.black.withOpacity(0.05),
// //                                 blurRadius: 6,
// //                                 offset: const Offset(0, 3),
// //                               )
// //                             ],
// //                             border: Border.all(
// //                               color: const Color(0xFFD4AF37),
// //                               width: 1,
// //                             ),
// //                           ),
// //                           child: Column(
// //                             children: [
// //                               const Icon(
// //                                 Icons.inventory_2,
// //                                 color: Color(0xFFD4AF37),
// //                                 size: 20,
// //                               ),
// //                               const SizedBox(height: 8),
// //                               Text(
// //                                 entry.key,
// //                                 style: const TextStyle(
// //                                   fontWeight: FontWeight.bold,
// //                                   fontSize: 16,
// //                                   color: Colors.black87, // تم التعديل للوضوح
// //                                 ),
// //                               ),
// //                               const SizedBox(height: 1),
// //                               Column(
// //                                 children: [
// //                                   Text(
// //                                     "$count قطعة",
// //                                     style: const TextStyle(
// //                                       fontSize: 14,
// //                                       fontWeight:
// //                                           FontWeight.bold, // تم التعديل للوضوح
// //                                       color:
// //                                           Colors.black87, // تم التعديل للوضوح
// //                                     ),
// //                                   ),
// //                                   const SizedBox(height: 1),
// //                                   Text(
// //                                     "${weight.toStringAsFixed(2)} جم",
// //                                     style: const TextStyle(
// //                                       fontSize: 14,
// //                                       fontWeight:
// //                                           FontWeight.bold, // تم التعديل للوضوح
// //                                       color:
// //                                           Colors.black87, // تم التعديل للوضوح
// //                                     ),
// //                                   ),
// //                                 ],
// //                               )
// //                             ],
// //                           ),
// //                         );
// //                       }).toList(),
// //                     ),
// //                     Card(
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(0),
// //                         child: Column(
// //                           crossAxisAlignment: CrossAxisAlignment.start,
// //                           children: [
// //                             Wrap(
// //                               spacing: 2,
// //                               runSpacing: 2,
// //                               children: [
// //                                 for (final carat in ['18', '21', '22'])
// //                                   SizedBox(
// //                                     width: 110,
// //                                     child: Card(
// //                                       elevation: 2,
// //                                       child: Padding(
// //                                         padding: const EdgeInsets.all(10),
// //                                         child: Column(
// //                                           children: [
// //                                             Text(
// //                                               "عيار $carat",
// //                                               style: const TextStyle(
// //                                                 fontWeight: FontWeight.bold,
// //                                                 fontSize: 16,
// //                                               ),
// //                                             ),
// //                                             const SizedBox(height: 8),
// //                                             Text(
// //                                               "المسجل",
// //                                               style: TextStyle(
// //                                                 fontSize: 12,
// //                                                 color: Colors.grey[600],
// //                                               ),
// //                                             ),
// //                                             Text(
// //                                               "${registeredCarats[carat]!.toStringAsFixed(2)} جم",
// //                                               style: const TextStyle(
// //                                                 fontWeight: FontWeight.bold,
// //                                               ),
// //                                             ),
// //                                             const SizedBox(height: 6),
// //                                             Text(
// //                                               "المجرود",
// //                                               style: TextStyle(
// //                                                 fontSize: 12,
// //                                                 color: Colors.grey[600],
// //                                               ),
// //                                             ),
// //                                             Text(
// //                                               "${scannedCarats[carat]!.toStringAsFixed(2)} جم",
// //                                               style: const TextStyle(
// //                                                 fontWeight: FontWeight.bold,
// //                                               ),
// //                                             ),
// //                                           ],
// //                                         ),
// //                                       ),
// //                                     ),
// //                                   ),
// //                               ],
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     )
// //                   ],
// //                 ),
// //               const SizedBox(height: 16),

// //               ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.red,
// //                   minimumSize: const Size.fromHeight(45),
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(12),
// //                   ),
// //                 ),
// //                 icon: const Icon(Icons.warning, color: Colors.white),
// //                 label: const Text(
// //                   "عرض المفقود",
// //                   style: TextStyle(color: Colors.white),
// //                 ),
// //                 onPressed: () {
// //                   _calculateMissingItems();

// //                   if (missingByDepartment.isEmpty) {
// //                     _showNoMissingDialog();
// //                   } else {
// //                     _showMissingDialog();
// //                   }
// //                 },
// //               ),

// //               //_buildItemDetailsCard(),

// //               const SizedBox(height: 16),

// //               ElevatedButton.icon(
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.green,
// //                   minimumSize: const Size.fromHeight(50),
// //                   shape: RoundedRectangleBorder(
// //                       borderRadius: BorderRadius.circular(12)),
// //                 ),
// //                 icon: const Icon(Icons.save, color: Colors.white),
// //                 onPressed: busy ? null : _saveInventory,
// //                 label: Text(
// //                   busy
// //                       ? _t("جارٍ الحفظ...", "Saving...")
// //                       : _t("حفظ في الجرد", "Save Inventory"),
// //                   style: const TextStyle(fontSize: 16, color: Colors.white),
// //                 ),
// //               ),
// //             ],
// //           ),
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

// class InventoryDepartment extends StatefulWidget {
//   const InventoryDepartment({super.key});

//   @override
//   State<InventoryDepartment> createState() => _InventoryDepartmentState();
// }

// class _InventoryDepartmentState extends State<InventoryDepartment> {
//   List<String> epcs = [];
//   Map<String, Map<String, dynamic>?> itemsData = {};
//   bool isReading = false;
//   bool busy = false;
//   String? msg;
//   StreamSubscription<String>? _tagSubscription;
//   int itemsCount = 0;
//   double saveProgress = 0.0;
//   int savedCount = 0;
//   String _lang = 'ar';
//   String _t(String ar, String en) => _lang == 'ar' ? ar : en;
//   int _readerPower = 26; // القيمة الحالية
//   int _tempPower = 26; // قيمة السلايدر المؤقتة
//   List<Map<String, dynamic>> AllTags = [];
//   Timer? _uiUpdateTimer;
//   final Set<String> _pendingEpcs = {};
//   Map<String, Map<String, dynamic>> tagsLookup = {};
//   String get _draftKey {
//     final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
//     return 'inventory_department_draft_$uid';
//   }

//   List<String> allDepartments = [];
//   List<String> selectedDepartments = [];
//   Map<String, Map<String, dynamic>> departmentsCount = {};
//   Map<String, Map<String, dynamic>> scannedDepartmentsCount = {};

//   @override
//   void initState() {
//     super.initState();
//     //SeuicUhfService.sendBoolean(true);
//     //SeuicUhfService.listenForInitStatus(context);
//     _loadLanguage();
//     //_setPagePower();
//     _loadItemsCount();
//     //_loadSavedReaderPower();
//     GetAllEpcAndQr();
//     _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
//       if (!mounted) return;

//       if (_pendingEpcs.isNotEmpty) {
//         setState(() {
//           epcs.addAll(_pendingEpcs);
//           _pendingEpcs.clear();
//         });
//         _persistDraft();
//       }
//     });

//     _tagSubscription = SeuicUhfService.tagStream.listen((tag) async {
//       if (!mounted) return;
//       if (selectedDepartments.isEmpty) return;

//       final tags =
//           tag.split("ENTER").where((t) => t.trim().isNotEmpty).toList();

//       for (final raw in tags) {
//         final epc = raw;

//         /*final result = AllTags.firstWhere(
//               (e) =>
//           e['epcHex'] == epc.toUpperCase() ||
//               e['qrCode'] == epc,
//           orElse: () => {},
//         );
//         if (result.isEmpty) continue;*/
//         final result = tagsLookup[epc.toUpperCase()];
//         if (result == null) continue;
//         final payload = result['payload'] as Map<String, dynamic>?;
//         final kind = payload?['kind']?.toString();
//         final type = payload?['type']?.toString();
//         var category = result['category']?.toString();
//         if (category == 'bullion') {
//           category = 'سبائك';
//         }

//         if (!selectedDepartments.contains(kind) &&
//             !selectedDepartments.contains(type) &&
//             !selectedDepartments.contains(category)) {
//           continue; // ⛔ تخطى العملية بالكامل
//         }

//         if (!epcs.contains(epc) &&
//             !epcs.contains(result['epcHex']) &&
//             !epcs.contains(result['qrCode'])) {
//           /*setState(() {
//             epcs.add(epc);
//             itemsData[epc] = result;
//           });*/
//           _pendingEpcs.add(epc);
//           itemsData[epc] = result;
//           _calculateScannedDepartmentsCount();

//           /*final itemData = await FS.findItemByEpc(epc);
//           if (!mounted) return;
//           setState(() {
//             itemsData[epc] = itemData;
//           });*/
//         }
//       }
//     });

//     SeuicUhfService.open();
//   }

//   Future<void> GetAllEpcAndQr() async {
//     final allTags = await FS.getAllEpcAndQr();
//     tagsLookup = {};

//     for (var item in allTags) {
//       final epc = item['epcHex']?.toString().toUpperCase();
//       final qr = item['qrCode']?.toString().toUpperCase();

//       if (epc != null) {
//         tagsLookup[epc] = item;
//       }

//       if (qr != null) {
//         tagsLookup[qr] = item;
//       }
//     }

//     setState(() {
//       AllTags = allTags;
//     });
//     await _restoreDraft();
//   }

//   Future<void> _persistDraft() async {
//     final prefs = await SharedPreferences.getInstance();
//     final draftEpcs = {...epcs, ..._pendingEpcs}.toList();
//     if (draftEpcs.isEmpty && selectedDepartments.isEmpty) {
//       await prefs.remove(_draftKey);
//       return;
//     }
//     await prefs.setString(
//         _draftKey,
//         jsonEncode({
//           'epcs': draftEpcs,
//           'departments': selectedDepartments,
//         }));
//   }

//   Future<void> _restoreDraft() async {
//     final prefs = await SharedPreferences.getInstance();
//     final raw = prefs.getString(_draftKey);
//     if (raw == null || !mounted) return;
//     try {
//       final draft = jsonDecode(raw) as Map<String, dynamic>;
//       final savedEpcs = (draft['epcs'] as List? ?? []).map((e) => e.toString());
//       final savedDepartments =
//           (draft['departments'] as List? ?? []).map((e) => e.toString());
//       setState(() {
//         selectedDepartments = savedDepartments.toSet().toList();
//         for (final savedEpc in savedEpcs) {
//           final key = savedEpc.toUpperCase();
//           final item = tagsLookup[key];
//           if (item == null) continue;
//           final epc = item['epcHex']?.toString() ?? savedEpc;
//           if (!epcs.contains(epc)) epcs.add(epc);
//           itemsData[epc] = item;
//         }
//       });
//       _calculateDepartmentsCountFromLocal();
//       _calculateScannedDepartmentsCount();
//     } catch (_) {
//       await prefs.remove(_draftKey);
//     }
//   }

//   // ✅ دالة جديدة لحذف الجرد الحالي والبدء من جديد
//   Future<void> _clearDraft() async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text(_t("حذف الجرد الحالي", "Delete Current Inventory")),
//         content: Text(_t(
//             "هل أنت متأكد من حذف جميع العناصر المجرودة حالياً والبدء من جديد؟",
//             "Are you sure you want to delete all currently scanned items and start over?")),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, false),
//             child: Text(_t("إلغاء", "Cancel")),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(ctx, true),
//             child: Text(_t("حذف", "Delete"),
//                 style: const TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       setState(() {
//         epcs.clear();
//         itemsData.clear();
//         _pendingEpcs.clear();
//         scannedDepartmentsCount.clear();
//         missingByDepartment.clear();
//         msg = _t('تم حذف الجرد الحالي بنجاح',
//             'Current inventory deleted successfully');
//       });

//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove(_draftKey);
//     }
//   }

//   Future<void> _loadDepartments() async {
//     final snapshot = await FS.itemsCol().get();

//     final Set<String> kinds = {};
//     kinds.add("سبائك");

//     for (var doc in snapshot.docs) {
//       final data = doc.data() as Map<String, dynamic>;

//       final payload = data['payload'] ?? {};

//       if (payload['kind'] != null && payload['kind'].toString().isNotEmpty) {
//         kinds.add(payload['kind']);
//       }

//       if (payload['type'] != null && payload['type'].toString().isNotEmpty) {
//         kinds.add(payload['type']);
//       }
//     }

//     setState(() {
//       allDepartments = kinds.toList();
//     });
//   }

//   void _showDepartmentsDialog() async {
//     await _loadDepartments();

//     showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setDialogState) {
//             return AlertDialog(
//               title: Text(_t("اختر الأقسام", "Select Departments")),
//               content: SizedBox(
//                 width: double.maxFinite,
//                 child: ListView(
//                   shrinkWrap: true,
//                   children: allDepartments.map((dept) {
//                     final isSelected = selectedDepartments.contains(dept);

//                     return CheckboxListTile(
//                       value: isSelected,
//                       title: Text(dept),
//                       onChanged: (value) {
//                         setDialogState(() {
//                           if (value == true) {
//                             selectedDepartments.add(dept);
//                           } else {
//                             selectedDepartments.remove(dept);
//                           }
//                         });
//                       },
//                     );
//                   }).toList(),
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text(_t("إلغاء", "Cancel")),
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     setState(() {}); // يحدث الشاشة الرئيسية
//                     Navigator.pop(context);
//                     _calculateDepartmentsCountFromLocal();
//                     _persistDraft();
//                   },
//                   child: Text(_t("حفظ", "Save")),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   void _calculateDepartmentsCountFromLocal() {
//     if (selectedDepartments.isEmpty) {
//       setState(() => departmentsCount.clear());
//       return;
//     }

//     final selectedSet = selectedDepartments.toSet();

//     Map<String, Map<String, dynamic>> tempCounts = {
//       for (var dept in selectedDepartments)
//         dept: {
//           "count": 0,
//           "weight": 0.0,
//         }
//     };

//     for (var item in AllTags) {
//       final payload = item['payload'] as Map<String, dynamic>?;
//       if (payload == null) continue;

//       final kind = payload['kind']?.toString();
//       final type = payload['type']?.toString();
//       if (item['category'] == "bullion" && selectedSet.contains('سبائك')) {
//         tempCounts['سبائك']!["count"]++;
//         tempCounts['سبائك']!["weight"] +=
//             double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
//       }

//       if (kind != null && selectedSet.contains(kind)) {
//         tempCounts[kind]!["count"]++;
//         tempCounts[kind]!["weight"] +=
//             double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
//       }

//       if (type != null && selectedSet.contains(type)) {
//         tempCounts[type]!["count"]++;
//       }
//     }

//     setState(() {
//       departmentsCount = tempCounts;
//     });
//   }

//   void _calculateScannedDepartmentsCount() {
//     Map<String, Map<String, dynamic>> tempCounts = {};
//     void addDept(String dept, double weight) {
//       tempCounts.putIfAbsent(
//         dept,
//         () => {
//           "count": 0,
//           "weight": 0.0,
//         },
//       );

//       tempCounts[dept]!["count"]++;
//       tempCounts[dept]!["weight"] += weight;
//     }

//     for (var item in itemsData.values) {
//       if (item == null) continue;

//       final payload = item['payload'] as Map<String, dynamic>?;
//       if (payload == null) continue;
//       final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;

//       final category = item['category']?.toString();
//       print("CATEGORY: $category");

//       final kind = payload['kind']?.toString();
//       final type = payload['type']?.toString();
//       if (category == 'bullion') {
//         addDept('سبائك', weight);
//       }

//       if (kind != null) {
//         addDept(kind, weight);
//       }

//       if (type != null) {
//         addDept(type, weight);
//       }
//     }

//     setState(() {
//       scannedDepartmentsCount = tempCounts;
//     });
//   }

//   Map<String, double> _calculateRegisteredCaratWeights() {
//     Map<String, double> result = {
//       '18': 0,
//       '21': 0,
//       '22': 0,
//     };

//     for (var item in AllTags) {
//       final payload = item['payload'] as Map<String, dynamic>?;
//       if (payload == null) continue;

//       final carat = payload['carat']?.toString() ?? '';

//       if (carat == '18' || carat == '21' || carat == '22') {
//         final weight =
//             double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

//         result[carat] = result[carat]! + weight;
//       }
//     }

//     return result;
//   }

//   Map<String, double> _calculateScannedCaratWeights() {
//     Map<String, double> result = {
//       '18': 0,
//       '21': 0,
//       '22': 0,
//     };

//     for (var item in itemsData.values) {
//       if (item == null) continue;

//       final payload = item['payload'] as Map<String, dynamic>?;
//       if (payload == null) continue;

//       final carat = payload['carat']?.toString() ?? '';

//       if (carat == '18' || carat == '21' || carat == '22') {
//         final weight =
//             double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

//         result[carat] = result[carat]! + weight;
//       }
//     }

//     return result;
//   }

//   Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

//   void _calculateMissingItems() {
//     missingByDepartment.clear();

//     if (selectedDepartments.isEmpty) return;

//     final selectedSet = selectedDepartments.toSet();
//     final scannedEpcs = itemsData.keys.toSet();

//     for (var item in AllTags) {
//       final epc = item['epcHex']?.toString().toUpperCase();
//       if (epc == null) continue;

//       final payload = item['payload'] as Map<String, dynamic>?;
//       final QR = payload?['qrCode']?.toString();
//       if (payload == null) continue;

//       final kind = payload['kind']?.toString();
//       final type = payload['type']?.toString();
//       final category = item['category']?.toString().toLowerCase();

//       String? department;

//       // تحديد القسم
//       if (category == 'bullion' && selectedSet.contains('سبائك')) {
//         department = 'سبائك';
//       } else if (kind != null && selectedSet.contains(kind)) {
//         department = kind;
//       } else if (type != null && selectedSet.contains(type)) {
//         department = type;
//       }

//       if (department == null) continue;

//       // لو مش متجرد يبقى مفقود
//       if (!scannedEpcs.contains(epc) && !scannedEpcs.contains(QR)) {
//         missingByDepartment.putIfAbsent(department, () => []);
//         missingByDepartment[department]!.add(item);
//       }
//     }

//     setState(() {});
//   }

//   void _showMissingDialog() {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return Directionality(
//           textDirection: TextDirection.rtl,
//           child: Dialog(
//             child: SizedBox(
//               height: 600,
//               child: ListView(
//                 padding: const EdgeInsets.all(16),
//                 children: missingByDepartment.entries.map((entry) {
//                   final department = entry.key;
//                   final items = entry.value;

//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         "$department (${items.length})",
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.red,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       ...items.map((item) {
//                         final payload =
//                             item['payload'] as Map<String, dynamic>? ?? {};

//                         return Card(
//                           elevation: 3,
//                           margin: const EdgeInsets.symmetric(
//                               horizontal: 8, vertical: 6),
//                           child: Padding(
//                             padding: const EdgeInsets.all(10),
//                             child: Row(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 /// البيانات
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       if (item['epcHex'] != null &&
//                                           item['epcHex'].toString().isNotEmpty)
//                                         Text("رقم الشريحة: ${item['epcHex']}"),
//                                       if (payload['carat'] != null &&
//                                           payload['carat']
//                                               .toString()
//                                               .isNotEmpty)
//                                         Text("العيار: ${payload['carat']}"),
//                                       if (payload['size'] != null &&
//                                           payload['size'].toString().isNotEmpty)
//                                         Text("المقاس: ${payload['size']}"),
//                                       if (payload['weight'] != null)
//                                         Text("الوزن: ${payload['weight']}"),
//                                       if (payload['wage'] != null)
//                                         Text("الاجر: ${payload['wage']}"),
//                                       if (payload['notes'] != null)
//                                         Text("الملاحظات: ${payload['notes']}"),
//                                       if (item['createdAt'] != null)
//                                         Text(
//                                             "تاريخ الادخال: ${_formatDate(item['createdAt'])}"),
//                                       if (payload['qrCode'] != null &&
//                                           payload['qrCode']
//                                               .toString()
//                                               .isNotEmpty)
//                                         Text("الكود: ${payload['qrCode']}"),
//                                     ],
//                                   ),
//                                 ),

//                                 const SizedBox(width: 10),

//                                 /// الكود + زر الصور
//                                 Column(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     /// QR او Barcode
//                                     if (payload['qrCode'] != null &&
//                                         payload['qrCode'].toString().isNotEmpty)
//                                       payload['showQr'] == true
//                                           ? QrImageView(
//                                               data: payload['qrCode'],
//                                               size: 70,
//                                             )
//                                           : BarcodeWidget(
//                                               barcode: Barcode.code128(),
//                                               data: payload['qrCode'],
//                                               width: 100,
//                                               height: 40,
//                                               drawText: false,
//                                             ),

//                                     const SizedBox(height: 8),

//                                     /// زر الصور
//                                     if (item['epcHex'] != null)
//                                       IconButton(
//                                         iconSize: 45,
//                                         icon: const Icon(Icons.image,
//                                             color: Colors.blue),
//                                         onPressed: () async {
//                                           final epcHex = item['epcHex'];
//                                           final uid = FirebaseAuth
//                                               .instance.currentUser!.uid;

//                                           final storageRef = FirebaseStorage
//                                               .instance
//                                               .ref()
//                                               .child('images')
//                                               .child('users')
//                                               .child(uid)
//                                               .child(epcHex);

//                                           try {
//                                             final result =
//                                                 await storageRef.listAll();

//                                             if (result.items.isEmpty) {
//                                               ScaffoldMessenger.of(context)
//                                                   .showSnackBar(
//                                                 const SnackBar(
//                                                     content: Text(
//                                                         "لا يوجد صور محفوظة")),
//                                               );
//                                               return;
//                                             }

//                                             final urls = await Future.wait(
//                                               result.items.map((ref) =>
//                                                   ref.getDownloadURL()),
//                                             );

//                                             showDialog(
//                                               context: context,
//                                               builder: (_) => Dialog(
//                                                 child: Container(
//                                                   padding:
//                                                       const EdgeInsets.all(10),
//                                                   width: double.maxFinite,
//                                                   child: Column(
//                                                     mainAxisSize:
//                                                         MainAxisSize.min,
//                                                     children: [
//                                                       const Text(
//                                                         "صور الشريحة",
//                                                         style: TextStyle(
//                                                           fontWeight:
//                                                               FontWeight.bold,
//                                                           fontSize: 16,
//                                                         ),
//                                                       ),
//                                                       const SizedBox(
//                                                           height: 10),
//                                                       SizedBox(
//                                                         height: 350,
//                                                         child: ListView.builder(
//                                                           scrollDirection:
//                                                               Axis.horizontal,
//                                                           itemCount:
//                                                               urls.length,
//                                                           itemBuilder: (_, i) =>
//                                                               Padding(
//                                                             padding:
//                                                                 const EdgeInsets
//                                                                     .all(6),
//                                                             child:
//                                                                 GestureDetector(
//                                                               onTap: () {
//                                                                 showDialog(
//                                                                   context:
//                                                                       context,
//                                                                   barrierColor: Colors
//                                                                       .black
//                                                                       .withOpacity(
//                                                                           0.9),
//                                                                   builder: (_) =>
//                                                                       GestureDetector(
//                                                                     onTap: () =>
//                                                                         Navigator.pop(
//                                                                             context),
//                                                                     child:
//                                                                         Dialog(
//                                                                       backgroundColor:
//                                                                           Colors
//                                                                               .transparent,
//                                                                       insetPadding:
//                                                                           const EdgeInsets
//                                                                               .all(
//                                                                               10),
//                                                                       child:
//                                                                           InteractiveViewer(
//                                                                         minScale:
//                                                                             0.8,
//                                                                         maxScale:
//                                                                             4,
//                                                                         child: Image.network(
//                                                                             urls[
//                                                                                 i],
//                                                                             fit:
//                                                                                 BoxFit.contain),
//                                                                       ),
//                                                                     ),
//                                                                   ),
//                                                                 );
//                                                               },
//                                                               child: ClipRRect(
//                                                                 borderRadius:
//                                                                     BorderRadius
//                                                                         .circular(
//                                                                             10),
//                                                                 child: Image
//                                                                     .network(
//                                                                   urls[i],
//                                                                   width: 250,
//                                                                   fit: BoxFit
//                                                                       .cover,
//                                                                 ),
//                                                               ),
//                                                             ),
//                                                           ),
//                                                         ),
//                                                       ),
//                                                       const SizedBox(
//                                                           height: 10),
//                                                       TextButton(
//                                                         onPressed: () =>
//                                                             Navigator.pop(
//                                                                 context),
//                                                         child:
//                                                             const Text("إغلاق"),
//                                                       ),
//                                                     ],
//                                                   ),
//                                                 ),
//                                               ),
//                                             );
//                                           } catch (e) {
//                                             ScaffoldMessenger.of(context)
//                                                 .showSnackBar(
//                                               const SnackBar(
//                                                   content:
//                                                       Text("فشل تحميل الصور")),
//                                             );
//                                           }
//                                         },
//                                       ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }),
//                       const SizedBox(height: 16),
//                     ],
//                   );
//                 }).toList(),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   String _formatDate(dynamic timestamp) {
//     if (timestamp == null) return "";

//     final date = timestamp.toDate(); // تحويل من Timestamp لـ DateTime

//     return "${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} "
//         "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
//   }

//   void _showNoMissingDialog() {
//     showDialog(
//       context: context,
//       builder: (_) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(16),
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: const [
//               Icon(
//                 Icons.verified,
//                 color: Colors.green,
//                 size: 60,
//               ),
//               SizedBox(height: 12),
//               Text(
//                 "لا يوجد عناصر مفقودة",
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               SizedBox(height: 6),
//               Text(
//                 "تم جرد جميع العناصر بنجاح",
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("حسناً"),
//             )
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _loadLanguage() async {
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _lang = prefs.getString('languageCode') ?? 'ar';
//     });
//   }

//   Future<void> _loadSavedReaderPower() async {
//     final prefs = await SharedPreferences.getInstance();
//     final powerJson = prefs.getString('pagePowers');

//     if (powerJson != null) {
//       final Map<String, dynamic> pagePowers =
//           Map<String, dynamic>.from(json.decode(powerJson));

//       final savedPower = pagePowers['inventoryDepartment'];
//       if (savedPower != null) {
//         setState(() {
//           _readerPower = savedPower;
//           _tempPower = savedPower;
//         });

//         // تطبيق القوة فعليًا على القارئ
//         await SeuicUhfService.setPower(savedPower);
//       }
//     }
//   }

//   void showAppMessage(BuildContext context, String msg) {
//     final isSuccess = msg.contains('تمت') ||
//         msg.contains('تم') ||
//         msg.contains('written') ||
//         msg.contains('Saved');

//     ScaffoldMessenger.of(context).clearSnackBars();

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Directionality(
//           textDirection: ui.TextDirection.rtl,
//           child: Text(msg),
//         ),
//         backgroundColor: isSuccess ? Colors.green : Colors.red,
//         duration: const Duration(seconds: 2),
//         behavior: SnackBarBehavior.floating,
//         margin: const EdgeInsets.all(16),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(8),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _tagSubscription?.cancel();
//     _uiUpdateTimer?.cancel();
//     super.dispose();
//   }

//   Future<void> _loadItemsCount() async {
//     final count = await FS.getItemsCount();
//     setState(() {
//       itemsCount = count;
//     });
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
//     // ✅ تشغيل وضع إبقاء الشاشة مفتوحة
//     await WakelockPlus.enable();

//     try {
//       final total = epcs.length;
//       int done = 0;
//       for (final epc in epcs) {
//         final itemData = itemsData[epc]; // ✅ البيانات الخاصة بالشريحة
//         if (itemData != null && itemData.isNotEmpty) {
//           await FS.upsertInventory(
//               itemData['epcHex'], itemData); // ✅ ابعتها مع الحفظ
//         }
//         done++;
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
//       });
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.remove(_draftKey);
//     } catch (e) {
//       setState(() => msg = _t('فشل الحفظ: $e', 'Save failed: $e'));
//     } finally {
//       // ✅ إيقاف إبقاء الشاشة بعد الانتهاء
//       await WakelockPlus.disable();
//       setState(() => busy = false);
//     }
//   }

//   void _showManualEpcDialog() {
//     final controller = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         title: Text(_t("إدخال الشريحة يدويًا", "Enter Tag Manually")),
//         content: TextField(
//           controller: controller,
//           decoration: InputDecoration(
//             labelText: _t("رقم الشريحة (EPC)", "Tag EPC"),
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: Text(_t("إلغاء", "Cancel")),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(ctx);
//               AddEpcManualy(controller.text);
//             },
//             child: Text(_t("إضافة", "Add")),
//           ),
//         ],
//       ),
//     );
//   }

//   void AddEpcManualy(String Epc) {
//     SeuicUhfService.addEpcManualy(Epc);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final registeredCarats = _calculateRegisteredCaratWeights();
//     final scannedCarats = _calculateScannedCaratWeights();
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: Text(_t('جرد الاقسام', 'Inventory Departments')),
//         backgroundColor: const Color(0xFFD4AF37),
//         actions: [
//           // ✅ زر حذف الجرد الحالي
//           IconButton(
//             icon: const Icon(Icons.delete_sweep, color: Colors.white),
//             tooltip: _t('حذف الجرد الحالي', 'Clear Current Inventory'),
//             onPressed: busy ? null : _clearDraft,
//           ),
//         ],
//         elevation: 2,
//         shape: const RoundedRectangleBorder(
//           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         backgroundColor: const Color(0xFFD4AF37),
//         tooltip: _t("إدخال شريحة يدوي", "Manual Tag"),
//         onPressed: _showManualEpcDialog,
//         child: const Icon(Icons.add),
//       ),
//       body: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               if (msg != null)
//                 Padding(
//                   padding: const EdgeInsets.only(bottom: 12),
//                   child: Text(
//                     msg!,
//                     style: const TextStyle(
//                       color: Colors.green,
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                 ),
//               Row(
//                 mainAxisAlignment:
//                     MainAxisAlignment.end, // يخلي النص دايمًا في اليمين
//                 children: [
//                   if (busy)
//                     Row(
//                       children: [
//                         SizedBox(
//                           width: 100,
//                           child: LinearProgressIndicator(
//                             value: saveProgress,
//                             backgroundColor: Colors.grey[300],
//                             color: Colors.green,
//                             minHeight: 6,
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           '${(saveProgress * 100).toStringAsFixed(0)}%',
//                           style: const TextStyle(
//                             color: Colors.green,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         const SizedBox(width: 16), // مسافة بسيطة قبل العداد
//                       ],
//                     ),
//                   Text(
//                     "${_t("كل العناصر المسجلة مسبقا", "Previously registered items")}: $itemsCount",
//                     style: const TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.black87,
//                     ),
//                   ),
//                 ],
//               ),
//               ElevatedButton.icon(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFFD4AF37),
//                   minimumSize: const Size.fromHeight(50),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 icon: const Icon(Icons.category, color: Colors.white),
//                 onPressed: _showDepartmentsDialog,
//                 label: Text(
//                   _t("اختيار الأقسام", "Select Departments"),
//                   style: const TextStyle(fontSize: 16, color: Colors.white),
//                 ),
//               ),

//               if (departmentsCount.isNotEmpty) const SizedBox(height: 25),
//               Padding(
//                 padding: const EdgeInsets.only(),
//                 child: Text(
//                   _t("عدد الاقسام المسجة مسبقا", "Number of dept existed"),
//                   style: const TextStyle(
//                     color: Colors.black,
//                     fontSize: 16,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//               Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 12),
//                 child: Wrap(
//                   spacing: 10,
//                   runSpacing: 10,
//                   children: departmentsCount.entries.map((entry) {
//                     return Container(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 16, vertical: 10),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFD4AF37).withOpacity(0.15),
//                         borderRadius: BorderRadius.circular(20),
//                         border: Border.all(color: const Color(0xFFD4AF37)),
//                       ),
//                       child: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           const Icon(Icons.category,
//                               size: 18, color: Color(0xFFD4AF37)),
//                           const SizedBox(width: 6),
//                           Text(
//                             "${entry.key}\n${entry.value['count']} قطعة\n${entry.value['weight'].toStringAsFixed(2)} جم",
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               if (scannedDepartmentsCount.isNotEmpty)
//                 Column(
//                   //crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.only(),
//                       child: Text(
//                         _t("العناصر التي تم جردها حسب القسم",
//                             "Items inventoried by category"),
//                         style: const TextStyle(
//                           color: Colors.black,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 16),

//                     // 🔹 الكروت
//                     Wrap(
//                       spacing: 12,
//                       runSpacing: 12,
//                       children: scannedDepartmentsCount.entries.map((entry) {
//                         final count = entry.value['count'];
//                         final weight = entry.value['weight'];

//                         return Container(
//                           width: 130,
//                           padding: const EdgeInsets.all(12),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             borderRadius: BorderRadius.circular(16),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.05),
//                                 blurRadius: 6,
//                                 offset: const Offset(0, 3),
//                               )
//                             ],
//                             border: Border.all(
//                               color: const Color(0xFFD4AF37),
//                               width: 1,
//                             ),
//                           ),
//                           child: Column(
//                             children: [
//                               const Icon(
//                                 Icons.inventory_2,
//                                 color: Color(0xFFD4AF37),
//                                 size: 20,
//                               ),
//                               const SizedBox(height: 8),
//                               Text(
//                                 entry.key,
//                                 style: const TextStyle(
//                                   fontWeight: FontWeight.bold,
//                                   fontSize: 16,
//                                   color: Colors.black87, // تم التعديل للوضوح
//                                 ),
//                               ),
//                               const SizedBox(height: 1),
//                               Column(
//                                 children: [
//                                   Text(
//                                     "$count قطعة",
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       fontWeight:
//                                           FontWeight.bold, // تم التعديل للوضوح
//                                       color:
//                                           Colors.black87, // تم التعديل للوضوح
//                                     ),
//                                   ),
//                                   const SizedBox(height: 1),
//                                   Text(
//                                     "${weight.toStringAsFixed(2)} جم",
//                                     style: const TextStyle(
//                                       fontSize: 14,
//                                       fontWeight:
//                                           FontWeight.bold, // تم التعديل للوضوح
//                                       color:
//                                           Colors.black87, // تم التعديل للوضوح
//                                     ),
//                                   ),
//                                 ],
//                               )
//                             ],
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                     Card(
//                       child: Padding(
//                         padding: const EdgeInsets.all(0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Wrap(
//                               spacing: 2,
//                               runSpacing: 2,
//                               children: [
//                                 for (final carat in ['18', '21', '22'])
//                                   SizedBox(
//                                     width: 110,
//                                     child: Card(
//                                       elevation: 2,
//                                       child: Padding(
//                                         padding: const EdgeInsets.all(10),
//                                         child: Column(
//                                           children: [
//                                             Text(
//                                               "عيار $carat",
//                                               style: const TextStyle(
//                                                 fontWeight: FontWeight.bold,
//                                                 fontSize: 16,
//                                               ),
//                                             ),
//                                             const SizedBox(height: 8),
//                                             Text(
//                                               "المسجل",
//                                               style: TextStyle(
//                                                 fontSize: 12,
//                                                 color: Colors.grey[600],
//                                               ),
//                                             ),
//                                             Text(
//                                               "${registeredCarats[carat]!.toStringAsFixed(2)} جم",
//                                               style: const TextStyle(
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                             const SizedBox(height: 6),
//                                             Text(
//                                               "المجرود",
//                                               style: TextStyle(
//                                                 fontSize: 12,
//                                                 color: Colors.grey[600],
//                                               ),
//                                             ),
//                                             Text(
//                                               "${scannedCarats[carat]!.toStringAsFixed(2)} جم",
//                                               style: const TextStyle(
//                                                 fontWeight: FontWeight.bold,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                   ],
//                 ),
//               const SizedBox(height: 16),

//               ElevatedButton.icon(
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.red,
//                   minimumSize: const Size.fromHeight(45),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 icon: const Icon(Icons.warning, color: Colors.white),
//                 label: const Text(
//                   "عرض المفقود",
//                   style: TextStyle(color: Colors.white),
//                 ),
//                 onPressed: () {
//                   _calculateMissingItems();

//                   if (missingByDepartment.isEmpty) {
//                     _showNoMissingDialog();
//                   } else {
//                     _showMissingDialog();
//                   }
//                 },
//               ),

//               //_buildItemDetailsCard(),

//               const SizedBox(height: 16),

//               // ✅ تم تعديل هذا الجزء لوضع زر الحفظ وزر الحذف بجوار بعضهما
//               Row(
//                 children: [
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.green,
//                         minimumSize: const Size.fromHeight(50),
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                       ),
//                       icon: const Icon(Icons.save, color: Colors.white),
//                       onPressed: busy ? null : _saveInventory,
//                       label: Text(
//                         busy
//                             ? _t("جارٍ الحفظ...", "Saving...")
//                             : _t("حفظ في الجرد", "Save Inventory"),
//                         style:
//                             const TextStyle(fontSize: 16, color: Colors.white),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                   // زر الحذف
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.red,
//                       minimumSize: const Size(50, 50),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                     ),
//                     onPressed: busy ? null : _clearDraft,
//                     child: const Icon(Icons.delete, color: Colors.white),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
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

class InventoryDepartment extends StatefulWidget {
  const InventoryDepartment({super.key});

  @override
  State<InventoryDepartment> createState() => _InventoryDepartmentState();
}

class _InventoryDepartmentState extends State<InventoryDepartment> {
  List<String> epcs = [];
  Map<String, Map<String, dynamic>?> itemsData = {};
  bool isReading = false;
  bool busy = false;
  String? msg;
  StreamSubscription<String>? _tagSubscription;
  int itemsCount = 0;
  double saveProgress = 0.0;
  int savedCount = 0;
  String _lang = 'ar';
  String _t(String ar, String en) => _lang == 'ar' ? ar : en;
  int _readerPower = 26; // القيمة الحالية
  int _tempPower = 26; // قيمة السلايدر المؤقتة
  List<Map<String, dynamic>> AllTags = [];
  Timer? _uiUpdateTimer;
  final Set<String> _pendingEpcs = {};
  Map<String, Map<String, dynamic>> tagsLookup = {};

  // ✅ كاش روابط الصور (static عشان يفضل شغال حتى لو خرجت ودخلت الصفحة تاني)
  static final Map<String, List<String>> _imagesCache = {};

  String get _draftKey {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
    return 'inventory_department_draft_$uid';
  }

  List<String> allDepartments = [];
  List<String> selectedDepartments = [];
  Map<String, Map<String, dynamic>> departmentsCount = {};
  Map<String, Map<String, dynamic>> scannedDepartmentsCount = {};

  @override
  void initState() {
    super.initState();
    //SeuicUhfService.sendBoolean(true);
    //SeuicUhfService.listenForInitStatus(context);
    _loadLanguage();
    //_setPagePower();
    _loadItemsCount();
    //_loadSavedReaderPower();
    GetAllEpcAndQr();
    _uiUpdateTimer = Timer.periodic(const Duration(milliseconds: 300), (_) {
      if (!mounted) return;

      if (_pendingEpcs.isNotEmpty) {
        setState(() {
          epcs.addAll(_pendingEpcs);
          _pendingEpcs.clear();
        });
        _persistDraft();
      }
    });

    _tagSubscription = SeuicUhfService.tagStream.listen((tag) async {
      if (!mounted) return;
      if (selectedDepartments.isEmpty) return;

      final tags =
          tag.split("ENTER").where((t) => t.trim().isNotEmpty).toList();

      for (final raw in tags) {
        final epc = raw;

        final result = tagsLookup[epc.toUpperCase()];
        if (result == null) continue;
        final payload = result['payload'] as Map<String, dynamic>?;
        final kind = payload?['kind']?.toString();
        final type = payload?['type']?.toString();
        var category = result['category']?.toString();
        if (category == 'bullion') {
          category = 'سبائك';
        }

        if (!selectedDepartments.contains(kind) &&
            !selectedDepartments.contains(type) &&
            !selectedDepartments.contains(category)) {
          continue; // ⛔ تخطى العملية بالكامل
        }

        if (!epcs.contains(epc) &&
            !epcs.contains(result['epcHex']) &&
            !epcs.contains(result['qrCode'])) {
          _pendingEpcs.add(epc);
          itemsData[epc] = result;
          _calculateScannedDepartmentsCount();
        }
      }
    });

    SeuicUhfService.open();
  }

  Future<void> GetAllEpcAndQr() async {
    final allTags = await FS.getAllEpcAndQr();
    tagsLookup = {};

    for (var item in allTags) {
      final epc = item['epcHex']?.toString().toUpperCase();
      final qr = item['qrCode']?.toString().toUpperCase();

      if (epc != null) {
        tagsLookup[epc] = item;
      }

      if (qr != null) {
        tagsLookup[qr] = item;
      }
    }

    setState(() {
      AllTags = allTags;
    });
    await _restoreDraft();
  }

  Future<void> _persistDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final draftEpcs = {...epcs, ..._pendingEpcs}.toList();
    if (draftEpcs.isEmpty && selectedDepartments.isEmpty) {
      await prefs.remove(_draftKey);
      return;
    }
    await prefs.setString(
        _draftKey,
        jsonEncode({
          'epcs': draftEpcs,
          'departments': selectedDepartments,
        }));
  }

  Future<void> _restoreDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null || !mounted) return;
    try {
      final draft = jsonDecode(raw) as Map<String, dynamic>;
      final savedEpcs = (draft['epcs'] as List? ?? []).map((e) => e.toString());
      final savedDepartments =
          (draft['departments'] as List? ?? []).map((e) => e.toString());
      setState(() {
        selectedDepartments = savedDepartments.toSet().toList();
        for (final savedEpc in savedEpcs) {
          final key = savedEpc.toUpperCase();
          final item = tagsLookup[key];
          if (item == null) continue;
          final epc = item['epcHex']?.toString() ?? savedEpc;
          if (!epcs.contains(epc)) epcs.add(epc);
          itemsData[epc] = item;
        }
      });
      _calculateDepartmentsCountFromLocal();
      _calculateScannedDepartmentsCount();
    } catch (_) {
      await prefs.remove(_draftKey);
    }
  }

  // ✅ دالة جديدة لحذف الجرد الحالي والبدء من جديد
  Future<void> _clearDraft() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t("حذف الجرد الحالي", "Delete Current Inventory")),
        content: Text(_t(
            "هل أنت متأكد من حذف جميع العناصر المجرودة حالياً والبدء من جديد؟",
            "Are you sure you want to delete all currently scanned items and start over?")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(_t("إلغاء", "Cancel")),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(_t("حذف", "Delete"),
                style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        epcs.clear();
        itemsData.clear();
        _pendingEpcs.clear();
        scannedDepartmentsCount.clear();
        missingByDepartment.clear();
        msg = _t('تم حذف الجرد الحالي بنجاح',
            'Current inventory deleted successfully');
      });

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftKey);
    }
  }

  Future<void> _loadDepartments() async {
    final snapshot = await FS.itemsCol().get();

    final Set<String> kinds = {};
    kinds.add("سبائك");

    for (var doc in snapshot.docs) {
      final data = doc.data() as Map<String, dynamic>;

      final payload = data['payload'] ?? {};

      if (payload['kind'] != null && payload['kind'].toString().isNotEmpty) {
        kinds.add(payload['kind']);
      }

      if (payload['type'] != null && payload['type'].toString().isNotEmpty) {
        kinds.add(payload['type']);
      }
    }

    setState(() {
      allDepartments = kinds.toList();
    });
  }

  void _showDepartmentsDialog() async {
    await _loadDepartments();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(_t("اختر الأقسام", "Select Departments")),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView(
                  shrinkWrap: true,
                  children: allDepartments.map((dept) {
                    final isSelected = selectedDepartments.contains(dept);

                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(dept),
                      onChanged: (value) {
                        setDialogState(() {
                          if (value == true) {
                            selectedDepartments.add(dept);
                          } else {
                            selectedDepartments.remove(dept);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(_t("إلغاء", "Cancel")),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {}); // يحدث الشاشة الرئيسية
                    Navigator.pop(context);
                    _calculateDepartmentsCountFromLocal();
                    _persistDraft();
                  },
                  child: Text(_t("حفظ", "Save")),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _calculateDepartmentsCountFromLocal() {
    if (selectedDepartments.isEmpty) {
      setState(() => departmentsCount.clear());
      return;
    }

    final selectedSet = selectedDepartments.toSet();

    Map<String, Map<String, dynamic>> tempCounts = {
      for (var dept in selectedDepartments)
        dept: {
          "count": 0,
          "weight": 0.0,
        }
    };

    for (var item in AllTags) {
      final payload = item['payload'] as Map<String, dynamic>?;
      if (payload == null) continue;

      final kind = payload['kind']?.toString();
      final type = payload['type']?.toString();
      if (item['category'] == "bullion" && selectedSet.contains('سبائك')) {
        tempCounts['سبائك']!["count"]++;
        tempCounts['سبائك']!["weight"] +=
            double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
      }

      if (kind != null && selectedSet.contains(kind)) {
        tempCounts[kind]!["count"]++;
        tempCounts[kind]!["weight"] +=
            double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;
      }

      if (type != null && selectedSet.contains(type)) {
        tempCounts[type]!["count"]++;
      }
    }

    setState(() {
      departmentsCount = tempCounts;
    });
  }

  void _calculateScannedDepartmentsCount() {
    Map<String, Map<String, dynamic>> tempCounts = {};
    void addDept(String dept, double weight) {
      tempCounts.putIfAbsent(
        dept,
        () => {
          "count": 0,
          "weight": 0.0,
        },
      );

      tempCounts[dept]!["count"]++;
      tempCounts[dept]!["weight"] += weight;
    }

    for (var item in itemsData.values) {
      if (item == null) continue;

      final payload = item['payload'] as Map<String, dynamic>?;
      if (payload == null) continue;
      final weight = double.tryParse(payload['weight']?.toString() ?? "0") ?? 0;

      final category = item['category']?.toString();
      print("CATEGORY: $category");

      final kind = payload['kind']?.toString();
      final type = payload['type']?.toString();
      if (category == 'bullion') {
        addDept('سبائك', weight);
      }

      if (kind != null) {
        addDept(kind, weight);
      }

      if (type != null) {
        addDept(type, weight);
      }
    }

    setState(() {
      scannedDepartmentsCount = tempCounts;
    });
  }

  Map<String, double> _calculateRegisteredCaratWeights() {
    Map<String, double> result = {
      '18': 0,
      '21': 0,
      '22': 0,
    };

    for (var item in AllTags) {
      final payload = item['payload'] as Map<String, dynamic>?;
      if (payload == null) continue;

      final carat = payload['carat']?.toString() ?? '';

      if (carat == '18' || carat == '21' || carat == '22') {
        final weight =
            double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

        result[carat] = result[carat]! + weight;
      }
    }

    return result;
  }

  Map<String, double> _calculateScannedCaratWeights() {
    Map<String, double> result = {
      '18': 0,
      '21': 0,
      '22': 0,
    };

    for (var item in itemsData.values) {
      if (item == null) continue;

      final payload = item['payload'] as Map<String, dynamic>?;
      if (payload == null) continue;

      final carat = payload['carat']?.toString() ?? '';

      if (carat == '18' || carat == '21' || carat == '22') {
        final weight =
            double.tryParse(payload['weight']?.toString() ?? '0') ?? 0;

        result[carat] = result[carat]! + weight;
      }
    }

    return result;
  }

  Map<String, List<Map<String, dynamic>>> missingByDepartment = {};

  void _calculateMissingItems() {
    missingByDepartment.clear();

    if (selectedDepartments.isEmpty) return;

    final selectedSet = selectedDepartments.toSet();
    final scannedEpcs = itemsData.keys.toSet();

    for (var item in AllTags) {
      final epc = item['epcHex']?.toString().toUpperCase();
      if (epc == null) continue;

      final payload = item['payload'] as Map<String, dynamic>?;
      final QR = payload?['qrCode']?.toString();
      if (payload == null) continue;

      final kind = payload['kind']?.toString();
      final type = payload['type']?.toString();
      final category = item['category']?.toString().toLowerCase();

      String? department;

      // تحديد القسم
      if (category == 'bullion' && selectedSet.contains('سبائك')) {
        department = 'سبائك';
      } else if (kind != null && selectedSet.contains(kind)) {
        department = kind;
      } else if (type != null && selectedSet.contains(type)) {
        department = type;
      }

      if (department == null) continue;

      // لو مش متجرد يبقى مفقود
      if (!scannedEpcs.contains(epc) && !scannedEpcs.contains(QR)) {
        missingByDepartment.putIfAbsent(department, () => []);
        missingByDepartment[department]!.add(item);
      }
    }

    setState(() {});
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
                        child: GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              barrierColor: Colors.black.withOpacity(0.9),
                              builder: (_) => GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Dialog(
                                  backgroundColor: Colors.transparent,
                                  insetPadding: const EdgeInsets.all(10),
                                  child: InteractiveViewer(
                                    minScale: 0.8,
                                    maxScale: 4,
                                    child: Image.network(
                                      urls[i],
                                      cacheWidth: 1600,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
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

  void _showMissingDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Dialog(
            child: SizedBox(
              height: 600,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: missingByDepartment.entries.map((entry) {
                  final department = entry.key;
                  final items = entry.value;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$department (${items.length})",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...items.map((item) {
                        final payload =
                            item['payload'] as Map<String, dynamic>? ?? {};

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 6),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                /// البيانات
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (item['epcHex'] != null &&
                                          item['epcHex'].toString().isNotEmpty)
                                        Text("رقم الشريحة: ${item['epcHex']}"),
                                      if (payload['carat'] != null &&
                                          payload['carat']
                                              .toString()
                                              .isNotEmpty)
                                        Text("العيار: ${payload['carat']}"),
                                      if (payload['size'] != null &&
                                          payload['size'].toString().isNotEmpty)
                                        Text("المقاس: ${payload['size']}"),
                                      if (payload['weight'] != null)
                                        Text("الوزن: ${payload['weight']}"),
                                      if (payload['wage'] != null)
                                        Text("الاجر: ${payload['wage']}"),
                                      if (payload['notes'] != null)
                                        Text("الملاحظات: ${payload['notes']}"),
                                      if (item['createdAt'] != null)
                                        Text(
                                            "تاريخ الادخال: ${_formatDate(item['createdAt'])}"),
                                      if (payload['qrCode'] != null &&
                                          payload['qrCode']
                                              .toString()
                                              .isNotEmpty)
                                        Text("الكود: ${payload['qrCode']}"),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 10),

                                /// الكود + زر الصور
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    /// QR او Barcode
                                    if (payload['qrCode'] != null &&
                                        payload['qrCode'].toString().isNotEmpty)
                                      payload['showQr'] == true
                                          ? QrImageView(
                                              data: payload['qrCode'],
                                              size: 70,
                                            )
                                          : BarcodeWidget(
                                              barcode: Barcode.code128(),
                                              data: payload['qrCode'],
                                              width: 100,
                                              height: 40,
                                              drawText: false,
                                            ),

                                    const SizedBox(height: 8),

                                    /// زر الصور (بأسلوب محسّن مع كاش ولودر)
                                    if (item['epcHex'] != null)
                                      IconButton(
                                        iconSize: 45,
                                        icon: const Icon(Icons.image,
                                            color: Colors.blue),
                                        onPressed: () => _showItemImages(
                                            item['epcHex']?.toString()),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return "";

    final date = timestamp.toDate(); // تحويل من Timestamp لـ DateTime

    return "${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} "
        "${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}";
  }

  void _showNoMissingDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.verified,
                color: Colors.green,
                size: 60,
              ),
              SizedBox(height: 12),
              Text(
                "لا يوجد عناصر مفقودة",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                "تم جرد جميع العناصر بنجاح",
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("حسناً"),
            )
          ],
        );
      },
    );
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lang = prefs.getString('languageCode') ?? 'ar';
    });
  }

  Future<void> _loadSavedReaderPower() async {
    final prefs = await SharedPreferences.getInstance();
    final powerJson = prefs.getString('pagePowers');

    if (powerJson != null) {
      final Map<String, dynamic> pagePowers =
          Map<String, dynamic>.from(json.decode(powerJson));

      final savedPower = pagePowers['inventoryDepartment'];
      if (savedPower != null) {
        setState(() {
          _readerPower = savedPower;
          _tempPower = savedPower;
        });

        // تطبيق القوة فعليًا على القارئ
        await SeuicUhfService.setPower(savedPower);
      }
    }
  }

  void showAppMessage(BuildContext context, String msg) {
    final isSuccess = msg.contains('تمت') ||
        msg.contains('تم') ||
        msg.contains('written') ||
        msg.contains('Saved');

    ScaffoldMessenger.of(context).clearSnackBars();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Directionality(
          textDirection: ui.TextDirection.rtl,
          child: Text(msg),
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tagSubscription?.cancel();
    _uiUpdateTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadItemsCount() async {
    final count = await FS.getItemsCount();
    setState(() {
      itemsCount = count;
    });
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
    // ✅ تشغيل وضع إبقاء الشاشة مفتوحة
    await WakelockPlus.enable();

    try {
      final total = epcs.length;
      int done = 0;
      for (final epc in epcs) {
        final itemData = itemsData[epc]; // ✅ البيانات الخاصة بالشريحة
        if (itemData != null && itemData.isNotEmpty) {
          await FS.upsertInventory(
              itemData['epcHex'], itemData); // ✅ ابعتها مع الحفظ
        }
        done++;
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
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_draftKey);
    } catch (e) {
      setState(() => msg = _t('فشل الحفظ: $e', 'Save failed: $e'));
    } finally {
      // ✅ إيقاف إبقاء الشاشة بعد الانتهاء
      await WakelockPlus.disable();
      setState(() => busy = false);
    }
  }

  void _showManualEpcDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_t("إدخال الشريحة يدويًا", "Enter Tag Manually")),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: _t("رقم الشريحة (EPC)", "Tag EPC"),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(_t("إلغاء", "Cancel")),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              AddEpcManualy(controller.text);
            },
            child: Text(_t("إضافة", "Add")),
          ),
        ],
      ),
    );
  }

  void AddEpcManualy(String Epc) {
    SeuicUhfService.addEpcManualy(Epc);
  }

  @override
  Widget build(BuildContext context) {
    final registeredCarats = _calculateRegisteredCaratWeights();
    final scannedCarats = _calculateScannedCaratWeights();
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(_t('جرد الاقسام', 'Inventory Departments')),
        backgroundColor: const Color(0xFFD4AF37),
        actions: [
          // ✅ زر حذف الجرد الحالي
          IconButton(
            icon: const Icon(Icons.delete_sweep, color: Colors.white),
            tooltip: _t('حذف الجرد الحالي', 'Clear Current Inventory'),
            onPressed: busy ? null : _clearDraft,
          ),
        ],
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFD4AF37),
        tooltip: _t("إدخال شريحة يدوي", "Manual Tag"),
        onPressed: _showManualEpcDialog,
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (msg != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    msg!,
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.end, // يخلي النص دايمًا في اليمين
                children: [
                  if (busy)
                    Row(
                      children: [
                        SizedBox(
                          width: 100,
                          child: LinearProgressIndicator(
                            value: saveProgress,
                            backgroundColor: Colors.grey[300],
                            color: Colors.green,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(saveProgress * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 16), // مسافة بسيطة قبل العداد
                      ],
                    ),
                  Text(
                    "${_t("كل العناصر المسجلة مسبقا", "Previously registered items")}: $itemsCount",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4AF37),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.category, color: Colors.white),
                onPressed: _showDepartmentsDialog,
                label: Text(
                  _t("اختيار الأقسام", "Select Departments"),
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),

              if (departmentsCount.isNotEmpty) const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.only(),
                child: Text(
                  _t("عدد الاقسام المسجة مسبقا", "Number of dept existed"),
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: departmentsCount.entries.map((entry) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFD4AF37)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.category,
                              size: 18, color: Color(0xFFD4AF37)),
                          const SizedBox(width: 6),
                          Text(
                            "${entry.key}\n${entry.value['count']} قطعة\n${entry.value['weight'].toStringAsFixed(2)} جم",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),

              if (scannedDepartmentsCount.isNotEmpty)
                Column(
                  //crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(),
                      child: Text(
                        _t("العناصر التي تم جردها حسب القسم",
                            "Items inventoried by category"),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 🔹 الكروت
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: scannedDepartmentsCount.entries.map((entry) {
                        final count = entry.value['count'];
                        final weight = entry.value['weight'];

                        return Container(
                          width: 130,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              )
                            ],
                            border: Border.all(
                              color: const Color(0xFFD4AF37),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.inventory_2,
                                color: Color(0xFFD4AF37),
                                size: 20,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                entry.key,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.black87, // تم التعديل للوضوح
                                ),
                              ),
                              const SizedBox(height: 1),
                              Column(
                                children: [
                                  Text(
                                    "$count قطعة",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight:
                                          FontWeight.bold, // تم التعديل للوضوح
                                      color:
                                          Colors.black87, // تم التعديل للوضوح
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    "${weight.toStringAsFixed(2)} جم",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight:
                                          FontWeight.bold, // تم التعديل للوضوح
                                      color:
                                          Colors.black87, // تم التعديل للوضوح
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 2,
                              runSpacing: 2,
                              children: [
                                for (final carat in ['18', '21', '22'])
                                  SizedBox(
                                    width: 110,
                                    child: Card(
                                      elevation: 2,
                                      child: Padding(
                                        padding: const EdgeInsets.all(10),
                                        child: Column(
                                          children: [
                                            Text(
                                              "عيار $carat",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              "المسجل",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            Text(
                                              "${registeredCarats[carat]!.toStringAsFixed(2)} جم",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              "المجرود",
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            Text(
                                              "${scannedCarats[carat]!.toStringAsFixed(2)} جم",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    )
                  ],
                ),
              const SizedBox(height: 16),

              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size.fromHeight(45),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.warning, color: Colors.white),
                label: const Text(
                  "عرض المفقود",
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () {
                  _calculateMissingItems();

                  if (missingByDepartment.isEmpty) {
                    _showNoMissingDialog();
                  } else {
                    _showMissingDialog();
                  }
                },
              ),

              //_buildItemDetailsCard(),

              const SizedBox(height: 16),

              // ✅ تم تعديل هذا الجزء لوضع زر الحفظ وزر الحذف بجوار بعضهما
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.save, color: Colors.white),
                      onPressed: busy ? null : _saveInventory,
                      label: Text(
                        busy
                            ? _t("جارٍ الحفظ...", "Saving...")
                            : _t("حفظ في الجرد", "Save Inventory"),
                        style:
                            const TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // زر الحذف
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(50, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: busy ? null : _clearDraft,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
