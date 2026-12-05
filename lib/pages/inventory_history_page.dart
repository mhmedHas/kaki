// // // import 'package:cloud_firestore/cloud_firestore.dart';
// // // import 'package:flutter/material.dart';
// // // import 'package:intl/intl.dart';
// // // import '../services/firestore_service.dart';

// // // class InventoryHistoryPage extends StatefulWidget {
// // //   const InventoryHistoryPage({super.key});

// // //   @override
// // //   State<InventoryHistoryPage> createState() => _InventoryHistoryPageState();
// // // }

// // // class _InventoryHistoryPageState extends State<InventoryHistoryPage> {
// // //   String _searchQuery = '';
// // //   final TextEditingController _searchController = TextEditingController();

// // //   @override
// // //   void dispose() {
// // //     _searchController.dispose();
// // //     super.dispose();
// // //   }

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       backgroundColor: Colors.grey[100],
// // //       appBar: AppBar(
// // //         title: const Text('سجل الجرد'),
// // //         backgroundColor: const Color(0xFFD4AF37),
// // //         elevation: 2,
// // //         shape: const RoundedRectangleBorder(
// // //           borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
// // //         ),
// // //       ),
// // //       body: Column(
// // //         children: [
// // //           // 🔍 شريط البحث
// // //           Padding(
// // //             padding: const EdgeInsets.all(12.0),
// // //             child: TextField(
// // //               controller: _searchController,
// // //               decoration: InputDecoration(
// // //                 hintText: 'ابحث برقم الشريحة (EPC) أو الباركود...',
// // //                 prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
// // //                 suffixIcon: _searchQuery.isNotEmpty
// // //                     ? IconButton(
// // //                         icon: const Icon(Icons.clear),
// // //                         onPressed: () {
// // //                           _searchController.clear();
// // //                           setState(() => _searchQuery = '');
// // //                         },
// // //                       )
// // //                     : null,
// // //                 filled: true,
// // //                 fillColor: Colors.white,
// // //                 border: OutlineInputBorder(
// // //                   borderRadius: BorderRadius.circular(12),
// // //                   borderSide: BorderSide.none,
// // //                 ),
// // //               ),
// // //               onChanged: (val) {
// // //                 setState(() => _searchQuery = val.trim().toUpperCase());
// // //               },
// // //             ),
// // //           ),

// // //           // 📋 قائمة العناصر
// // //           Expanded(
// // //             child: StreamBuilder<QuerySnapshot>(
// // //               stream: FS
// // //                   .invCol()
// // //                   .orderBy('lastSeenAt', descending: true)
// // //                   .snapshots(),
// // //               builder: (context, snapshot) {
// // //                 if (snapshot.connectionState == ConnectionState.waiting) {
// // //                   return const Center(
// // //                     child: CircularProgressIndicator(color: Color(0xFFD4AF37)),
// // //                   );
// // //                 }

// // //                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// // //                   return Center(
// // //                     child: Column(
// // //                       mainAxisAlignment: MainAxisAlignment.center,
// // //                       children: [
// // //                         Icon(Icons.inventory_2_outlined,
// // //                             size: 80, color: Colors.grey.shade400),
// // //                         const SizedBox(height: 16),
// // //                         const Text(
// // //                           'لا يوجد سجل جرد حتى الآن',
// // //                           style: TextStyle(fontSize: 16, color: Colors.grey),
// // //                         ),
// // //                       ],
// // //                     ),
// // //                   );
// // //                 }

// // //                 // فلترة العناصر حسب البحث
// // //                 final docs = snapshot.data!.docs.where((doc) {
// // //                   final data = doc.data() as Map<String, dynamic>;
// // //                   final epc = (data['epcHex'] ?? '').toString().toUpperCase();
// // //                   final payload =
// // //                       data['payload'] as Map<String, dynamic>? ?? {};
// // //                   final qr = (payload['qrCode'] ?? '').toString().toUpperCase();
// // //                   return epc.contains(_searchQuery) ||
// // //                       qr.contains(_searchQuery);
// // //                 }).toList();

// // //                 if (docs.isEmpty) {
// // //                   return const Center(
// // //                     child: Text('لا توجد نتائج مطابقة للبحث'),
// // //                   );
// // //                 }

// // //                 return ListView.builder(
// // //                   padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
// // //                   itemCount: docs.length,
// // //                   itemBuilder: (context, index) {
// // //                     final data = docs[index].data() as Map<String, dynamic>;
// // //                     return _buildHistoryCard(data);
// // //                   },
// // //                 );
// // //               },
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _buildHistoryCard(Map<String, dynamic> data) {
// // //     final payload = data['payload'] as Map<String, dynamic>? ?? {};
// // //     final epcHex = data['epcHex'] ?? '';
// // //     final category = data['category'] ?? '';
// // //     final lastSeenAt = (data['lastSeenAt'] as Timestamp?)?.toDate();

// // //     String dateStr = 'غير متوفر';
// // //     if (lastSeenAt != null) {
// // //       dateStr = DateFormat('yyyy/MM/dd - hh:mm a').format(lastSeenAt);
// // //     }

// // //     // تحديد أيقونة ولون القسم
// // //     IconData catIcon = Icons.help_outline;
// // //     Color catColor = Colors.grey;
// // //     String catName = 'غير محدد';

// // //     switch (category) {
// // //       case 'gold':
// // //         catIcon = Icons.workspace_premium;
// // //         catColor = const Color(0xFFD4AF37);
// // //         catName = 'ذهب';
// // //         break;
// // //       case 'bullion':
// // //         catIcon = Icons.account_balance;
// // //         catColor = const Color(0xFFD4AF37);
// // //         catName = 'سبائك';
// // //         break;
// // //       case 'gem':
// // //         catIcon = Icons.diamond;
// // //         catColor = Colors.purple;
// // //         catName = 'أحجار';
// // //         break;
// // //       case 'scrap':
// // //         catIcon = Icons.recycling;
// // //         catColor = Colors.orange;
// // //         catName = 'كسر';
// // //         break;
// // //     }

// // //     return Card(
// // //       margin: const EdgeInsets.only(bottom: 12),
// // //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
// // //       elevation: 2,
// // //       child: ExpansionTile(
// // //         leading: CircleAvatar(
// // //           backgroundColor: catColor.withOpacity(0.15),
// // //           child: Icon(catIcon, color: catColor),
// // //         ),
// // //         title: Text(
// // //           epcHex.isNotEmpty ? epcHex : 'بدون شريحة',
// // //           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
// // //         ),
// // //         subtitle: Text(
// // //           'التاريخ: $dateStr',
// // //           style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
// // //         ),
// // //         children: [
// // //           Padding(
// // //             padding: const EdgeInsets.all(16.0),
// // //             child: Column(
// // //               crossAxisAlignment: CrossAxisAlignment.start,
// // //               children: [
// // //                 _row(Icons.category, 'القسم', catName),
// // //                 if (payload['carat'] != null)
// // //                   _row(Icons.grade, 'العيار', '${payload['carat']}'),
// // //                 if (payload['weight'] != null)
// // //                   _row(Icons.scale, 'الوزن', '${payload['weight']} جم'),
// // //                 if (payload['wage'] != null)
// // //                   _row(Icons.attach_money, 'المصنعية', '${payload['wage']}'),
// // //                 if (payload['cost'] != null)
// // //                   _row(Icons.payments, 'التكلفة', '${payload['cost']}'),
// // //                 if (payload['type'] != null)
// // //                   _row(Icons.diamond, 'نوع الحجر', '${payload['type']}'),
// // //                 if (payload['qrCode'] != null)
// // //                   _row(Icons.qr_code, 'الباركود', '${payload['qrCode']}'),
// // //               ],
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }

