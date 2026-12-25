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

  String? _selectedCategory;
  DateTimeRange? _selectedDateRange;

  List<Map<String, dynamic>> _allTags = [];
  bool _isLoadingTags = false;

  // ✅ متغيرات التحميل التدريجي (20 عنصر)
  int _visibleCount = 20;
  bool _isLoadingMore = false;
  int _totalFilteredCount = 0;
  final ScrollController _scrollController = ScrollController();

  // ✅ تثبيت الـ Stream عشان الصفحة متعملش Refresh
  Stream<QuerySnapshot>? _invStream;

  // ✅ كاش روابط الصور (static عشان يفضل شغال حتى لو خرجت ودخلت الصفحة تاني)
  static final Map<String, List<String>> _imagesCache = {};

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);
    _selectedDateRange = DateTimeRange(start: startOfDay, end: endOfDay);

    // ✅ تعريف الـ Stream مرة واحدة فقط
    _invStream =
        FS.invCol().orderBy('lastSeenAt', descending: true).snapshots();

    _scrollController.addListener(_scrollListener);
    _fetchAllTags();
  }

  // ✅ دالة مراقبة السكرول لتحميل 20 عنصر إضافية
  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      if (!_isLoadingMore && _visibleCount < _totalFilteredCount) {
        // إظهار مؤشر التحميل
        setState(() => _isLoadingMore = true);

        // تأخير بسيط (نصف ثانية) عشان المستخدم يشوف اللودر بيلف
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

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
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
      debugPrint("Error fetching tags: $e");
    }
  }

  void _calculateAndShowMissing(List<QueryDocumentSnapshot> missingDocs) {
    if (missingDocs.isEmpty) {
      _showNoMissingDialog();
      return;
    }

    final missingByDepartment = <String, List<Map<String, dynamic>>>{};
    for (var doc in missingDocs) {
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

  Future<void> _deleteMissingItems(List<QueryDocumentSnapshot> docs) async {
    if (docs.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: ui.TextDirection.rtl,
        child: AlertDialog(
          title: const Text('حذف القطع المفقودة نهائيًا؟'),
          content: Text(
            'سيتم حذف ${docs.length} قطعة من قاعدة البيانات نهائيًا، بما في ذلك سجلاتها في المخزون. لا يمكن التراجع عن هذا الإجراء.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(dialogContext, true),
              icon: const Icon(Icons.delete_forever),
              label: const Text('حذف نهائي'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      // Firestore batches support at most 500 writes.
      for (var start = 0; start < docs.length; start += 250) {
        final batch = FirebaseFirestore.instance.batch();
        final page = docs.skip(start).take(250);
        for (final doc in page) {
          final data = doc.data() as Map<String, dynamic>;
          batch.delete(doc.reference);
          final itemId = data['itemId']?.toString();
          if (itemId != null && itemId.isNotEmpty) {
            batch.delete(FS.itemsCol().doc(itemId));
          }
        }
        await batch.commit();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم حذف ${docs.length} قطعة نهائيًا')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حذف القطع: $e')),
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

  // ✅ الهيدر (الإحصائيات + البحث + التاريخ + الفلاتر) - ثابت وظاهر دايماً
  Widget _buildHeader({
    required int scannedCount,
    required int missingCount,
    required List<QueryDocumentSnapshot> visibleMissingDocs,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(.05),
            blurRadius: 6,
            offset: const Offset(0, 2))
      ]),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _statChip(
                    Icons.inventory_2, 'تم جردها', scannedCount, Colors.green),
              ),
              const SizedBox(width: 8),
              Expanded(
                child:
                    _statChip(Icons.warning, 'مفقود', missingCount, Colors.red),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // SizedBox(
          //   width: double.infinity,
          //   child: OutlinedButton.icon(
          //     onPressed: visibleMissingDocs.isEmpty
          //         ? null
          //         : () => _deleteMissingItems(visibleMissingDocs),
          //     icon: const Icon(Icons.delete_forever),
          //     label:
          //         Text('حذف المفقودات الظاهرة (${visibleMissingDocs.length})'),
          //     style: OutlinedButton.styleFrom(
          //       foregroundColor: Colors.red,
          //       side: const BorderSide(color: Colors.red),
          //     ),
          //   ),
          // ),
          // const SizedBox(height: 12),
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
                              setState(() {
                                _searchQuery = '';
                                _visibleCount = 20; // ريست للسكرول
                                _isLoadingMore = false;
                              });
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
                  onChanged: (val) => setState(() {
                    _searchQuery = val.trim().toUpperCase();
                    _visibleCount = 20; // ريست للسكرول
                    _isLoadingMore = false;
                  }),
                ),
              ),
              const SizedBox(width: 8),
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
                    if (picked != null) {
                      setState(() {
                        _selectedDateRange = picked;
                        _visibleCount = 20; // ريست للسكرول
                        _isLoadingMore = false;
                      });
                    }
                  },
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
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
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
                      _visibleCount = 20; // ريست للسكرول
                      _isLoadingMore = false;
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
    );
  }

  // ✅ الجزء اللي تحت الهيدر (لودر / فاضي / لسته)
  Widget _buildBody(AsyncSnapshot<QuerySnapshot> snapshot,
      List<QueryDocumentSnapshot> displayDocs) {
    if (snapshot.connectionState == ConnectionState.waiting &&
        !snapshot.hasData) {
      return const Center(
          child: CircularProgressIndicator(color: Color(0xFFD4AF37)));
    }

    if (snapshot.hasError) {
      return Center(
        child: Text('حدث خطأ أثناء تحميل البيانات\n${snapshot.error}',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.red)),
      );
    }

    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined,
                size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('لا يوجد سجل مفقودات حتى الآن',
                style: TextStyle(fontSize: 16, color: Colors.grey)),
          ],
        ),
      );
    }

    if (displayDocs.isEmpty) {
      return const Center(
          child: Text('لا توجد نتائج مطابقة للفلاتر',
              style: TextStyle(color: Colors.grey)));
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
      // ✅ إضافة 1 لو اللودر شغال عشان يظهر تحت آخر عنصر
      itemCount: displayDocs.length + (_isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        // ✅ لو وصلنا لآخر عنصر واللودر شغال، نعرض الدائرة
        if (index == displayDocs.length) {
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

        final data = displayDocs[index].data() as Map<String, dynamic>;
        return RepaintBoundary(child: _buildHistoryCard(data));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('سجل الجرد (المفقودات)'),
        backgroundColor: const Color(0xFFD4AF37),
        elevation: 2,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
      ),
      // ✅ استخدام الـ Stream المثبت
      body: StreamBuilder<QuerySnapshot>(
        stream: _invStream,
        builder: (context, snapshot) {
          final allDocs = snapshot.data?.docs ?? <QueryDocumentSnapshot>[];

          // ✅ 1. الفلترة حسب التاريخ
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

          // ✅ 2. تطبيق باقي الفلاتر
          final filteredDocs = dateFilteredDocs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;

            if (_searchQuery.isNotEmpty) {
              final epc = (data['epcHex'] ?? '').toString().toUpperCase();
              final payload = data['payload'] as Map<String, dynamic>? ?? {};
              final qr = (payload['qrCode'] ?? '').toString().toUpperCase();
              if (!epc.contains(_searchQuery) && !qr.contains(_searchQuery)) {
                return false;
              }
            }

            if (_selectedCategory != null) {
              final cat = data['category']?.toString().toLowerCase();
              if (cat != _selectedCategory) return false;
            }

            return true;
          }).toList();

          // ✅ تحديث العدد الإجمالي ليعرف السكرول إمتى يوقف
          _totalFilteredCount = filteredDocs.length;

          // ✅ 3. حساب الإحصائيات
          final missingCount = dateFilteredDocs.length;
          final scannedCount = _isLoadingTags
              ? 0
              : (_allTags.length - missingCount).clamp(0, _allTags.length);

          // ✅ 4. تحديد الـ 20 عنصر الأولى
          final displayDocs = filteredDocs.take(_visibleCount).toList();

          return Column(
            children: [
              _buildHeader(
                scannedCount: scannedCount,
                missingCount: missingCount,
                visibleMissingDocs: filteredDocs,
              ),
              Expanded(child: _buildBody(snapshot, displayDocs)),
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
          _visibleCount = 20; // ريست للسكرول عند تغيير الفلتر
          _isLoadingMore = false;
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
        mainAxisAlignment: MainAxisAlignment.center,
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
    if (lastSeenAt != null) {
      dateStr = DateFormat('yyyy/MM/dd - hh:mm a').format(lastSeenAt);
    }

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