// // //   Widget _row(IconData icon, String label, String value) {
// // //     return Padding(
// // //       padding: const EdgeInsets.symmetric(vertical: 4),
// // //       child: Row(
// // //         children: [
// // //           Icon(icon, size: 16, color: Colors.grey.shade600),
// // //           const SizedBox(width: 8),
// // //           Text(
// // //             '$label: ',
// // //             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
// // //           ),
// // //           Expanded(
// // //             child: Text(
// // //               value,
// // //               style: const TextStyle(fontSize: 13),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'dart:ui' as ui;

// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:firebase_storage/firebase_storage.dart';
// // import 'package:qr_flutter/qr_flutter.dart';
// // import 'package:barcode_widget/barcode_widget.dart';
// // import '../services/firestore_service.dart';

// // class InventoryHistoryPage extends StatefulWidget {
// //   const InventoryHistoryPage({super.key});

// //   @override
// //   State<InventoryHistoryPage> createState() => _InventoryHistoryPageState();
// // }

// // class _InventoryHistoryPageState extends State<InventoryHistoryPage> {
// //   String _searchQuery = '';
// //   final TextEditingController _searchController = TextEditingController();

// //   List<Map<String, dynamic>> _allTags = [];
// //   bool _isLoadingTags = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _fetchAllTags();
// //   }

// //   @override
// //   void dispose() {
// //     _searchController.dispose();
// //     super.dispose();
// //   }

// //   // ✅ جلب كل القطع من النظام عشان نحسب المفقود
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
// //       debugPrint("Error fetching tags: $e");
// //     }
// //   }

// //   // ✅ دالة حساب المفقود
// //   void _calculateAndShowMissing(List<QueryDocumentSnapshot> scannedDocs) {
// //     if (_allTags.isEmpty) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(
// //             content:
// //                 Text('جاري تحميل بيانات المخزون... يرجى المحاولة بعد قليل')),
// //       );
// //       return;
// //     }

// //     // 1. تجميع كل اللي اتقرا (EPC + QR)
// //     final scannedSet = <String>{};
// //     for (var doc in scannedDocs) {
// //       final data = doc.data() as Map<String, dynamic>;
// //       final payload = data['payload'] as Map<String, dynamic>? ?? {};
// //       final epc = (data['epcHex'] ?? '').toString().trim().toUpperCase();
// //       final qr = (payload['qrCode'] ?? '').toString().trim().toUpperCase();
// //       if (epc.isNotEmpty) scannedSet.add(epc);
// //       if (qr.isNotEmpty) scannedSet.add(qr);
// //     }

// //     final missingByDepartment = <String, List<Map<String, dynamic>>>{};

// //     // 2. المقارنة
// //     for (var item in _allTags) {
// //       final epc = item['epcHex']?.toString().trim().toUpperCase();
// //       final payload = item['payload'] as Map<String, dynamic>? ?? {};
// //       final qr = (payload['qrCode'] ?? item['qrCode'])
// //           ?.toString()
// //           .trim()
// //           .toUpperCase();

// //       // هل القطعة دي اتقرت؟
// //       bool isScanned = false;
// //       if (epc != null && epc.isNotEmpty && scannedSet.contains(epc))
// //         isScanned = true;
// //       if (qr != null && qr.isNotEmpty && scannedSet.contains(qr))
// //         isScanned = true;

// //       if (!isScanned) {
// //         // تحديد القسم
// //         final kind = payload['kind']?.toString();
// //         final type = payload['type']?.toString();
// //         final category = item['category']?.toString().toLowerCase();

// //         String department = 'غير محدد';
// //         if (category == 'bullion') {
// //           department = 'سبائك';
// //         } else if (category == 'gem') {
// //           department = 'أحجار';
// //         } else if (kind != null && kind.trim().isNotEmpty) {
// //           department = kind;
// //         } else if (type != null && type.trim().isNotEmpty) {
// //           department = type;
// //         }

// //         missingByDepartment.putIfAbsent(department, () => []);
// //         missingByDepartment[department]!.add(item);
// //       }
// //     }

// //     if (missingByDepartment.isEmpty) {
// //       _showNoMissingDialog();
// //       return;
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

// //     // ترتيب الأقسام (غير محدد في الآخر)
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
// //     } catch (_) {
// //       if (!mounted) return;
// //       ScaffoldMessenger.of(context)
// //           .showSnackBar(const SnackBar(content: Text("فشل تحميل الصور")));
// //     }
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.grey[100],
// //       appBar: AppBar(
// //         title: const Text('سجل الجرد'),
// //         backgroundColor: const Color(0xFFD4AF37),
// //         elevation: 2,
// //         shape: const RoundedRectangleBorder(
// //             borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
// //       ),
// //       body: StreamBuilder<QuerySnapshot>(
// //         stream: FS.invCol().orderBy('lastSeenAt', descending: true).snapshots(),
// //         builder: (context, snapshot) {
// //           if (snapshot.connectionState == ConnectionState.waiting) {
// //             return const Center(
// //                 child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
// //           }

// //           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
// //             return Center(
// //               child: Column(
// //                 mainAxisAlignment: MainAxisAlignment.center,
// //                 children: [
// //                   Icon(Icons.inventory_2_outlined,
// //                       size: 80, color: Colors.grey.shade400),
// //                   const SizedBox(height: 16),
// //                   const Text('لا يوجد سجل جرد حتى الآن',
// //                       style: TextStyle(fontSize: 16, color: Colors.grey)),
// //                 ],
// //               ),
// //             );
// //           }

// //           final allDocs = snapshot.data!.docs;

// //           // فلترة العناصر حسب البحث
// //           final filteredDocs = allDocs.where((doc) {
// //             if (_searchQuery.isEmpty) return true;
// //             final data = doc.data() as Map<String, dynamic>;
// //             final epc = (data['epcHex'] ?? '').toString().toUpperCase();
// //             final payload = data['payload'] as Map<String, dynamic>? ?? {};
// //             final qr = (payload['qrCode'] ?? '').toString().toUpperCase();
// //             return epc.contains(_searchQuery) || qr.contains(_searchQuery);
// //           }).toList();

// //           return Column(
// //             children: [
// //               // ✅ الهيدر (الإحصائيات + زر المفقود + البحث)
// //               Container(
// //                 padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
// //                 decoration: BoxDecoration(color: Colors.white, boxShadow: [
// //                   BoxShadow(
// //                       color: Colors.black.withOpacity(.05),
// //                       blurRadius: 6,
// //                       offset: const Offset(0, 2))
// //                 ]),
// //                 child: Column(
// //                   children: [
// //                     Row(
// //                       children: [
// //                         _statChip(Icons.inventory_2, 'تم جردها', allDocs.length,
// //                             Colors.green),
// //                         const SizedBox(width: 8),
// //                         _statChip(
// //                             Icons.warning,
// //                             'مفقود',
// //                             _isLoadingTags
// //                                 ? 0
// //                                 : (_allTags.length - allDocs.length)
// //                                     .clamp(0, _allTags.length),
// //                             Colors.red),
// //                         const SizedBox(width: 8),
// //                         Expanded(
// //                           child: ElevatedButton.icon(
// //                             style: ElevatedButton.styleFrom(
// //                               backgroundColor: Colors.red,
// //                               shape: RoundedRectangleBorder(
// //                                   borderRadius: BorderRadius.circular(10)),
// //                               padding: const EdgeInsets.symmetric(vertical: 12),
// //                             ),
// //                             icon: _isLoadingTags
// //                                 ? const SizedBox(
// //                                     width: 16,
// //                                     height: 16,
// //                                     child: CircularProgressIndicator(
// //                                         color: Colors.white, strokeWidth: 2))
// //                                 : const Icon(Icons.assignment_late,
// //                                     color: Colors.white, size: 20),
// //                             label: const Text("عرض المفقود",
// //                                 style: TextStyle(
// //                                     color: Colors.white,
// //                                     fontWeight: FontWeight.bold,
// //                                     fontSize: 13)),
// //                             onPressed: _isLoadingTags
// //                                 ? null
// //                                 : () => _calculateAndShowMissing(allDocs),
// //                           ),
// //                         ),
// //                       ],
// //                     ),
// //                     const SizedBox(height: 12),
// //                     TextField(
// //                       controller: _searchController,
// //                       decoration: InputDecoration(
// //                         hintText: 'ابحث برقم الشريحة (EPC) أو الباركود...',
// //                         prefixIcon:
// //                             const Icon(Icons.search, color: Color(0xFFD4AF37)),
// //                         suffixIcon: _searchQuery.isNotEmpty
// //                             ? IconButton(
// //                                 icon: const Icon(Icons.clear),
// //                                 onPressed: () {
// //                                   _searchController.clear();
// //                                   setState(() => _searchQuery = '');
// //                                 })
// //                             : null,
// //                         filled: true,
// //                         fillColor: Colors.grey[100],
// //                         border: OutlineInputBorder(
// //                             borderRadius: BorderRadius.circular(12),
// //                             borderSide: BorderSide.none),
// //                         contentPadding: const EdgeInsets.symmetric(
// //                             horizontal: 16, vertical: 12),
// //                         isDense: true,
// //                       ),
// //                       onChanged: (val) => setState(
// //                           () => _searchQuery = val.trim().toUpperCase()),
// //                     ),
// //                   ],
// //                 ),
// //               ),

// //               // ✅ قائمة العناصر
// //               Expanded(
// //                 child: filteredDocs.isEmpty
// //                     ? const Center(child: Text('لا توجد نتائج مطابقة للبحث'))
// //                     : ListView.builder(
// //                         padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
// //                         itemCount: filteredDocs.length,
// //                         itemBuilder: (context, index) {
// //                           final data = filteredDocs[index].data()
// //                               as Map<String, dynamic>;
// //                           return _buildHistoryCard(data);
// //                         },
// //                       ),
// //               ),
// //             ],
// //           );
// //         },
// //       ),
// //     );
// //   }

// //   Widget _statChip(IconData icon, String label, int value, Color color) {
// //     return Container(
// //       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
// //       decoration: BoxDecoration(
// //           color: color.withOpacity(0.1),
// //           borderRadius: BorderRadius.circular(10),
// //           border: Border.all(color: color.withOpacity(0.3))),
// //       child: Row(
// //         children: [
// //           Icon(icon, color: color, size: 18),
// //           const SizedBox(width: 6),
// //           Column(
// //             crossAxisAlignment: CrossAxisAlignment.start,
// //             children: [
// //               Text(label,
// //                   style:
// //                       TextStyle(fontSize: 10, color: color.withOpacity(0.8))),
// //               Text('$value',
// //                   style: TextStyle(
// //                       fontSize: 15, fontWeight: FontWeight.bold, color: color)),
// //             ],
// //           ),
// //         ],
// //       ),
// //     );
// //   }

// //   Widget _buildHistoryCard(Map<String, dynamic> data) {
// //     final payload = data['payload'] as Map<String, dynamic>? ?? {};
// //     final epcHex = data['epcHex']?.toString() ?? '';
// //     final category = data['category'] ?? '';
// //     final lastSeenAt = (data['lastSeenAt'] as Timestamp?)?.toDate();

// //     String dateStr = 'غير متوفر';
// //     if (lastSeenAt != null)
// //       dateStr = DateFormat('yyyy/MM/dd - hh:mm a').format(lastSeenAt);

// //     IconData catIcon = Icons.help_outline;
// //     Color catColor = Colors.grey;
// //     String catName = 'غير محدد';
// //     switch (category) {
// //       case 'gold':
// //         catIcon = Icons.workspace_premium;
// //         catColor = const Color(0xFFD4AF37);
// //         catName = 'ذهب';
// //         break;
// //       case 'bullion':
// //         catIcon = Icons.account_balance;
// //         catColor = const Color(0xFFD4AF37);
// //         catName = 'سبائك';
// //         break;
// //       case 'gem':
// //         catIcon = Icons.diamond;
// //         catColor = Colors.purple;
// //         catName = 'أحجار';
// //         break;
// //       case 'scrap':
// //         catIcon = Icons.recycling;
// //         catColor = Colors.orange;
// //         catName = 'كسر';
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
// //                 Text(dateStr,
// //                     style:
// //                         const TextStyle(color: Colors.white70, fontSize: 11)),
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
// //                         if (payload['carat'] != null)
// //                           _row(Icons.grade, 'العيار', '${payload['carat']}',
// //                               catColor),
// //                         if (payload['weight'] != null)
// //                           _row(Icons.scale, 'الوزن', '${payload['weight']} جم',
// //                               catColor),
// //                         if (payload['wage'] != null)
// //                           _row(Icons.attach_money, 'المصنعية',
// //                               '${payload['wage']}', catColor),
// //                         if (payload['cost'] != null)
// //                           _row(Icons.payments, 'التكلفة', '${payload['cost']}',
// //                               catColor),
// //                         if (payload['type'] != null)
// //                           _row(Icons.diamond, 'النوع', '${payload['type']}',
// //                               catColor),
// //                         if (payload['kind'] != null)
// //                           _row(Icons.category, 'الصنف', '${payload['kind']}',
// //                               catColor),
// //                         if (payload['qrCode'] != null)
// //                           _row(Icons.qr_code, 'الباركود',
// //                               '${payload['qrCode']}', catColor),
// //                       ],
// //                     ),
// //                   ),
// //                   const SizedBox(width: 8),
// //                   Expanded(
// //                     flex: 1,
// //                     child: Column(
// //                       mainAxisAlignment: MainAxisAlignment.center,
// //                       children: [
// //                         if (payload['qrCode'] != null)
// //                           Center(
// //                             child: (payload['showQr'] == true)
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
// import 'dart:ui' as ui;
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:barcode_widget/barcode_widget.dart';
// import '../services/firestore_service.dart';

// class InventoryHistoryPage extends StatefulWidget {
//   const InventoryHistoryPage({super.key});

//   @override
//   State<InventoryHistoryPage> createState() => _InventoryHistoryPageState();
// }

// class _InventoryHistoryPageState extends State<InventoryHistoryPage> {
//   String _searchQuery = '';
//   final TextEditingController _searchController = TextEditingController();

//   // ✅ متغيرات الفلترة
//   String? _selectedCategory;
//   DateTimeRange? _selectedDateRange;

//   List<Map<String, dynamic>> _allTags = [];
//   bool _isLoadingTags = false;

//   @override
//   void initState() {
//     super.initState();
//     _fetchAllTags();
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   // ✅ جلب كل القطع من النظام عشان نحسب المفقود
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
//       debugPrint("Error fetching tags: $e");
//     }
//   }

//   // ✅ دالة حساب المفقود
//   void _calculateAndShowMissing(List<QueryDocumentSnapshot> scannedDocs) {
//     if (_allTags.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//             content:
//                 Text('جاري تحميل بيانات المخزون... يرجى المحاولة بعد قليل')),
//       );
//       return;
//     }

//     final scannedSet = <String>{};
//     for (var doc in scannedDocs) {
//       final data = doc.data() as Map<String, dynamic>;
//       final payload = data['payload'] as Map<String, dynamic>? ?? {};
//       final epc = (data['epcHex'] ?? '').toString().trim().toUpperCase();
//       final qr = (payload['qrCode'] ?? '').toString().trim().toUpperCase();
//       if (epc.isNotEmpty) scannedSet.add(epc);
//       if (qr.isNotEmpty) scannedSet.add(qr);
//     }

//     final missingByDepartment = <String, List<Map<String, dynamic>>>{};

//     for (var item in _allTags) {
//       final epc = item['epcHex']?.toString().trim().toUpperCase();
//       final payload = item['payload'] as Map<String, dynamic>? ?? {};
//       final qr = (payload['qrCode'] ?? item['qrCode'])
//           ?.toString()
//           .trim()
//           .toUpperCase();

//       bool isScanned = false;
//       if (epc != null && epc.isNotEmpty && scannedSet.contains(epc))
//         isScanned = true;
//       if (qr != null && qr.isNotEmpty && scannedSet.contains(qr))
//         isScanned = true;

//       if (!isScanned) {
//         final kind = payload['kind']?.toString();
//         final type = payload['type']?.toString();
//         final category = item['category']?.toString().toLowerCase();

//         String department = 'غير محدد';
//         if (category == 'bullion') {
//           department = 'سبائك';
//         } else if (category == 'gem') {
//           department = 'أحجار';
//         } else if (kind != null && kind.trim().isNotEmpty) {
//           department = kind;
//         } else if (type != null && type.trim().isNotEmpty) {
//           department = type;
//         }

//         missingByDepartment.putIfAbsent(department, () => []);
//         missingByDepartment[department]!.add(item);
//       }
//     }

//     if (missingByDepartment.isEmpty) {
//       _showNoMissingDialog();
//       return;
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
//     } catch (_) {
//       if (!mounted) return;
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text("فشل تحميل الصور")));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: const Text('سجل الجرد'),
//         backgroundColor: const Color(0xFFD4AF37),
//         elevation: 2,
//         shape: const RoundedRectangleBorder(
//             borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FS.invCol().orderBy('lastSeenAt', descending: true).snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(
//                 child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.inventory_2_outlined,
//                       size: 80, color: Colors.grey.shade400),
//                   const SizedBox(height: 16),
//                   const Text('لا يوجد سجل جرد حتى الآن',
//                       style: TextStyle(fontSize: 16, color: Colors.grey)),
//                 ],
//               ),
//             );
//           }

//           final allDocs = snapshot.data!.docs;

//           // ✅ تطبيق الفلاتر (البحث + القسم + التاريخ)
//           final filteredDocs = allDocs.where((doc) {
//             final data = doc.data() as Map<String, dynamic>;

//             // 1. البحث بالكود
//             if (_searchQuery.isNotEmpty) {
//               final epc = (data['epcHex'] ?? '').toString().toUpperCase();
//               final payload = data['payload'] as Map<String, dynamic>? ?? {};
//               final qr = (payload['qrCode'] ?? '').toString().toUpperCase();
//               if (!epc.contains(_searchQuery) && !qr.contains(_searchQuery))
//                 return false;
//             }

//             // 2. فلترة القسم
//             if (_selectedCategory != null) {
//               final cat = data['category']?.toString().toLowerCase();
//               if (cat != _selectedCategory) return false;
//             }

//             // 3. فلترة التاريخ
//             if (_selectedDateRange != null) {
//               final lastSeenAt = (data['lastSeenAt'] as Timestamp?)?.toDate();
//               if (lastSeenAt != null) {
//                 final start = DateTime(
//                     _selectedDateRange!.start.year,
//                     _selectedDateRange!.start.month,
//                     _selectedDateRange!.start.day);
//                 final end = DateTime(
//                     _selectedDateRange!.end.year,
//                     _selectedDateRange!.end.month,
//                     _selectedDateRange!.end.day,
//                     23,
//                     59,
//                     59);
//                 if (lastSeenAt.isBefore(start) || lastSeenAt.isAfter(end))
//                   return false;
//               } else {
//                 return false; // لو مفيش تاريخ للقطعة ومختار تاريخ معين، بنخفيها
//               }
//             }

//             return true;
//           }).toList();

//           return Column(
//             children: [
//               // ✅ الهيدر (الإحصائيات + زر المفقود + الفلاتر)
//               Container(
//                 padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
//                 decoration: BoxDecoration(color: Colors.white, boxShadow: [
//                   BoxShadow(
//                       color: Colors.black.withOpacity(.05),
//                       blurRadius: 6,
//                       offset: const Offset(0, 2))
//                 ]),
//                 child: Column(
//                   children: [
//                     // صف الإحصائيات
//                     Row(
//                       children: [
//                         _statChip(Icons.inventory_2, 'تم جردها', allDocs.length,
//                             Colors.green),
//                         const SizedBox(width: 8),
//                         _statChip(
//                             Icons.warning,
//                             'مفقود',
//                             _isLoadingTags
//                                 ? 0
//                                 : (_allTags.length - allDocs.length)
//                                     .clamp(0, _allTags.length),
//                             Colors.red),
//                         const SizedBox(width: 8),
//                         Expanded(
//                           child: ElevatedButton.icon(
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.red,
//                               shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10)),
//                               padding: const EdgeInsets.symmetric(vertical: 12),
//                             ),
//                             icon: _isLoadingTags
//                                 ? const SizedBox(
//                                     width: 16,
//                                     height: 16,
//                                     child: CircularProgressIndicator(
//                                         color: Colors.white, strokeWidth: 2))
//                                 : const Icon(Icons.assignment_late,
//                                     color: Colors.white, size: 20),
//                             label: const Text("عرض المفقود",
//                                 style: TextStyle(
//                                     color: Colors.white,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 13)),
//                             onPressed: _isLoadingTags
//                                 ? null
//                                 : () => _calculateAndShowMissing(allDocs),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),

//                     // ✅ شريط البحث والتاريخ
//                     Row(
//                       children: [
//                         Expanded(
//                           flex: 3,
//                           child: TextField(
//                             controller: _searchController,
//                             decoration: InputDecoration(
//                               hintText: 'ابحث بالشريحة أو الباركود...',
//                               prefixIcon: const Icon(Icons.search,
//                                   color: Color(0xFFD4AF37), size: 20),
//                               suffixIcon: _searchQuery.isNotEmpty
//                                   ? IconButton(
//                                       icon: const Icon(Icons.clear, size: 18),
//                                       onPressed: () {
//                                         _searchController.clear();
//                                         setState(() => _searchQuery = '');
//                                       })
//                                   : null,
//                               filled: true,
//                               fillColor: Colors.grey[100],
//                               border: OutlineInputBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                   borderSide: BorderSide.none),
//                               contentPadding: const EdgeInsets.symmetric(
//                                   horizontal: 12, vertical: 10),
//                               isDense: true,
//                             ),
//                             onChanged: (val) => setState(
//                                 () => _searchQuery = val.trim().toUpperCase()),
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         // زرار التاريخ
//                         InkWell(
//                           onTap: () async {
//                             final picked = await showDateRangePicker(
//                               context: context,
//                               firstDate: DateTime(2020),
//                               lastDate: DateTime.now(),
//                               initialDateRange: _selectedDateRange,
//                             );
//                             if (picked != null)
//                               setState(() => _selectedDateRange = picked);
//                           },
//                           child: Container(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 12, vertical: 10),
//                             decoration: BoxDecoration(
//                               color: _selectedDateRange != null
//                                   ? const Color(0xFFD4AF37).withOpacity(0.15)
//                                   : Colors.grey[100],
//                               borderRadius: BorderRadius.circular(10),
//                               border: _selectedDateRange != null
//                                   ? Border.all(color: const Color(0xFFD4AF37))
//                                   : null,
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(Icons.date_range,
//                                     color: _selectedDateRange != null
//                                         ? const Color(0xFFD4AF37)
//                                         : Colors.grey[600],
//                                     size: 20),
//                                 if (_selectedDateRange != null) ...[
//                                   const SizedBox(width: 4),
//                                   const Icon(Icons.close,
//                                       size: 16, color: Color(0xFFD4AF37)),
//                                 ]
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 10),

//                     // ✅ فلاتر الأقسام (Chips)
//                     SingleChildScrollView(
//                       scrollDirection: Axis.horizontal,
//                       child: Row(
//                         children: [
//                           _buildFilterChip('الكل', null),
//                           const SizedBox(width: 6),
//                           _buildFilterChip('ذهب', 'gold'),
//                           const SizedBox(width: 6),
//                           _buildFilterChip('أحجار', 'gem'),
//                           const SizedBox(width: 6),
//                           _buildFilterChip('سبائك', 'bullion'),
//                           const SizedBox(width: 6),
//                           _buildFilterChip('كسر', 'scrap'),
//                           if (_selectedCategory != null ||
//                               _selectedDateRange != null) ...[
//                             const SizedBox(width: 8),
//                             TextButton.icon(
//                               style: TextButton.styleFrom(
//                                   foregroundColor: Colors.red,
//                                   padding: EdgeInsets.zero,
//                                   visualDensity: VisualDensity.compact),
//                               onPressed: () => setState(() {
//                                 _selectedCategory = null;
//                                 _selectedDateRange = null;
//                               }),
//                               icon: const Icon(Icons.refresh, size: 16),
//                               label: const Text('مسح الفلاتر',
//                                   style: TextStyle(fontSize: 12)),
//                             ),
//                           ]
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               // ✅ قائمة العناصر
//               Expanded(
//                 child: filteredDocs.isEmpty
//                     ? const Center(
//                         child: Text('لا توجد نتائج مطابقة للبحث أو الفلاتر',
//                             style: TextStyle(color: Colors.grey)))
//                     : ListView.builder(
//                         padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
//                         itemCount: filteredDocs.length,
//                         itemBuilder: (context, index) {
//                           final data = filteredDocs[index].data()
//                               as Map<String, dynamic>;
//                           return _buildHistoryCard(data);
//                         },
//                       ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   // ✅ ويدجت الفلتر (Chip)
//   Widget _buildFilterChip(String label, String? value) {
//     final isSelected = _selectedCategory == value;
//     return FilterChip(
//       label: Text(label),
//       selected: isSelected,
//       selectedColor: const Color(0xFFD4AF37).withOpacity(0.2),
//       checkmarkColor: const Color(0xFFD4AF37),
//       labelStyle: TextStyle(
//         color: isSelected ? const Color(0xFFD4AF37) : Colors.black87,
//         fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//         fontSize: 12,
//       ),
//       onSelected: (selected) {
//         setState(() {
//           _selectedCategory = selected ? value : null;
//         });
//       },
//     );
//   }

//   Widget _statChip(IconData icon, String label, int value, Color color) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//       decoration: BoxDecoration(
//           color: color.withOpacity(0.1),
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: color.withOpacity(0.3))),
//       child: Row(
//         children: [
//           Icon(icon, color: color, size: 18),
//           const SizedBox(width: 6),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label,
//                   style:
//                       TextStyle(fontSize: 10, color: color.withOpacity(0.8))),
//               Text('$value',
//                   style: TextStyle(
//                       fontSize: 15, fontWeight: FontWeight.bold, color: color)),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHistoryCard(Map<String, dynamic> data) {
//     final payload = data['payload'] as Map<String, dynamic>? ?? {};
//     final epcHex = data['epcHex']?.toString() ?? '';
//     final category = data['category'] ?? '';
//     final lastSeenAt = (data['lastSeenAt'] as Timestamp?)?.toDate();

//     String dateStr = 'غير متوفر';
//     if (lastSeenAt != null)
//       dateStr = DateFormat('yyyy/MM/dd - hh:mm a').format(lastSeenAt);

//     IconData catIcon = Icons.help_outline;
//     Color catColor = Colors.grey;
//     String catName = 'غير محدد';
//     switch (category) {
//       case 'gold':
//         catIcon = Icons.workspace_premium;
//         catColor = const Color(0xFFD4AF37);
//         catName = 'ذهب';
//         break;
//       case 'bullion':
//         catIcon = Icons.account_balance;
//         catColor = const Color(0xFFD4AF37);
//         catName = 'سبائك';
//         break;
//       case 'gem':
//         catIcon = Icons.diamond;
//         catColor = Colors.purple;
//         catName = 'أحجار';
//         break;
//       case 'scrap':
//         catIcon = Icons.recycling;
//         catColor = Colors.orange;
//         catName = 'كسر';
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
//                 Text(dateStr,
//                     style:
//                         const TextStyle(color: Colors.white70, fontSize: 11)),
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
//                         if (payload['carat'] != null)
//                           _row(Icons.grade, 'العيار', '${payload['carat']}',
//                               catColor),
//                         if (payload['weight'] != null)
//                           _row(Icons.scale, 'الوزن', '${payload['weight']} جم',
//                               catColor),
//                         if (payload['wage'] != null)
//                           _row(Icons.attach_money, 'المصنعية',
//                               '${payload['wage']}', catColor),
//                         if (payload['cost'] != null)
//                           _row(Icons.payments, 'التكلفة', '${payload['cost']}',
//                               catColor),
//                         if (payload['type'] != null)
//                           _row(Icons.diamond, 'النوع', '${payload['type']}',
//                               catColor),
//                         if (payload['kind'] != null)
//                           _row(Icons.category, 'الصنف', '${payload['kind']}',
//                               catColor),
//                         if (payload['qrCode'] != null)
//                           _row(Icons.qr_code, 'الباركود',
//                               '${payload['qrCode']}', catColor),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     flex: 1,
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         if (payload['qrCode'] != null)
//                           Center(
//                             child: (payload['showQr'] == true)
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
import 'dart:ui' as ui;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:barcode_widget/barcode_widget.dart';
import '../services/firestore_service.dart';

class InventoryHistoryPage extends StatefulWidget {
  const InventoryHistoryPage({super.key});

  @override
  State<InventoryHistoryPage> createState() => _InventoryHistoryPageState();
}

class _InventoryHistoryPageState extends State<InventoryHistoryPage> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  // ✅ متغيرات الفلترة
  String? _selectedCategory;
  DateTimeRange? _selectedDateRange; // 👈 هنضيف الفلتر الزمني هنا

  List<Map<String, dynamic>> _allTags = [];
  bool _isLoadingTags = false;

  @override
  void initState() {
    super.initState();
    // ✅ فلتر التاريخ بيبدأ بـ "اليوم الحالي"
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    _selectedDateRange = DateTimeRange(start: startOfDay, end: endOfDay);

    _fetchAllTags();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ✅ جلب كل القطع من النظام عشان نحسب المفقود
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
      debugPrint("Error fetching tags: $e");
    }
  }

  // ✅ دالة حساب المفقود (بتعتمد على الأيام المحددة في الفلتر)
  void _calculateAndShowMissing(List<QueryDocumentSnapshot> scannedDocs) {
    if (_allTags.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('جاري تحميل بيانات المخزون... يرجى المحاولة بعد قليل')),
      );
      return;
    }

    final scannedSet = <String>{};
    for (var doc in scannedDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final payload = data['payload'] as Map<String, dynamic>? ?? {};
      final epc = (data['epcHex'] ?? '').toString().trim().toUpperCase();
      final qr = (payload['qrCode'] ?? '').toString().trim().toUpperCase();
      if (epc.isNotEmpty) scannedSet.add(epc);
      if (qr.isNotEmpty) scannedSet.add(qr);
    }

    final missingByDepartment = <String, List<Map<String, dynamic>>>{};

    for (var item in _allTags) {
      final epc = item['epcHex']?.toString().trim().toUpperCase();
      final payload = item['payload'] as Map<String, dynamic>? ?? {};
      final qr = (payload['qrCode'] ?? item['qrCode'])
          ?.toString()
          .trim()
          .toUpperCase();

      bool isScanned = false;
      if (epc != null && epc.isNotEmpty && scannedSet.contains(epc))
        isScanned = true;
      if (qr != null && qr.isNotEmpty && scannedSet.contains(qr))
        isScanned = true;

      if (!isScanned) {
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
    }

    if (missingByDepartment.isEmpty) {
      _showNoMissingDialog();
      return;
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

  Future<void> _showItemImages(String? epcHex) async {
    if (epcHex == null || epcHex.isEmpty) return;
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
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('لا يوجد صور محفوظة')));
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
                            child: Image.network(urls[i])))),
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("إغلاق")),
              ],
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("فشل تحميل الصور")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('سجل الجرد'),
        backgroundColor: const Color(0xFFD4AF37),
        elevation: 2,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FS.invCol().orderBy('lastSeenAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined,
                      size: 80, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text('لا يوجد سجل جرد حتى الآن',
                      style: TextStyle(fontSize: 16, color: Colors.grey)),
                ],
              ),
            );
          }

          final allDocs = snapshot.data!.docs;

          // ✅ 1. الفلترة حسب التاريخ أولاً
          final dateFilteredDocs = allDocs.where((doc) {
            if (_selectedDateRange == null) return true;
            final data = doc.data() as Map<String, dynamic>;
            final lastSeenAt = (data['lastSeenAt'] as Timestamp?)?.toDate();
            if (lastSeenAt == null) return false;

            final start = DateTime(_selectedDateRange!.start.year,
                _selectedDateRange!.start.month, _selectedDateRange!.start.day);
            final end = DateTime(
                _selectedDateRange!.end.year,
                _selectedDateRange!.end.month,
                _selectedDateRange!.end.day,
                23,
                59,
                59);

            return lastSeenAt
                    .isAfter(start.subtract(const Duration(seconds: 1))) &&
                lastSeenAt.isBefore(end.add(const Duration(seconds: 1)));
          }).toList();

          // ✅ 2. تطبيق باقي الفلاتر (البحث + القسم)
          final filteredDocs = dateFilteredDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            if (_searchQuery.isNotEmpty) {
              final epc = (data['epcHex'] ?? '').toString().toUpperCase();
              final payload = data['payload'] as Map<String, dynamic>? ?? {};
              final qr = (payload['qrCode'] ?? '').toString().toUpperCase();
              if (!epc.contains(_searchQuery) && !qr.contains(_searchQuery))
                return false;
            }

            if (_selectedCategory != null) {
              final cat = data['category']?.toString().toLowerCase();
              if (cat != _selectedCategory) return false;
            }

            return true;
          }).toList();

          // ✅ 3. حساب الإحصائيات بناءً على التاريخ المحدد
          final scannedCount = dateFilteredDocs.length;
          final missingCount = _isLoadingTags
              ? 0
              : (_allTags.length - scannedCount).clamp(0, _allTags.length);

          return Column(
            children: [
              // ✅ الهيدر (الإحصائيات + زر المفقود + الفلاتر)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2))
                ]),
                child: Column(
                  children: [
                    // صف الإحصائيات
                    Row(
                      children: [
                        _statChip(Icons.inventory_2, 'تم جردها', scannedCount,
                            Colors.green),
                        const SizedBox(width: 8),
                        _statChip(
                            Icons.warning, 'مفقود', missingCount, Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            icon: _isLoadingTags
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2))
                                : const Icon(Icons.assignment_late,
                                    color: Colors.white, size: 20),
                            label: const Text("عرض المفقود",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13)),
                            onPressed: _isLoadingTags
                                ? null
                                : () => _calculateAndShowMissing(
                                    dateFilteredDocs), // 👈 بيبعت القطع المفلترة
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ✅ شريط البحث والتاريخ
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'ابحث بالشريحة أو الباركود...',
                              prefixIcon: const Icon(Icons.search,
                                  color: Color(0xFFD4AF37), size: 20),
                              suffixIcon: _searchQuery.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                      })
                                  : null,
                              filled: true,
                              fillColor: Colors.grey[100],
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              isDense: true,
                            ),
                            onChanged: (val) => setState(
                                () => _searchQuery = val.trim().toUpperCase()),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // زرار التاريخ الجديد
                        Expanded(
                          flex: 2,
                          child: InkWell(
                            onTap: () async {
                              final picked = await showDateRangePicker(
                                context: context,
                                firstDate: DateTime(2020),
                                lastDate: DateTime.now(),
                                initialDateRange: _selectedDateRange,
                              );
                              if (picked != null)
                                setState(() => _selectedDateRange = picked);
                            },
                            child: Container(
                              height: 42,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                color: _selectedDateRange != null
                                    ? const Color(0xFFD4AF37).withOpacity(0.15)
                                    : Colors.grey[100],
                                borderRadius: BorderRadius.circular(10),
                                border: _selectedDateRange != null
                                    ? Border.all(color: const Color(0xFFD4AF37))
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.date_range,
                                      color: _selectedDateRange != null
                                          ? const Color(0xFFD4AF37)
                                          : Colors.grey[600],
                                      size: 18),
                                  const SizedBox(width: 4),
                                  if (_selectedDateRange != null)
                                    Text(
                                      '${DateFormat('MM/dd').format(_selectedDateRange!.start)} → ${DateFormat('MM/dd').format(_selectedDateRange!.end)}',
                                      style: const TextStyle(
                                          color: Color(0xFFD4AF37),
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold),
                                    )
                                  else
                                    const Text('التاريخ',
                                        style: TextStyle(
                                            color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // ✅ فلاتر الأقسام (Chips)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('الكل', null),
                          const SizedBox(width: 6),
                          _buildFilterChip('ذهب', 'gold'),
                          const SizedBox(width: 6),
                          _buildFilterChip('أحجار', 'gem'),
                          const SizedBox(width: 6),
                          _buildFilterChip('سبائك', 'bullion'),
                          const SizedBox(width: 6),
                          _buildFilterChip('كسر', 'scrap'),
                          if (_selectedCategory != null) ...[
                            const SizedBox(width: 8),
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact),
                              onPressed: () => setState(() {
                                _selectedCategory = null;
                              }),
                              icon: const Icon(Icons.refresh, size: 16),
                              label: const Text('مسح الفلتر',
                                  style: TextStyle(fontSize: 12)),
                            ),
                          ]
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ✅ قائمة العناصر
              Expanded(
                child: filteredDocs.isEmpty
                    ? const Center(
                        child: Text('لا توجد نتائج مطابقة للفلاتر',
                            style: TextStyle(color: Colors.grey)))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                        itemCount: filteredDocs.length,
                        itemBuilder: (context, index) {
                          final data = filteredDocs[index].data()
                              as Map<String, dynamic>;
                          return _buildHistoryCard(data);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String? value) {
    final isSelected = _selectedCategory == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFFD4AF37).withOpacity(0.2),
      checkmarkColor: const Color(0xFFD4AF37),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFFD4AF37) : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        fontSize: 12,
      ),
      onSelected: (selected) {
        setState(() {
          _selectedCategory = selected ? value : null;
        });
      },
    );
  }

  Widget _statChip(IconData icon, String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3))),
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style:
                      TextStyle(fontSize: 10, color: color.withOpacity(0.8))),
              Text('$value',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> data) {
    final payload = data['payload'] as Map<String, dynamic>? ?? {};
    final epcHex = data['epcHex']?.toString() ?? '';
    final category = data['category'] ?? '';
    final lastSeenAt = (data['lastSeenAt'] as Timestamp?)?.toDate();

    String dateStr = 'غير متوفر';
    if (lastSeenAt != null)
      dateStr = DateFormat('yyyy/MM/dd - hh:mm a').format(lastSeenAt);

    IconData catIcon = Icons.help_outline;
    Color catColor = Colors.grey;
    String catName = 'غير محدد';
    switch (category) {
      case 'gold':
        catIcon = Icons.workspace_premium;
        catColor = const Color(0xFFD4AF37);
        catName = 'ذهب';
        break;
      case 'bullion':
        catIcon = Icons.account_balance;
        catColor = const Color(0xFFD4AF37);
        catName = 'سبائك';
        break;
      case 'gem':
        catIcon = Icons.diamond;
        catColor = Colors.purple;
        catName = 'أحجار';
        break;
      case 'scrap':
        catIcon = Icons.recycling;
        catColor = Colors.orange;
        catName = 'كسر';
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
                Text(dateStr,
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
                        if (payload['carat'] != null)
                          _row(Icons.grade, 'العيار', '${payload['carat']}',
                              catColor),
                        if (payload['weight'] != null)
                          _row(Icons.scale, 'الوزن', '${payload['weight']} جم',
                              catColor),
                        if (payload['wage'] != null)
                          _row(Icons.attach_money, 'المصنعية',
                              '${payload['wage']}', catColor),
                        if (payload['cost'] != null)
                          _row(Icons.payments, 'التكلفة', '${payload['cost']}',
                              catColor),
                        if (payload['type'] != null)
                          _row(Icons.diamond, 'النوع', '${payload['type']}',
                              catColor),
                        if (payload['kind'] != null)
                          _row(Icons.category, 'الصنف', '${payload['kind']}',
                              catColor),
                        if (payload['qrCode'] != null)
                          _row(Icons.qr_code, 'الباركود',
                              '${payload['qrCode']}', catColor),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (payload['qrCode'] != null)
                          Center(
                            child: (payload['showQr'] == true)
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
