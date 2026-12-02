import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import '../services/firestore_service.dart';

// ============================================================
// ReportSection enum + label
// ============================================================
enum ReportSection {
  openingBalance,
  entry,
  missing,
  inventory,
  items,
  updates,
  sales,
  sellersTotals,
  transfers,
  scrap,
  vouchers,
  expenses,
  deposits,
  imports,
  safeTotals,
  generalBalance,
}

extension ReportSectionLabel on ReportSection {
  String getLabel(String lang) {
    const ar = {
      ReportSection.openingBalance: 'الرصيد الافتتاحي',
      ReportSection.entry: 'الإدخال',
      ReportSection.missing: 'المفقود',
      ReportSection.inventory: 'الجرد',
      ReportSection.items: 'الأصناف',
      ReportSection.updates: 'التعديلات',
      ReportSection.sales: 'المبيعات',
      ReportSection.sellersTotals: 'إجماليات البائعين',
      ReportSection.transfers: 'التحويلات',
      ReportSection.scrap: 'الكسر',
      ReportSection.vouchers: 'السندات',
      ReportSection.expenses: 'المصروفات',
      ReportSection.deposits: 'توريد للإدارة',
      ReportSection.imports: 'استيراد من الإدارة',
      ReportSection.safeTotals: 'إجماليات الصندوق',
      ReportSection.generalBalance: 'الرصيد العام',
    };
    const en = {
      ReportSection.openingBalance: 'Opening Balance',
      ReportSection.entry: 'Entry',
      ReportSection.missing: 'Missing',
      ReportSection.inventory: 'Inventory',
      ReportSection.items: 'Items',
      ReportSection.updates: 'Updates',
      ReportSection.sales: 'Sales',
      ReportSection.sellersTotals: 'Sellers Totals',
      ReportSection.transfers: 'Transfers',
      ReportSection.scrap: 'Scrap',
      ReportSection.vouchers: 'Vouchers',
      ReportSection.expenses: 'Expenses',
      ReportSection.deposits: 'Deposits to Admin',
      ReportSection.imports: 'Imports from Admin',
      ReportSection.safeTotals: 'Safe Totals',
      ReportSection.generalBalance: 'General Balance',
    };
    return lang == 'ar' ? ar[this]! : en[this]!;
  }
}

class PdfReport {
  static void _logError(String location, dynamic error, StackTrace stackTrace) {
    debugPrint("==========================================================");
    debugPrint("🚨🚨 ERROR DETECTED AT: $location");
    debugPrint("❌ Error Message: $error");
    debugPrint("📍 Stack Trace:");
    debugPrint(stackTrace.toString());
    debugPrint("==========================================================");
  }

  static double _num(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static int _int(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static Map<String, dynamic> _map(dynamic v) {
    if (v is Map) return Map<String, dynamic>.from(v);
    return <String, dynamic>{};
  }

  static DateTime? _date(dynamic v) {
    if (v is Timestamp) return v.toDate();
    if (v is DateTime) return v;
    if (v is String) {
      try {
        return DateTime.parse(v);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  static String _str(dynamic v) {
    if (v == null) return "—";
    String s = v.toString().trim();
    if (s.isEmpty) return "—";

    s = s.replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '');
    s = s
        .replaceAll('\uFEFB', 'لا')
        .replaceAll('\uFEF5', 'لا')
        .replaceAll('\uFEF7', 'لا')
        .replaceAll('\uFEF9', 'لا')
        .replaceAll('\uFDF2', 'الله');
    s = s.replaceAll(RegExp(r'[\uFB50-\uFDFF\uFE70-\uFEFF]'), '');
    s = s.replaceAll(
        RegExp(
            r"[^\u0600-\u06FFa-zA-Z0-9\s\-\.\,\:\;\(\)\[\]\/\+\=\*\%\#\@\!\?\_]"),
        '');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s.isEmpty ? "—" : s;
  }

  static pw.Widget _cellText(dynamic v) {
    final s = _str(v);
    return pw.Container(
      height: 20, // 🔑 ارتفاع ثابت يمنع تمدد الصف
      padding: const pw.EdgeInsets.symmetric(horizontal: 2),
      alignment: pw.Alignment.center,
      child: pw.Text(
        s,
        maxLines: 1,
        softWrap: false,
        overflow:
            pw.TextOverflow.clip, // 🔑 قص النص الطويل بدل ما ينزل سطر جديد
        textAlign: pw.TextAlign.center,
        style: const pw.TextStyle(fontSize: 8),
      ),
    );
  }

  static String translateCategory(String? category) {
    switch (category) {
      case 'bullion':
        return "سبائك";
      case 'gem':
        return "أحجار";
      case 'gold':
        return "ذهب";
      default:
        return "غير محدد";
    }
  }

  static pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(_str(text),
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(
              fontSize: 10, fontWeight: bold ? pw.FontWeight.bold : null)),
    );
  }

  static pw.Widget _buildTotals(
    int count,
    int count18,
    int count21,
    int count22,
    int countBullion,
    int countGem,
    double weight,
    double wage,
    double cost,
    double weight18,
    double weight21,
    double weight22,
    double weightBullion,
  ) {
    return pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Bullet(
              text: "إجمالي عدد الشرائح: $count",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text:
                  "عدد شرائح عيار 18 : $count18             ( وزن:   ${weight18.toStringAsFixed(2)} )",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text:
                  "عدد شرائح عيار 21 : $count21              ( وزن:  ${weight21.toStringAsFixed(2)} )",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text:
                  "عدد شرائح عيار 22 : $count22             ( وزن:   ${weight22.toStringAsFixed(2)} )",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text:
                  "عدد السبائك : $countBullion             ( وزن:    ${weightBullion.toStringAsFixed(2)} )",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text: "عدد الأحجار الكريمة : $countGem",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text: "إجمالي الوزن الكلي : ${weight.toStringAsFixed(2)}",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text: "إجمالي الأجر الكلي : ${wage.toStringAsFixed(2)}",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
          pw.Bullet(
              text: "إجمالي التكلفة الكلية : ${cost.toStringAsFixed(2)}",
              style: pw.TextStyle(fontSize: 8),
              textAlign: pw.TextAlign.right),
        ],
      ),
    );
  }

  static pw.Widget _gbSection(String title, List<pw.Widget> rows) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey200,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          child: pw.Text(title,
              style:
                  pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start, children: rows),
        ),
        pw.SizedBox(height: 6),
      ],
    );
  }

  static pw.Widget _gbRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(_str(label), style: const pw.TextStyle(fontSize: 10)),
          pw.Text(_str(value),
              style:
                  pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
        ],
      ),
    );
  }

  static String _missingLine(dynamic m) {
    final c = _int(m is Map ? m['c'] : 0);
    final w = _num(m is Map ? m['w'] : 0);
    final g = _num(m is Map ? m['g'] : 0);
    return "عدد $c - وزن ${w.toStringAsFixed(2)} جم - أجر ${g.toStringAsFixed(2)}";
  }

  // ============================================================
  // Firestore getters
  // ============================================================
  static Future<List<Map<String, dynamic>>> getItemsByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('items')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getupdatesByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('items')
        .where('updatedAt', isGreaterThanOrEqualTo: start)
        .where('updatedAt', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getInventoriesByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('inventories')
        .where('lastSeenAt', isGreaterThanOrEqualTo: start)
        .where('lastSeenAt', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getSalesByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('sales')
        .where('soldAt', isGreaterThanOrEqualTo: start)
        .where('soldAt', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getBranchTransfersByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('branchTransfers')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getScrapTransactionsByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('scrapTransactions')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getvouchersByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('vouchers')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getexpensesByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('expenses')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getmanagementDepositsByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('managementDeposits')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  static Future<List<Map<String, dynamic>>> getmanagementImportedByDateRange(
      DateTime start, DateTime end) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");
    final q = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('managementImported')
        .where('date', isGreaterThanOrEqualTo: start)
        .where('date', isLessThanOrEqualTo: end)
        .get();
    return q.docs.map((d) {
      final data = d.data();
      data['id'] = d.id;
      return data;
    }).toList();
  }

  // ============================================================
  // General Balance snapshot (unfiltered)
  // ============================================================
  static Future<Map<String, dynamic>> _getGeneralBalanceSnapshot() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");

    final results = await Future.wait([
      FS.itemsCol().get(),
      FS.balancesCol().get(),
      FS.salesCol().get(),
      FS.scrapCol().get(),
      FS.vouchersCol().get(),
      FS.expensesCol().get(),
      FS.depositsCol().get(),
      FS.ImportedCol().get(),
      FS.invCol().get(),
      FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('setRemainders')
          .get(),
    ]);

    final itemsSnap = results[0];
    final balancesSnap = results[1];
    final salesSnap = results[2];
    final scrapAllSnap = results[3];
    final vouchersAllSnap = results[4];
    final expSnap = results[5];
    final depositSnap = results[6];
    final importSnap = results[7];
    final invSnap = results[8];
    final kitsSnap = results[9];

    double carat18 = 0, carat21 = 0, carat22 = 0, carat24 = 0;
    double bullionWeight = 0, bullionNotCounted = 0;
    int bullionCount = 0, stonesCount = 0;
    double stonesCost = 0, balancesWeight = 0;
    final balancesCount = balancesSnap.docs.length;
    final Map<String, int> deptCount = {};

    final allInventoryDocs = [...itemsSnap.docs, ...balancesSnap.docs];
    for (var doc in allInventoryDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final payload = _map(data['payload']);
      final isBalance = doc.reference.parent.id == 'balances';
      final weight = _num(payload['weight']);
      if (isBalance) balancesWeight += weight;

      final caratInt = int.tryParse(payload['carat']?.toString() ?? '');
      final kind = payload['kind']?.toString();
      final type = payload['type']?.toString();
      final category = data['category']?.toString();

      if (category == 'bullion') {
        deptCount['سبائك'] = (deptCount['سبائك'] ?? 0) + 1;
        bullionCount++;
        bullionWeight += weight;
        if (caratInt == null || ![18, 21, 22, 24].contains(caratInt)) {
          bullionNotCounted += weight;
        }
      }
      if (kind != null) deptCount[kind] = (deptCount[kind] ?? 0) + 1;
      if (type != null) deptCount[type] = (deptCount[type] ?? 0) + 1;

      if (caratInt == 18)
        carat18 += weight;
      else if (caratInt == 21)
        carat21 += weight;
      else if (caratInt == 22)
        carat22 += weight;
      else if (caratInt == 24) carat24 += weight;

      if (category == 'gem') {
        stonesCount++;
        stonesCost += _num(payload['cost']);
      }
    }

    double scrap24K = 0;
    double scrapRaw = 0;
    const knownScrapTypes = ['add', 'sale', 'payment', 'transform'];
    const knownScrapCarats = ['14', '18', '21', '22', '24'];

    for (var d in scrapAllSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final type = (data['type'] as String?)?.trim().toLowerCase() ?? '';
      final weight = _num(data['weight']);

      if (type == 'add') {
        scrapRaw += weight;
      } else if (type == 'sale') {
        scrapRaw -= weight;
      }

      if (!knownScrapTypes.contains(type)) continue;

      final rawCarats = data['carats'];
      if (type == 'payment' && rawCarats is List && rawCarats.isNotEmpty) {
        for (var c in rawCarats) {
          if (c is! Map) continue;
          final carat = (c['carat'] ?? '18').toString();
          final w = _num(c['weight']);
          final caratNum = double.tryParse(carat) ?? 18;
          scrap24K -= (w * caratNum / 24).abs();
        }
      } else {
        final carat = (data['carat'] ?? '18').toString();
        if (!knownScrapCarats.contains(carat)) continue;
        final caratNum = double.tryParse(carat) ?? 18;
        final w24 = weight * caratNum / 24;
        if (type == 'add' || type == 'transform') {
          scrap24K += w24;
        } else if (type == 'sale' || type == 'payment') {
          scrap24K -= w24.abs();
        }
      }
    }

    double sum = 0, cash = 0, visa = 0;
    for (var d in salesSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final p = _map(data['payment']);
      sum += _num(p['total']);
      cash += _num(p['cash']);
      visa += _num(p['visa']);
    }
    for (var d in scrapAllSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final t = data['type'];
      final total = _num(data['total']);
      final c = _num(data['cash']);
      final v = _num(data['network']);
      if (t == 'sale') {
        sum += total;
        cash += c;
        visa += v;
      } else if (t == 'add') {
        sum -= total;
        cash -= c;
        visa -= v;
      }
    }
    for (var d in vouchersAllSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      if (data['type'] == 'payment') {
        sum -= _num(data['total']);
        cash -= _num(data['cash']);
        visa -= _num(data['network']);
      }
    }
    for (var d in expSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final amount = _num(data['amount']);
      sum -= amount;
      cash -= amount;
    }
    for (var d in depositSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final c = _num(data['cash']);
      final v = _num(data['visa']);
      sum -= (c + v);
      cash -= c;
      visa -= v;
    }
    for (var d in importSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final c = _num(data['cash']);
      final v = _num(data['visa']);
      sum += (c + v);
      cash += c;
      visa += v;
    }

    double safeCash = 0, safeNetwork = 0, safeGold24K = 0;
    try {
      final s = await FS.getCashBoxBalance();
      safeCash = _num(s['cash']);
      safeNetwork = _num(s['network']);
    } catch (_) {}
    try {
      final g = await FS.getSafeGoldSummary();
      safeGold24K = _num(g['total24K']);
    } catch (_) {}

    double remainingKits = 0;
    for (var d in kitsSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final p = _map(data['payload']);
      final orig = _num(p['originalWeight']) != 0
          ? _num(p['originalWeight'])
          : _num(p['weight']);
      final sold = _num(p['soldWeight']);
      if (orig - sold > 0) remainingKits += orig - sold;
    }

    final invIds = invSnap.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      return data['epcHex'] ?? data['id'];
    }).toSet();

    int m18 = 0, m21 = 0, m22 = 0, mGem = 0, mBull = 0;
    double mW18 = 0, mW21 = 0, mW22 = 0, mWBull = 0;
    double mG18 = 0, mG21 = 0, mG22 = 0, mGBull = 0, mCGem = 0;

    for (var doc in allInventoryDocs) {
      final data = doc.data() as Map<String, dynamic>;
      final id = data['epcHex'] ?? data['id'];
      if (invIds.contains(id)) continue;
      final p = _map(data['payload']);
      final cat = data['category']?.toString() ?? 'gold';
      final w = _num(p['weight']);
      final g = _num(p['wage']);
      final c = _num(p['cost']);
      final cr = p['carat']?.toString();
      if (cat == 'gold') {
        if (cr == '18') {
          m18++;
          mW18 += w;
          mG18 += g;
        } else if (cr == '21') {
          m21++;
          mW21 += w;
          mG21 += g;
        } else if (cr == '22') {
          m22++;
          mW22 += w;
          mG22 += g;
        }
      } else if (cat == 'bullion') {
        mBull++;
        mWBull += w;
        mGBull += g;
      } else if (cat == 'gem') {
        mGem++;
        mCGem += c;
      }
    }

    final now = DateTime.now();
    double mSupply = 0, mImport = 0, mExpenses = 0;
    for (var d in depositSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final dt = _date(data['date']);
      if (dt != null && dt.month == now.month && dt.year == now.year) {
        mSupply += _num(data['cash']) + _num(data['visa']);
      }
    }
    for (var d in importSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final dt = _date(data['date']);
      if (dt != null && dt.month == now.month && dt.year == now.year) {
        mImport += _num(data['cash']) + _num(data['visa']);
      }
    }
    for (var d in expSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final dt = _date(data['date']);
      if (dt != null && dt.month == now.month && dt.year == now.year) {
        mExpenses += _num(data['amount']);
      }
    }

    final carat24K =
        carat18 * 18 / 24 + carat21 * 21 / 24 + carat22 * 22 / 24 + carat24;
    final total24K = carat24K + scrap24K + bullionNotCounted - safeGold24K;
    final total21K = total24K * 24 / 21;

    final Map<String, Map<String, double>> sellers = {};
    for (var d in salesSnap.docs) {
      final data = d.data() as Map<String, dynamic>;
      final p = _map(data['payment']);
      final soldBy = p['soldBy']?.toString() ?? 'غير معروف';
      sellers.putIfAbsent(soldBy, () => {'total': 0, 'cash': 0, 'visa': 0});
      sellers[soldBy]!['total'] = sellers[soldBy]!['total']! + _num(p['total']);
      sellers[soldBy]!['cash'] = sellers[soldBy]!['cash']! + _num(p['cash']);
      sellers[soldBy]!['visa'] = sellers[soldBy]!['visa']! + _num(p['visa']);
    }

    return {
      'totalWeight21K': total21K,
      'totalWeight24K': total24K,
      'gold24K': carat24K,
      'scrap24K': scrap24K,
      'bullion24K': bullionNotCounted,
      'carat18': carat18,
      'carat21': carat21,
      'carat22': carat22,
      'carat24': carat24,
      'total': sum - (safeCash + safeNetwork),
      'cash': cash - safeCash,
      'visa': visa - safeNetwork,
      'safeCash': safeCash,
      'safeNetwork': safeNetwork,
      'safeGold24K': safeGold24K,
      'remainingKits': remainingKits,
      'scrapRaw': scrapRaw,
      'bullionWeight': bullionWeight,
      'bullionCount': bullionCount,
      'stonesCount': stonesCount,
      'stonesCost': stonesCost,
      'balancesWeight': balancesWeight,
      'balancesCount': balancesCount,
      'deptCount': deptCount,
      'missing': {
        '18': {'c': m18, 'w': mW18, 'g': mG18},
        '21': {'c': m21, 'w': mW21, 'g': mG21},
        '22': {'c': m22, 'w': mW22, 'g': mG22},
        'bull': {'c': mBull, 'w': mWBull, 'g': mGBull},
        'gem': {'c': mGem, 'cost': mCGem},
      },
      'monthlySupply': mSupply,
      'monthlyImport': mImport,
      'monthlyExpenses': mExpenses,
      'sellers': sellers,
    };
  }

  // ============================================================
  // Items by Category (unfiltered - حالة حالية)
  // ============================================================
  static Future<Map<String, List<Map<String, dynamic>>>>
      _getItemsByCategory() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception("⚠️ لم يتم تسجيل الدخول");

    final results = await Future.wait([
      FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('items')
          .get(),
      FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('balances')
          .get(),
    ]);

    final Map<String, List<Map<String, dynamic>>> categorized = {
      'gold': [],
      'gem': [],
      'bullion': [],
    };

    for (final snap in results) {
      for (final doc in snap.docs) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        var cat = data['category']?.toString() ?? 'gold';
        if (!categorized.containsKey(cat)) cat = 'gold';
        categorized[cat]!.add(data);
      }
    }

    for (final list in categorized.values) {
      list.sort((a, b) {
        final da = _date(a['date']);
        final db = _date(b['date']);
        if (da == null || db == null) return 0;
        return da.compareTo(db);
      });
    }

    return categorized;
  }

  // ============================================================
  // General Balance page builder
  // ============================================================
  static pw.MultiPage _buildGeneralBalancePage(
    Map<String, dynamic> gb,
    pw.Font arabicFont,
    pw.Font arabicFontBold,
  ) {
    return pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      textDirection: pw.TextDirection.rtl,
      theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
      build: (context) => [
        pw.Text("تقرير الرصيد العام",
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Text("حالة حالية (غير مفلترة بالتاريخ)",
            style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
        pw.SizedBox(height: 12),
        _gbSection("إجمالي الوزن العام", [
          _gbRow("بالعيار 21",
              "${_num(gb['totalWeight21K']).toStringAsFixed(3)} جم"),
          _gbRow("بالعيار 24",
              "${_num(gb['totalWeight24K']).toStringAsFixed(3)} جم"),
          _gbRow(
              "  • ذهب (24K)", "${_num(gb['gold24K']).toStringAsFixed(3)} جم"),
          _gbRow(
              "  • كسر (24K)", "${_num(gb['scrap24K']).toStringAsFixed(3)} جم"),
          _gbRow("  • سبائك (24K)",
              "${_num(gb['bullion24K']).toStringAsFixed(3)} جم"),
          _gbRow("  • خزنة (مخصوم)",
              "${_num(gb['safeGold24K']).toStringAsFixed(3)} جم"),
        ]),
        _gbSection("الصندوق", [
          _gbRow("الإجمالي", "${_num(gb['total']).toStringAsFixed(2)} ريال"),
          _gbRow("كاش", "${_num(gb['cash']).toStringAsFixed(2)} ريال"),
          _gbRow("شبكة", "${_num(gb['visa']).toStringAsFixed(2)} ريال"),
          _gbRow("  • خزنة كاش (مخصوم)",
              "${_num(gb['safeCash']).toStringAsFixed(2)}"),
          _gbRow("  • خزنة شبكة (مخصوم)",
              "${_num(gb['safeNetwork']).toStringAsFixed(2)}"),
        ]),
        _gbSection("أوزان معلقة وكسر", [
          _gbRow("الوزن المعلق (بقايا أطقم)",
              "${_num(gb['remainingKits']).toStringAsFixed(3)} جم"),
          _gbRow("وزن الكسر الخام",
              "${_num(gb['scrapRaw']).toStringAsFixed(2)} جم"),
          _gbRow("وزن الكسر (24K)",
              "${_num(gb['scrap24K']).toStringAsFixed(3)} جم"),
        ]),
        _gbSection("توزيع العيارات (وزن خام)", [
          _gbRow("عيار 18", "${_num(gb['carat18']).toStringAsFixed(3)} جم"),
          _gbRow("عيار 21", "${_num(gb['carat21']).toStringAsFixed(3)} جم"),
          _gbRow("عيار 22", "${_num(gb['carat22']).toStringAsFixed(3)} جم"),
          _gbRow("عيار 24", "${_num(gb['carat24']).toStringAsFixed(3)} جم"),
        ]),
        _gbSection("السبائك / الأحجار / الأرصدة", [
          _gbRow("السبائك",
              "${_num(gb['bullionWeight']).toStringAsFixed(2)} جم (عدد ${gb['bullionCount']})"),
          _gbRow("الأحجار",
              "عدد ${gb['stonesCount']} - تكلفة ${_num(gb['stonesCost']).toStringAsFixed(2)}"),
          _gbRow("الأرصدة الجزئية",
              "${_num(gb['balancesWeight']).toStringAsFixed(2)} جم (عدد ${gb['balancesCount']})"),
        ]),
        _gbSection(
            "أقسام المخزون",
            (gb['deptCount'] is Map
                    ? (gb['deptCount'] as Map)
                    : <String, int>{})
                .entries
                .map((e) => _gbRow(_str(e.key), "${e.value}"))
                .toList()),
      ],
    );
  }

  // ============================================================
  // Reusable table helpers
  // ============================================================
  static pw.Widget _buildCodeWidget(Map<String, dynamic> item) {
    final epc = _str(item['epcHex']);
    return pw.Container(
      height: 20, // 🔑 ارتفاع ثابت
      padding: const pw.EdgeInsets.symmetric(horizontal: 2),
      alignment: pw.Alignment.center,
      child: pw.FittedBox(
        fit: pw.BoxFit.scaleDown, // 🔑 تصغير الكود الطويل عشان ميكسرش الجدول
        child: pw.Text(
          epc,
          maxLines: 1,
          softWrap: false,
          textAlign: pw.TextAlign.center,
          style: const pw.TextStyle(fontSize: 8),
        ),
      ),
    );
  }

  static pw.Widget _buildItemTable({
    required List<Map<String, dynamic>> items,
    required String dateField,
    required String headerLast,
    String dateHeader = "تاريخ",
    required pw.Widget totalsWidget,
  }) {
    return pw.Column(children: [
      pw.Table(
        border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
        columnWidths: const {
          0: pw.FlexColumnWidth(3.5),
          1: pw.FlexColumnWidth(1),
          2: pw.FlexColumnWidth(1.5),
          3: pw.FlexColumnWidth(1.5),
          4: pw.FlexColumnWidth(1.5),
          5: pw.FlexColumnWidth(0.8),
          6: pw.FlexColumnWidth(1.2),
          7: pw.FlexColumnWidth(1.2),
          8: pw.FlexColumnWidth(1.5),
          9: pw.FlexColumnWidth(1.5),
        },
        children: [
          pw.TableRow(
            decoration: pw.BoxDecoration(color: PdfColors.grey300),
            children: [
              "كود",
              "نوع",
              dateHeader,
              "وزن",
              "أجر",
              "عيار",
              "قطعة",
              "تكلفة",
              "مكونات",
              "ملاحظات"
            ]
                .map((e) => pw.Padding(
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Text(e,
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.center)))
                .toList(),
          ),
          ...items.map((item) {
            final date = _date(item[dateField]);
            final payload = _map(item['payload']);
            return pw.TableRow(children: [
              _buildCodeWidget(item),
              _cellText(translateCategory(item['category']?.toString())),
              _cellText(
                  date != null ? DateFormat('yyyy/MM/dd').format(date) : "—"),
              _cellText(payload['weight']),
              _cellText(payload['wage']),
              _cellText(payload['carat']),
              _cellText(payload['type']?.toString().isNotEmpty == true
                  ? payload['type'].toString()
                  : (payload['kind']?.toString().isNotEmpty == true
                      ? payload['kind'].toString()
                      : "—")),
              _cellText(payload['cost']),
              _cellText(payload['setComponents']),
              _cellText(payload['notes']),
            ]);
          }),
        ],
      ),
      pw.SizedBox(height: 10),
      pw.Text(headerLast,
          style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
      totalsWidget,
    ]);
  }

  // ============================================================
  // Table only (بدون Column) — للاستخدام داخل MultiPage مباشرة
  // بيسمح للجدول بالانقسام على صفحات متعددة
  // ============================================================
  static pw.Widget _buildItemTableOnly({
    required List<Map<String, dynamic>> items,
    required String dateField,
    String dateHeader = "تاريخ",
  }) {
    final table = pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      columnWidths: const {
        0: pw.FlexColumnWidth(1.0), // QR
        1: pw.FlexColumnWidth(2.7), // كود الشريحة
        2: pw.FlexColumnWidth(1.2), // نوع
        3: pw.FlexColumnWidth(1.6), // تاريخ
        4: pw.FlexColumnWidth(1.2), // وزن
        5: pw.FlexColumnWidth(1.2), // أجر
        6: pw.FlexColumnWidth(0.9), // عيار
        7: pw.FlexColumnWidth(1.5), // قطعة
        8: pw.FlexColumnWidth(2.0), // مكونات
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: [
            "QR",
            "كود الشريحة",
            "نوع",
            dateHeader,
            "وزن",
            "أجر",
            "عيار",
            "قطعة",
            "مكونات"
          ]
              .map((e) => pw.Container(
                    height: 20, // 🔑 ارتفاع ثابت للهيدر
                    alignment: pw.Alignment.center,
                    child: pw.Text(e,
                        style: pw.TextStyle(
                            fontSize: 10, fontWeight: pw.FontWeight.bold),
                        textAlign: pw.TextAlign.center),
                  ))
              .toList(),
        ),
        ...items.map((item) {
          final date = _date(item[dateField]);
          final payload = _map(item['payload']);
          final qrData = _str(payload['qrCode']).trim().isNotEmpty
              ? _str(payload['qrCode']).trim()
              : _str(item['epcHex']).trim();
          return pw.TableRow(children: [
            pw.Container(
              height: 24,
              alignment: pw.Alignment.center,
              padding: const pw.EdgeInsets.all(2),
              child: qrData.isEmpty
                  ? pw.Text("—", style: const pw.TextStyle(fontSize: 8))
                  : pw.BarcodeWidget(
                      barcode: pw.Barcode.qrCode(),
                      data: qrData,
                      width: 20,
                      height: 20,
                    ),
            ),
            _buildCodeWidget(item),
            _cellText(translateCategory(item['category']?.toString())),
            _cellText(
                date != null ? DateFormat('yyyy/MM/dd').format(date) : "—"),
            _cellText(payload['weight']),
            _cellText(payload['wage']),
            _cellText(payload['carat']),
            _cellText(payload['type']?.toString().isNotEmpty == true
                ? payload['type'].toString()
                : (payload['kind']?.toString().isNotEmpty == true
                    ? payload['kind'].toString()
                    : "—")),
            _cellText(payload['setComponents']),
          ]);
        }),
      ],
    );

    // 🔑 سر مهم: نلف الجدول في Align عشان ميسحبش الصفحة لتحت
    return pw.Align(
      alignment: pw.Alignment.topCenter,
      child: table,
    );
  }

  static pw.Widget _buildSimpleMoneyTable(List<Map<String, dynamic>> items) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1),
        1: pw.FlexColumnWidth(2),
        2: pw.FlexColumnWidth(1),
        3: pw.FlexColumnWidth(2),
        4: pw.FlexColumnWidth(1.5),
      },
      children: [
        pw.TableRow(
          decoration: pw.BoxDecoration(color: PdfColors.grey300),
          children: ["نوع", "تاريخ", "كاش", "شبكة", "اجمالي"]
              .map((e) => pw.Padding(
                  padding: const pw.EdgeInsets.all(4),
                  child: pw.Text(e,
                      style: pw.TextStyle(
                          fontSize: 10, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center)))
              .toList(),
        ),
        ...items.map((item) {
          final date = _date(item['date']);
          return pw.TableRow(children: [
            _cellText(item['type']),
            _cellText(
                date != null ? DateFormat('yyyy/MM/dd').format(date) : "—"),
            _cellText(item['cash']),
            _cellText(item['visa']),
            _cellText(item['total']),
          ]);
        }),
      ],
    );
  }

  // ============================================================
  // generatePdfReport
  // ============================================================
  static Future<Uint8List> generatePdfReport(
      List<Map<String, dynamic>> items,
      List<Map<String, dynamic>> inventories,
      List<Map<String, dynamic>> sales,
      List<Map<String, dynamic>> branchTransfers,
      List<Map<String, dynamic>> updates,
      List<Map<String, dynamic>> scrapTransactions,
      List<Map<String, dynamic>> vouchers,
      List<Map<String, dynamic>> expenses,
      List<Map<String, dynamic>> managementDeposits,
      List<Map<String, dynamic>> managementImported,
      DateTime start,
      DateTime end,
      {Set<ReportSection>? sections}) async {
    try {
      final allowed = sections ?? ReportSection.values.toSet();
      final pdf = pw.Document();
      final arabicFont = await PdfGoogleFonts.cairoRegular();
      final arabicFontBold = await PdfGoogleFonts.cairoBold();

      int totalCount = 0;
      double totalWeight = 0, totalWage = 0, totalCost = 0;
      int openingCount = 0;
      double openingWeight = 0, openingWage = 0, openingCost = 0;
      int updatedCount = 0;
      double updatedWeight = 0, updatedWage = 0, updatedCost = 0;
      int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
      double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;
      int opening18 = 0,
          opening21 = 0,
          opening22 = 0,
          openingBullion = 0,
          openingGem = 0;
      double openingWeight18 = 0,
          openingWeight21 = 0,
          openingWeight22 = 0,
          openingWeightBullion = 0;
      int updated18 = 0,
          updated21 = 0,
          updated22 = 0,
          updatedBullion = 0,
          updatedGem = 0;
      double updatedWeight18 = 0,
          updatedWeight21 = 0,
          updatedWeight22 = 0,
          updatedWeightBullion = 0;

      for (var item in items) {
        final payload = _map(item['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        final carat = payload['carat']?.toString();
        final category = item['category']?.toString();
        final fromOpening = item['fromOpeningBalance'] == true;
        if (fromOpening) {
          openingCount++;
          openingWeight += weight;
          openingWage += wage;
          openingCost += cost;
          if (carat == "18") {
            opening18++;
            openingWeight18 += weight;
          }
          if (carat == "21") {
            opening21++;
            openingWeight21 += weight;
          }
          if (carat == "22") {
            opening22++;
            openingWeight22 += weight;
          }
          if (category == "bullion") {
            openingBullion++;
            openingWeightBullion += weight;
          }
          if (category == "gem") {
            openingGem++;
          }
        } else {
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
      }
      for (var update in updates) {
        final payload = _map(update['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        final carat = payload['carat']?.toString();
        final category = update['category']?.toString();
        if (update['updatedAt'] != null) {
          updatedCount++;
          updatedWeight += weight;
          updatedWage += wage;
          updatedCost += cost;
          if (carat == "18") {
            updated18++;
            updatedWeight18 += weight;
          }
          if (carat == "21") {
            updated21++;
            updatedWeight21 += weight;
          }
          if (carat == "22") {
            updated22++;
            updatedWeight22 += weight;
          }
          if (category == "bullion") {
            updatedBullion++;
            updatedWeightBullion += weight;
          }
          if (category == "gem") {
            updatedGem++;
          }
        }
      }

      int invTotalCount = inventories.length;
      double invTotalWeight = 0, invTotalWage = 0, invTotalCost = 0;
      int invCount18 = 0,
          invCount21 = 0,
          invCount22 = 0,
          invCountBullion = 0,
          invCountGem = 0;
      double invWeight18 = 0,
          invWeight21 = 0,
          invWeight22 = 0,
          invWeightBullion = 0;
      for (var inv in inventories) {
        final payload = _map(inv['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        invTotalWeight += weight;
        invTotalWage += wage;
        invTotalCost += cost;
        final carat = payload['carat']?.toString();
        final category = inv['category']?.toString();
        if (carat == "18") {
          invCount18++;
          invWeight18 += weight;
        }
        if (carat == "21") {
          invCount21++;
          invWeight21 += weight;
        }
        if (carat == "22") {
          invCount22++;
          invWeight22 += weight;
        }
        if (category == "bullion") {
          invCountBullion++;
          invWeightBullion += weight;
        }
        if (category == "gem") {
          invCountGem++;
        }
      }

      final invIds =
          inventories.map((inv) => inv['epcHex'] ?? inv['id']).toSet();
      final missingItems = items.where((item) {
        final id = item['epcHex'] ?? item['id'];
        return !invIds.contains(id);
      }).toList();

      int missingCount = 0;
      double missingWeight = 0, missingWage = 0, missingCost = 0;
      int missing18 = 0,
          missing21 = 0,
          missing22 = 0,
          missingBullion = 0,
          missingGem = 0;
      double missingWeight18 = 0,
          missingWeight21 = 0,
          missingWeight22 = 0,
          missingWeightBullion = 0;
      for (var item in missingItems) {
        final payload = _map(item['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        final carat = payload['carat']?.toString();
        final category = item['category']?.toString();
        missingCount++;
        missingWeight += weight;
        missingWage += wage;
        missingCost += cost;
        if (carat == "18") {
          missing18++;
          missingWeight18 += weight;
        }
        if (carat == "21") {
          missing21++;
          missingWeight21 += weight;
        }
        if (carat == "22") {
          missing22++;
          missingWeight22 += weight;
        }
        if (category == "bullion") {
          missingBullion++;
          missingWeightBullion += weight;
        }
        if (category == "gem") {
          missingGem++;
        }
      }

      int salesTotalCount = sales.length;
      double salesTotalWeight = 0, salesTotalWage = 0, salesTotalCost = 0;
      int salesCount18 = 0,
          salesCount21 = 0,
          salesCount22 = 0,
          salesCountBullion = 0,
          salesCountGem = 0;
      double salesWeight18 = 0,
          salesWeight21 = 0,
          salesWeight22 = 0,
          salesWeightBullion = 0;
      for (var sale in sales) {
        final payload = _map(sale['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        salesTotalWeight += weight;
        salesTotalWage += wage;
        salesTotalCost += cost;
        final carat = payload['carat']?.toString();
        final category = sale['category']?.toString();
        if (carat == "18") {
          salesCount18++;
          salesWeight18 += weight;
        }
        if (carat == "21") {
          salesCount21++;
          salesWeight21 += weight;
        }
        if (carat == "22") {
          salesCount22++;
          salesWeight22 += weight;
        }
        if (category == "bullion") {
          salesCountBullion++;
          salesWeightBullion += weight;
        }
        if (category == "gem") {
          salesCountGem++;
        }
      }

      int branchTransfersTotalCount = branchTransfers.length;
      double branchTransfersTotalWeight = 0,
          branchTransfersTotalWage = 0,
          branchTransfersTotalCost = 0;
      int branchTransfersCount18 = 0,
          branchTransfersCount21 = 0,
          branchTransfersCount22 = 0,
          branchTransfersCountBullion = 0,
          branchTransfersCountGem = 0;
      double branchTransfersWeight18 = 0,
          branchTransfersWeight21 = 0,
          branchTransfersWeight22 = 0,
          branchTransfersWeightBullion = 0;
      for (var branchTransfer in branchTransfers) {
        final payload = _map(branchTransfer['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        branchTransfersTotalWeight += weight;
        branchTransfersTotalWage += wage;
        branchTransfersTotalCost += cost;
        final carat = payload['carat']?.toString();
        final category = branchTransfer['category']?.toString();
        if (carat == "18") {
          branchTransfersCount18++;
          branchTransfersWeight18 += weight;
        }
        if (carat == "21") {
          branchTransfersCount21++;
          branchTransfersWeight21 += weight;
        }
        if (carat == "22") {
          branchTransfersCount22++;
          branchTransfersWeight22 += weight;
        }
        if (category == "bullion") {
          branchTransfersCountBullion++;
          branchTransfersWeightBullion += weight;
        }
        if (category == "gem") {
          branchTransfersCountGem++;
        }
      }

      int scrapTransactionsTotalCount = 0;
      double scrapTransactionsTotalWeight = 0,
          scrapTransactionsTotalcash = 0,
          scrapTransactionsTotalnetwork = 0,
          scrapTransactionsTotaltotal = 0;
      int scrapTransactionsCount18 = 0,
          scrapTransactionsCount14 = 0,
          scrapTransactionsCount24 = 0,
          scrapTransactionsCount21 = 0,
          scrapTransactionsCount22 = 0;
      double scrapTransactionsWeight18 = 0,
          scrapTransactionsWeight14 = 0,
          scrapTransactionsWeight24 = 0,
          scrapTransactionsWeight21 = 0,
          scrapTransactionsWeight22 = 0;
      for (var scrapTransaction in scrapTransactions) {
        final weight = _num(scrapTransaction['weight']);
        final cash = _num(scrapTransaction['cash']);
        final network = _num(scrapTransaction['network']);
        final total = _num(scrapTransaction['total']);
        final carat = scrapTransaction['carat']?.toString();
        final type =
            scrapTransaction['type']?.toString().trim().toLowerCase() ?? '';
        if (type.isNotEmpty && (type == 'sale' || type == 'add')) {
          scrapTransactionsTotalCount += 1;
          scrapTransactionsTotalWeight += weight;
          scrapTransactionsTotalcash += cash;
          scrapTransactionsTotalnetwork += network;
          scrapTransactionsTotaltotal += total;
          if (carat == "14") {
            scrapTransactionsCount14++;
            scrapTransactionsWeight14 += weight;
          }
          if (carat == "18") {
            scrapTransactionsCount18++;
            scrapTransactionsWeight18 += weight;
          }
          if (carat == "21") {
            scrapTransactionsCount21++;
            scrapTransactionsWeight21 += weight;
          }
          if (carat == "22") {
            scrapTransactionsCount22++;
            scrapTransactionsWeight22 += weight;
          }
          if (carat == "24") {
            scrapTransactionsCount24++;
            scrapTransactionsWeight24 += weight;
          }
        }
      }

      int vouchersTotalCount = 0,
          voucherspaymentCount = 0,
          vouchersreceiptCount = 0;
      double vouchersTotalWeight = 0,
          vouchersTotalcash = 0,
          vouchersTotalnetwork = 0,
          vouchersTotaltotal = 0;
      int vouchersCount18 = 0, vouchersCount21 = 0, vouchersCount22 = 0;
      double vouchersWeight18 = 0, vouchersWeight21 = 0, vouchersWeight22 = 0;
      for (var voucher in vouchers) {
        final weight = _num(voucher['weight']);
        final cash = _num(voucher['cash']);
        final network = _num(voucher['network']);
        final total = _num(voucher['total']);
        final carat = voucher['carat']?.toString();
        final type = voucher['type']?.toString().trim().toLowerCase() ?? '';
        vouchersTotalCount += 1;
        if (type == 'payment') {
          voucherspaymentCount += 1;
          vouchersTotalWeight += weight;
          vouchersTotalcash += cash;
          vouchersTotalnetwork += network;
          vouchersTotaltotal += total;
          if (carat == "18") {
            vouchersCount18++;
            vouchersWeight18 += weight;
          }
          if (carat == "21") {
            vouchersCount21++;
            vouchersWeight21 += weight;
          }
          if (carat == "22") {
            vouchersCount22++;
            vouchersWeight22 += weight;
          }
        } else if (type == 'receipt') {
          vouchersreceiptCount += 1;
          vouchersTotalWeight -= weight;
          vouchersTotalcash -= cash;
          vouchersTotalnetwork -= network;
          vouchersTotaltotal -= total;
          if (carat == "18") {
            vouchersCount18++;
            vouchersWeight18 -= weight;
          }
          if (carat == "21") {
            vouchersCount21++;
            vouchersWeight21 -= weight;
          }
          if (carat == "22") {
            vouchersCount22++;
            vouchersWeight22 -= weight;
          }
        }
      }

      int expensesTotalCount = 0;
      double expensesTotal = 0;
      for (var expense in expenses) {
        final amount = _num(expense['amount']);
        expensesTotal += amount;
        expensesTotalCount += 1;
      }

      int managementDepositsTotalCount = 0;
      double managementDepositsTotalcash = 0,
          managementDepositsTotalnetwork = 0,
          managementDepositsTotaltotal = 0;
      for (var managementDeposit in managementDeposits) {
        managementDepositsTotalCount += 1;
        managementDepositsTotalcash += _num(managementDeposit['cash']);
        managementDepositsTotalnetwork += _num(managementDeposit['visa']);
        managementDepositsTotaltotal += _num(managementDeposit['total']);
      }

      int managementImportedTotalCount = 0;
      double managementImportedTotalcash = 0,
          managementImportedTotalnetwork = 0,
          managementImportedTotaltotal = 0;
      for (var managementImport in managementImported) {
        managementImportedTotalCount += 1;
        managementImportedTotalcash += _num(managementImport['cash']);
        managementImportedTotalnetwork += _num(managementImport['visa']);
        managementImportedTotaltotal += _num(managementImport['total']);
      }

      final Map<String, Map<String, double>> sellersTotals = {};
      for (var sale in sales) {
        final payment = _map(sale['payment']);
        final soldBy = payment['soldBy']?.toString() ?? 'غير معروف';
        final total = _num(payment['total']);
        final cash = _num(payment['cash']);
        final visa = _num(payment['visa']);
        sellersTotals.putIfAbsent(
            soldBy, () => {'total': 0, 'cash': 0, 'visa': 0});
        sellersTotals[soldBy]!['total'] =
            sellersTotals[soldBy]!['total']! + total;
        sellersTotals[soldBy]!['cash'] = sellersTotals[soldBy]!['cash']! + cash;
        sellersTotals[soldBy]!['visa'] = sellersTotals[soldBy]!['visa']! + visa;
      }

      final image = pw.MemoryImage(
        (await rootBundle.load('assets/gold.png')).buffer.asUint8List(),
      );

      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
        build: (context) {
          final pageWidth = PdfPageFormat.a4.width;
          final pageHeight = PdfPageFormat.a4.height;
          return pw.Stack(children: [
            pw.Container(
              width: pageWidth,
              height: pageHeight,
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(color: PdfColors.amber600, width: 3),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(40),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.start,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Image(image, width: 60, height: 60),
                  pw.SizedBox(height: 10),
                  pw.Text("تقارير المخزون",
                      style: pw.TextStyle(
                          fontSize: 26,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black),
                      textAlign: pw.TextAlign.center),
                  pw.SizedBox(height: 6),
                  pw.Container(
                      height: 2,
                      width: pageWidth * 0.4,
                      color: PdfColors.amber600),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    "الفترة من ${DateFormat('yyyy/MM/dd').format(start)} "
                    "إلى ${DateFormat('yyyy/MM/dd').format(end)}",
                    style: pw.TextStyle(fontSize: 16, color: PdfColors.black),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ),
          ]);
        },
      ));

      if (allowed.contains(ReportSection.openingBalance)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول الرصيد الافتتاحي",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildItemTable(
              items:
                  items.where((e) => e['fromOpeningBalance'] == true).toList(),
              dateField: 'date',
              headerLast: "إجماليات الرصيد الافتتاحي",
              totalsWidget: _buildTotals(
                  openingCount,
                  opening18,
                  opening21,
                  opening22,
                  openingBullion,
                  openingGem,
                  openingWeight,
                  openingWage,
                  openingCost,
                  openingWeight18,
                  openingWeight21,
                  openingWeight22,
                  openingWeightBullion),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.entry)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول الإدخال",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildItemTable(
              items:
                  items.where((e) => e['fromOpeningBalance'] != true).toList(),
              dateField: 'date',
              headerLast: "إجماليات الإدخال",
              totalsWidget: _buildTotals(
                  totalCount,
                  count18,
                  count21,
                  count22,
                  countBullion,
                  countGem,
                  totalWeight,
                  totalWage,
                  totalCost,
                  weight18,
                  weight21,
                  weight22,
                  weightBullion),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.missing)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول المفقود",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildItemTable(
              items: missingItems,
              dateField: 'date',
              headerLast: "إجماليات المفقود",
              totalsWidget: _buildTotals(
                  missingCount,
                  missing18,
                  missing21,
                  missing22,
                  missingBullion,
                  missingGem,
                  missingWeight,
                  missingWage,
                  missingCost,
                  missingWeight18,
                  missingWeight21,
                  missingWeight22,
                  missingWeightBullion),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.inventory)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول الجرد",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildItemTable(
              items: inventories,
              dateField: 'lastSeenAt',
              headerLast: "إجماليات الجرد",
              dateHeader: "آخر ظهور",
              totalsWidget: _buildTotals(
                  invTotalCount,
                  invCount18,
                  invCount21,
                  invCount22,
                  invCountBullion,
                  invCountGem,
                  invTotalWeight,
                  invTotalWage,
                  invTotalCost,
                  invWeight18,
                  invWeight21,
                  invWeight22,
                  invWeightBullion),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.updates)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول التعديلات",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildItemTable(
              items: updates.where((e) => e['updatedAt'] != null).toList(),
              dateField: 'updatedAt',
              headerLast: "إجماليات التعديلات",
              totalsWidget: _buildTotals(
                  updatedCount,
                  updated18,
                  updated21,
                  updated22,
                  updatedBullion,
                  updatedGem,
                  updatedWeight,
                  updatedWage,
                  updatedCost,
                  updatedWeight18,
                  updatedWeight21,
                  updatedWeight22,
                  updatedWeightBullion),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.sales)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول المبيعات",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(3.5),
                1: pw.FlexColumnWidth(1.9),
                2: pw.FlexColumnWidth(1),
                3: pw.FlexColumnWidth(1.5),
                4: pw.FlexColumnWidth(1.5),
                5: pw.FlexColumnWidth(1),
                6: pw.FlexColumnWidth(1.5),
                7: pw.FlexColumnWidth(1.7),
                8: pw.FlexColumnWidth(1.5),
                9: pw.FlexColumnWidth(1.5),
                10: pw.FlexColumnWidth(1.5),
                11: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: PdfColors.grey300),
                  children: [
                    "كود",
                    "مستخدم",
                    "نوع",
                    "تاريخ",
                    "وزن",
                    "عيار",
                    "قطعة",
                    "مكونات",
                    "كاش",
                    "شبكة",
                    "اجمالي",
                    "ملاحظات"
                  ]
                      .map((e) => pw.Padding(
                          padding: const pw.EdgeInsets.all(4),
                          child: pw.Text(e,
                              style: pw.TextStyle(
                                  fontSize: 10, fontWeight: pw.FontWeight.bold),
                              textAlign: pw.TextAlign.center)))
                      .toList(),
                ),
                ...sales.map((sale) {
                  final date = _date(sale['soldAt']);
                  final payload = _map(sale['payload']);
                  final payment = _map(sale['payment']);
                  return pw.TableRow(children: [
                    _buildCodeWidget(sale),
                    _cellText(payment['soldBy']),
                    _cellText(translateCategory(sale['category']?.toString())),
                    _cellText(date != null
                        ? DateFormat('yyyy/MM/dd').format(date)
                        : "—"),
                    _cellText(payload['weight']),
                    _cellText(payload['carat']),
                    _cellText(payload['type']?.toString().isNotEmpty == true
                        ? payload['type'].toString()
                        : (payload['kind']?.toString().isNotEmpty == true
                            ? payload['kind'].toString()
                            : "—")),
                    _cellText(payload['setComponents']),
                    _cellText(payment['cash']),
                    _cellText(payment['visa']),
                    _cellText(payment['total']),
                    _cellText(payload['notes']),
                  ]);
                }),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text("إجماليات المبيعات",
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            _buildTotals(
                salesTotalCount,
                salesCount18,
                salesCount21,
                salesCount22,
                salesCountBullion,
                salesCountGem,
                salesTotalWeight,
                salesTotalWage,
                salesTotalCost,
                salesWeight18,
                salesWeight21,
                salesWeight22,
                salesWeightBullion),
          ],
        ));
      }

      if (allowed.contains(ReportSection.sellersTotals)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.SizedBox(height: 10),
            pw.Text("إجماليات البائعين",
                style:
                    pw.TextStyle(fontSize: 30, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(3),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(2),
                3: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      _cell("البائع", bold: true),
                      _cell("الإجمالي", bold: true),
                      _cell("كاش", bold: true),
                      _cell("شبكة", bold: true)
                    ]),
                ...sellersTotals.entries.map((e) => pw.TableRow(children: [
                      _cell(e.key),
                      _cell((e.value['total'] ?? 0).toStringAsFixed(2)),
                      _cell((e.value['cash'] ?? 0).toStringAsFixed(2)),
                      _cell((e.value['visa'] ?? 0).toStringAsFixed(2)),
                    ])),
              ],
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.transfers)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول التحويلات",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildItemTable(
              items: branchTransfers,
              dateField: 'date',
              headerLast: "إجماليات التحويلات",
              totalsWidget: _buildTotals(
                  branchTransfersTotalCount,
                  branchTransfersCount18,
                  branchTransfersCount21,
                  branchTransfersCount22,
                  branchTransfersCountBullion,
                  branchTransfersCountGem,
                  branchTransfersTotalWeight,
                  branchTransfersTotalWage,
                  branchTransfersTotalCost,
                  branchTransfersWeight18,
                  branchTransfersWeight21,
                  branchTransfersWeight22,
                  branchTransfersWeightBullion),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.scrap)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول الكسر",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(1),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(1),
                3: pw.FlexColumnWidth(2),
                4: pw.FlexColumnWidth(1.5),
                5: pw.FlexColumnWidth(1.5),
                6: pw.FlexColumnWidth(1.5),
                7: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      "نوع",
                      "تاريخ",
                      "عيار",
                      "وزن",
                      "كاش",
                      "شبكة",
                      "اجمالي",
                      "ملاحظات"
                    ]
                        .map((e) => pw.Padding(
                            padding: const pw.EdgeInsets.all(4),
                            child: pw.Text(e,
                                style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold),
                                textAlign: pw.TextAlign.center)))
                        .toList()),
                ...scrapTransactions.where((s) {
                  final t = s['type']?.toString().trim().toLowerCase() ?? '';
                  return t == 'sale' || t == 'add';
                }).map((s) {
                  final date = _date(s['date']);
                  final type = s['type']?.toString().trim().toLowerCase();
                  return pw.TableRow(children: [
                    _cellText(type == 'add'
                        ? 'شراء'
                        : (type == 'sale' ? 'بيع' : '—')),
                    _cellText(date != null
                        ? DateFormat('yyyy/MM/dd').format(date)
                        : "—"),
                    _cellText(s['carat']),
                    _cellText(s['weight']),
                    _cellText(s['cash']),
                    _cellText(s['network']),
                    _cellText(s['total']),
                    _cellText(s['notes']),
                  ]);
                }),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text("إجماليات الكسر",
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Bullet(
                        text:
                            "إجمالي عدد الشرائح: $scrapTransactionsTotalCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد شرائح عيار 14 : $scrapTransactionsCount14 ( وزن: ${scrapTransactionsWeight14.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد شرائح عيار 18 : $scrapTransactionsCount18 ( وزن: ${scrapTransactionsWeight18.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد شرائح عيار 21 : $scrapTransactionsCount21 ( وزن: ${scrapTransactionsWeight21.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد شرائح عيار 22 : $scrapTransactionsCount22 ( وزن: ${scrapTransactionsWeight22.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد شرائح عيار 24 : $scrapTransactionsCount24 ( وزن: ${scrapTransactionsWeight24.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الوزن الكلي : ${scrapTransactionsTotalWeight.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الشبكة الكلي : ${scrapTransactionsTotalnetwork.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الكاش الكلي : ${scrapTransactionsTotalcash.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي السعر الكلي : ${scrapTransactionsTotaltotal.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                  ]),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.vouchers)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول السندات",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(1),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(1),
                3: pw.FlexColumnWidth(2),
                4: pw.FlexColumnWidth(1.5),
                5: pw.FlexColumnWidth(1.5),
                6: pw.FlexColumnWidth(1.5),
                7: pw.FlexColumnWidth(1.5),
                8: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: [
                      "سند",
                      "تاريخ",
                      "عيار",
                      "وزن",
                      "كاش",
                      "شبكة",
                      "اجمالي",
                      "مندوب",
                      "مورد"
                    ]
                        .map((e) => pw.Padding(
                            padding: const pw.EdgeInsets.all(4),
                            child: pw.Text(e,
                                style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold),
                                textAlign: pw.TextAlign.center)))
                        .toList()),
                ...vouchers.where((v) {
                  final t = v['type']?.toString().trim().toLowerCase() ?? '';
                  return t == 'receipt' || t == 'payment';
                }).map((v) {
                  final date = _date(v['date']);
                  final type = v['type']?.toString().trim().toLowerCase();
                  return pw.TableRow(children: [
                    _cellText(type == 'payment'
                        ? 'صرف'
                        : (type == 'receipt' ? 'قبض' : '—')),
                    _cellText(date != null
                        ? DateFormat('yyyy/MM/dd').format(date)
                        : "—"),
                    _cellText(v['carat']),
                    _cellText(v['weight']),
                    _cellText(v['cash']),
                    _cellText(v['network']),
                    _cellText(v['total']),
                    _cellText(v['delegate']),
                    _cellText(v['supplierName']),
                  ]);
                }),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text("إجماليات السندات",
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Bullet(
                        text: "إجمالي عدد السندات: $vouchersTotalCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text: "إجمالي عدد سندات الصرف: $voucherspaymentCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text: "إجمالي عدد سندات القبض: $vouchersreceiptCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد سندات عيار 18 : $vouchersCount18 ( وزن: ${vouchersWeight18.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد سندات عيار 21 : $vouchersCount21 ( وزن: ${vouchersWeight21.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "عدد سندات عيار 22 : $vouchersCount22 ( وزن: ${vouchersWeight22.toStringAsFixed(2)} )",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الوزن الكلي : ${vouchersTotalWeight.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الشبكة الكلي : ${vouchersTotalnetwork.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الكاش الكلي : ${vouchersTotalcash.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي السعر الكلي : ${vouchersTotaltotal.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                  ]),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.expenses)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول المصروفات",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(2),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(2),
                3: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                    decoration: pw.BoxDecoration(color: PdfColors.grey300),
                    children: ["نوع", "تاريخ", "مصروف", "سبب الصرف"]
                        .map((e) => pw.Padding(
                            padding: const pw.EdgeInsets.all(4),
                            child: pw.Text(e,
                                style: pw.TextStyle(
                                    fontSize: 10,
                                    fontWeight: pw.FontWeight.bold),
                                textAlign: pw.TextAlign.center)))
                        .toList()),
                ...expenses.map((e) {
                  final date = _date(e['date']);
                  return pw.TableRow(children: [
                    _cellText(e['type']),
                    _cellText(date != null
                        ? DateFormat('yyyy/MM/dd').format(date)
                        : "—"),
                    _cellText(e['amount']),
                    _cellText(e['note']),
                  ]);
                }),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Text("إجمالي المصروفات",
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Bullet(
                        text: "إجمالي عدد المصروفات: $expensesTotalCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text: "إجمالي قيمة المصروفات: $expensesTotal",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                  ]),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.deposits)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول توريد للادارة",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildSimpleMoneyTable(managementDeposits),
            pw.SizedBox(height: 10),
            pw.Text("إجماليات التوريد للادارة",
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Bullet(
                        text:
                            "إجمالي عدد التوريدات: $managementDepositsTotalCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الشبكة الكلي : ${managementDepositsTotalnetwork.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الكاش الكلي : ${managementDepositsTotalcash.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي السعر الكلي : ${managementDepositsTotaltotal.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                  ]),
            ),
          ],
        ));
      }

      if (allowed.contains(ReportSection.imports)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("جدول استيرادات من الادارة",
                style:
                    pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            _buildSimpleMoneyTable(managementImported),
            pw.SizedBox(height: 10),
            pw.Text("إجماليات الاستيرادات من الادارة",
                style:
                    pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Bullet(
                        text:
                            "إجمالي عدد التوريدات: $managementImportedTotalCount",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الشبكة الكلي : ${managementImportedTotalnetwork.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي الكاش الكلي : ${managementImportedTotalcash.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                    pw.Bullet(
                        text:
                            "إجمالي السعر الكلي : ${managementImportedTotaltotal.toStringAsFixed(2)}",
                        style: pw.TextStyle(fontSize: 8),
                        textAlign: pw.TextAlign.right),
                  ]),
            ),
          ],
        ));
      }

      // ============================================================
      // قسم الأصناف (ذهب + أحجار + سبائك)
      // ============================================================
      // ============================================================
      // قسم الأصناف (ذهب + أحجار + سبائك) — نسخة تدعم الانقسام
      // ============================================================
      if (allowed.contains(ReportSection.items)) {
        try {
          final categorized = await _getItemsByCategory();
          final gold = categorized['gold']!;
          final gem = categorized['gem']!;
          final bullion = categorized['bullion']!;
          final grandTotal = gold.length + gem.length + bullion.length;

          Map<String, dynamic> computeTotals(List<Map<String, dynamic>> list) {
            int c18 = 0, c21 = 0, c22 = 0, cBull = 0, cGem = 0;
            double w18 = 0, w21 = 0, w22 = 0, wBull = 0;
            double totalW = 0, totalG = 0, totalC = 0;
            for (final it in list) {
              final p = _map(it['payload']);
              final w = _num(p['weight']);
              final g = _num(p['wage']);
              final c = _num(p['cost']);
              totalW += w;
              totalG += g;
              totalC += c;
              final cr = p['carat']?.toString();
              final ct = it['category']?.toString();
              if (cr == '18') {
                c18++;
                w18 += w;
              } else if (cr == '21') {
                c21++;
                w21 += w;
              } else if (cr == '22') {
                c22++;
                w22 += w;
              }
              if (ct == 'bullion') {
                cBull++;
                wBull += w;
              }
              if (ct == 'gem') cGem++;
            }
            return {
              'count': list.length,
              'c18': c18,
              'c21': c21,
              'c22': c22,
              'cBull': cBull,
              'cGem': cGem,
              'w18': w18,
              'w21': w21,
              'w22': w22,
              'wBull': wBull,
              'totalW': totalW,
              'totalG': totalG,
              'totalC': totalC,
            };
          }

          final goldT = computeTotals(gold);
          final gemT = computeTotals(gem);
          final bullT = computeTotals(bullion);

          // 🔑 helper: يرجّع List<pw.Widget> عشان نـ flatten كل حاجة
          List<pw.Widget> categoryWidgets(String title,
              List<Map<String, dynamic>> list, Map<String, dynamic> t) {
            final widgets = <pw.Widget>[];

            // عنوان القسم
            widgets.add(pw.Container(
              width: double.infinity,
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: pw.BoxDecoration(
                color: PdfColors.amber100,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text("$title  (${list.length} قطعة)",
                  style: pw.TextStyle(
                      fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ));
            widgets.add(pw.SizedBox(height: 6));

            // الجدول (مباشرة في multi-page build عشان يقدر ينقسم)
            if (list.isEmpty) {
              widgets.add(pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text("لا توجد أصناف في هذا القسم",
                    style: const pw.TextStyle(
                        fontSize: 10, color: PdfColors.grey700)),
              ));
            } else {
              widgets.add(_buildItemTableOnly(
                items: list,
                dateField: 'date',
              ));
            }

            // الإجماليات
            widgets.add(pw.SizedBox(height: 10));
            widgets.add(pw.Text("إجماليات $title",
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold)));
            widgets.add(_buildTotals(
              _int(t['count']),
              _int(t['c18']),
              _int(t['c21']),
              _int(t['c22']),
              _int(t['cBull']),
              _int(t['cGem']),
              _num(t['totalW']),
              _num(t['totalG']),
              _num(t['totalC']),
              _num(t['w18']),
              _num(t['w21']),
              _num(t['w22']),
              _num(t['wBull']),
            ));
            widgets.add(pw.SizedBox(height: 16));

            return widgets;
          }

          pdf.addPage(pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            textDirection: pw.TextDirection.rtl,
            theme:
                pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
            build: (context) => [
              pw.Text("جدول الأصناف الموجودة",
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text(
                  "حالة حالية (غير مفلترة بالتاريخ) — إجمالي $grandTotal قطعة",
                  style: const pw.TextStyle(
                      fontSize: 10, color: PdfColors.grey700)),
              pw.SizedBox(height: 12),
              ...categoryWidgets("ذهب", gold, goldT),
              ...categoryWidgets("أحجار", gem, gemT),
              ...categoryWidgets("سبائك", bullion, bullT),
            ],
          ));
        } catch (e, st) {
          _logError("Items by Category Page", e, st);
        }
      }

      if (allowed.contains(ReportSection.safeTotals)) {
        try {
          final safeResults = await Future.wait<QuerySnapshot>([
            FS.salesCol().get(),
            FS.scrapCol().where("type", isEqualTo: "sale").get(),
            FS.scrapCol().where("type", isEqualTo: "add").get(),
            FS.vouchersCol().where("type", isEqualTo: "payment").get(),
            FS.expensesCol().get(),
            FS.depositsCol().get(),
            FS.ImportedCol().get(),
          ]);
          double sum = 0.0, cash = 0.0, visa = 0.0;
          for (var d in safeResults[0].docs) {
            final data = d.data() as Map<String, dynamic>;
            final p = _map(data['payment']);
            sum += _num(p['total']);
            cash += _num(p['cash']);
            visa += _num(p['visa']);
          }
          for (var d in safeResults[1].docs) {
            final data = d.data() as Map<String, dynamic>;
            sum += _num(data['total']);
            cash += _num(data['cash']);
            visa += _num(data['network']);
          }
          for (var d in safeResults[2].docs) {
            final data = d.data() as Map<String, dynamic>;
            sum -= _num(data['total']);
            cash -= _num(data['cash']);
            visa -= _num(data['network']);
          }
          for (var d in safeResults[3].docs) {
            final data = d.data() as Map<String, dynamic>;
            sum -= _num(data['total']);
            cash -= _num(data['cash']);
            visa -= _num(data['network']);
          }
          for (var d in safeResults[4].docs) {
            final data = d.data() as Map<String, dynamic>;
            final amount = _num(data['amount']);
            sum -= amount;
            cash -= amount;
          }
          for (var d in safeResults[5].docs) {
            final data = d.data() as Map<String, dynamic>;
            final c = _num(data['cash']);
            final v = _num(data['visa']);
            sum -= c + v;
            cash -= c;
            visa -= v;
          }
          for (var d in safeResults[6].docs) {
            final data = d.data() as Map<String, dynamic>;
            final c = _num(data['cash']);
            final v = _num(data['visa']);
            sum += c + v;
            cash += c;
            visa += v;
          }
          pdf.addPage(pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            textDirection: pw.TextDirection.rtl,
            theme:
                pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
            build: (context) => [
              pw.SizedBox(height: 15),
              pw.Text("إجماليات الصندوق",
                  style: pw.TextStyle(
                      fontSize: 30, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Table(
                border:
                    pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                columnWidths: const {
                  0: pw.FlexColumnWidth(3),
                  1: pw.FlexColumnWidth(2)
                },
                children: [
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text("إجمالي الكاش",
                            style: pw.TextStyle(
                                fontSize: 20, fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(cash.toStringAsFixed(2),
                            style: const pw.TextStyle(fontSize: 20),
                            textAlign: pw.TextAlign.center)),
                  ]),
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text("إجمالي الشبكة",
                            style: pw.TextStyle(
                                fontSize: 20, fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(visa.toStringAsFixed(2),
                            style: const pw.TextStyle(fontSize: 20),
                            textAlign: pw.TextAlign.center)),
                  ]),
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text("الإجمالي الكلي",
                            style: pw.TextStyle(
                                fontSize: 20, fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(sum.toStringAsFixed(2),
                            style: const pw.TextStyle(fontSize: 20),
                            textAlign: pw.TextAlign.center)),
                  ]),
                ],
              ),
            ],
          ));
        } catch (e, st) {
          _logError("Safe Totals Page", e, st);
        }
      }

      if (allowed.contains(ReportSection.generalBalance)) {
        try {
          final gb = await _getGeneralBalanceSnapshot();
          pdf.addPage(_buildGeneralBalancePage(gb, arabicFont, arabicFontBold));
        } catch (e, st) {
          _logError("General Balance Page", e, st);
        }
      }

      return pdf.save();
    } catch (e, st) {
      _logError("generatePdfReport (Outer)", e, st);
      rethrow;
    }
  }

  // ============================================================
  // _loadReportData
  // ============================================================
  static Future<List<List<Map<String, dynamic>>>> _loadReportData(
      DateTime start, DateTime end, Set<ReportSection> sections) async {
    try {
      final needsItems = sections.any((section) => {
            ReportSection.openingBalance,
            ReportSection.entry,
            ReportSection.missing,
          }.contains(section));
      final needsSales = sections.any((section) => {
            ReportSection.sales,
            ReportSection.sellersTotals,
          }.contains(section));
      Future<List<Map<String, dynamic>>> empty() async =>
          <Map<String, dynamic>>[];

      return await Future.wait<List<Map<String, dynamic>>>([
        needsItems ? getItemsByDateRange(start, end) : empty(),
        sections.contains(ReportSection.updates)
            ? getupdatesByDateRange(start, end)
            : empty(),
        sections.contains(ReportSection.inventory)
            ? getInventoriesByDateRange(start, end)
            : empty(),
        needsSales ? getSalesByDateRange(start, end) : empty(),
        sections.contains(ReportSection.transfers)
            ? getBranchTransfersByDateRange(start, end)
            : empty(),
        sections.contains(ReportSection.scrap)
            ? getScrapTransactionsByDateRange(start, end)
            : empty(),
        sections.contains(ReportSection.vouchers)
            ? getvouchersByDateRange(start, end)
            : empty(),
        sections.contains(ReportSection.expenses)
            ? getexpensesByDateRange(start, end)
            : empty(),
        sections.contains(ReportSection.deposits)
            ? getmanagementDepositsByDateRange(start, end)
            : empty(),
        sections.contains(ReportSection.imports)
            ? getmanagementImportedByDateRange(start, end)
            : empty(),
      ]);
    } catch (e, st) {
      _logError("_loadReportData", e, st);
      rethrow;
    }
  }

  // ============================================================
  // printReport
  // ============================================================
  static Future<void> printReport(DateTime start, DateTime end,
      {Set<ReportSection>? sections}) async {
    try {
      final results = await _loadReportData(
          start, end, sections ?? ReportSection.values.toSet());
      final pdfData = await generatePdfReport(
        results[0],
        results[2],
        results[3],
        results[4],
        results[1],
        results[5],
        results[6],
        results[7],
        results[8],
        results[9],
        start,
        end,
        sections: sections,
      );
      await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdfData);
    } catch (e, st) {
      _logError("printReport (Main UI Call)", e, st);
      rethrow;
    }
  }

  // ============================================================
  // runScheduledReport
  // ============================================================
  static Future<bool> runScheduledReport(DateTime start, DateTime end) async {
    try {
      final results = await Future.wait<List<Map<String, dynamic>>>([
        getItemsByDateRange(start, end),
        getupdatesByDateRange(start, end),
        getInventoriesByDateRange(start, end),
        getSalesByDateRange(start, end),
        getBranchTransfersByDateRange(start, end),
        getScrapTransactionsByDateRange(start, end),
        getvouchersByDateRange(start, end),
        getexpensesByDateRange(start, end),
        getmanagementDepositsByDateRange(start, end),
        getmanagementImportedByDateRange(start, end),
      ]);
      final pdfData = await generatePdfReport(
        results[0],
        results[2],
        results[3],
        results[4],
        results[1],
        results[5],
        results[6],
        results[7],
        results[8],
        results[9],
        start,
        end,
      );
      Directory? downloadsDir;
      if (Platform.isAndroid) {
        downloadsDir = Directory("/storage/emulated/0/Download");
      } else {
        downloadsDir = await getApplicationDocumentsDirectory();
      }
      final filePath =
          "${downloadsDir.path}/report_${DateTime.now().millisecondsSinceEpoch}.pdf";
      await File(filePath).writeAsBytes(pdfData);
      debugPrint("🚀 التقرير اتحفظ هنا: $filePath");
      return true;
    } catch (e, st) {
      _logError("runScheduledReport", e, st);
      return false;
    }
  }

  // ============================================================
  // printReportTotal
  // ============================================================
  static Future<void> printReportTotal(DateTime start, DateTime end,
      {Set<ReportSection>? sections}) async {
    try {
      final results = await _loadReportData(
          start, end, sections ?? ReportSection.values.toSet());
      final pdfData = await generatePdfTotal(
        results[0],
        results[2],
        results[3],
        results[4],
        results[1],
        results[5],
        results[6],
        results[7],
        results[8],
        results[9],
        start,
        end,
        sections: sections,
      );
      await Printing.layoutPdf(
          onLayout: (PdfPageFormat format) async => pdfData);
    } catch (e, st) {
      _logError("printReportTotal (Main UI Call)", e, st);
      rethrow;
    }
  }

  // ============================================================
  // generatePdfTotal
  // ============================================================
  static Future<Uint8List> generatePdfTotal(
      List<Map<String, dynamic>> items,
      List<Map<String, dynamic>> inventories,
      List<Map<String, dynamic>> sales,
      List<Map<String, dynamic>> branchTransfers,
      List<Map<String, dynamic>> updates,
      List<Map<String, dynamic>> scrapTransactions,
      List<Map<String, dynamic>> vouchers,
      List<Map<String, dynamic>> expenses,
      List<Map<String, dynamic>> managementDeposits,
      List<Map<String, dynamic>> managementImported,
      DateTime start,
      DateTime end,
      {Set<ReportSection>? sections}) async {
    try {
      final allowed = sections ?? ReportSection.values.toSet();
      final pdf = pw.Document();
      final arabicFont = await PdfGoogleFonts.cairoRegular();
      final arabicFontBold = await PdfGoogleFonts.cairoBold();

      int totalCount = 0, openingCount = 0, updatedCount = 0;
      double totalWeight = 0, totalWage = 0, totalCost = 0;
      double openingWeight = 0, openingWage = 0, openingCost = 0;
      double updatedWeight = 0, updatedWage = 0, updatedCost = 0;
      int count18 = 0, count21 = 0, count22 = 0, countBullion = 0, countGem = 0;
      double weight18 = 0, weight21 = 0, weight22 = 0, weightBullion = 0;
      int opening18 = 0,
          opening21 = 0,
          opening22 = 0,
          openingBullion = 0,
          openingGem = 0;
      double openingWeight18 = 0,
          openingWeight21 = 0,
          openingWeight22 = 0,
          openingWeightBullion = 0;
      int updated18 = 0,
          updated21 = 0,
          updated22 = 0,
          updatedBullion = 0,
          updatedGem = 0;
      double updatedWeight18 = 0,
          updatedWeight21 = 0,
          updatedWeight22 = 0,
          updatedWeightBullion = 0;

      for (var item in items) {
        final payload = _map(item['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        final carat = payload['carat']?.toString();
        final category = item['category']?.toString();
        final fromOpening = item['fromOpeningBalance'] == true;
        if (fromOpening) {
          openingCount++;
          openingWeight += weight;
          openingWage += wage;
          openingCost += cost;
          if (carat == "18") {
            opening18++;
            openingWeight18 += weight;
          }
          if (carat == "21") {
            opening21++;
            openingWeight21 += weight;
          }
          if (carat == "22") {
            opening22++;
            openingWeight22 += weight;
          }
          if (category == "bullion") {
            openingBullion++;
            openingWeightBullion += weight;
          }
          if (category == "gem") {
            openingGem++;
          }
        } else {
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
      }
      for (var update in updates) {
        final payload = _map(update['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        final carat = payload['carat']?.toString();
        final category = update['category']?.toString();
        if (update['updatedAt'] != null) {
          updatedCount++;
          updatedWeight += weight;
          updatedWage += wage;
          updatedCost += cost;
          if (carat == "18") {
            updated18++;
            updatedWeight18 += weight;
          }
          if (carat == "21") {
            updated21++;
            updatedWeight21 += weight;
          }
          if (carat == "22") {
            updated22++;
            updatedWeight22 += weight;
          }
          if (category == "bullion") {
            updatedBullion++;
            updatedWeightBullion += weight;
          }
          if (category == "gem") {
            updatedGem++;
          }
        }
      }

      int invTotalCount = inventories.length;
      double invTotalWeight = 0, invTotalWage = 0, invTotalCost = 0;
      int invCount18 = 0,
          invCount21 = 0,
          invCount22 = 0,
          invCountBullion = 0,
          invCountGem = 0;
      double invWeight18 = 0,
          invWeight21 = 0,
          invWeight22 = 0,
          invWeightBullion = 0;
      for (var inv in inventories) {
        final payload = _map(inv['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        invTotalWeight += weight;
        invTotalWage += wage;
        invTotalCost += cost;
        final carat = payload['carat']?.toString();
        final category = inv['category']?.toString();
        if (carat == "18") {
          invCount18++;
          invWeight18 += weight;
        }
        if (carat == "21") {
          invCount21++;
          invWeight21 += weight;
        }
        if (carat == "22") {
          invCount22++;
          invWeight22 += weight;
        }
        if (category == "bullion") {
          invCountBullion++;
          invWeightBullion += weight;
        }
        if (category == "gem") {
          invCountGem++;
        }
      }

      final invIds =
          inventories.map((inv) => inv['epcHex'] ?? inv['id']).toSet();
      final missingItems = items.where((item) {
        final id = item['epcHex'] ?? item['id'];
        return !invIds.contains(id);
      }).toList();

      int missingCount = 0;
      double missingWeight = 0, missingWage = 0, missingCost = 0;
      int missing18 = 0,
          missing21 = 0,
          missing22 = 0,
          missingBullion = 0,
          missingGem = 0;
      double missingWeight18 = 0,
          missingWeight21 = 0,
          missingWeight22 = 0,
          missingWeightBullion = 0;
      for (var item in missingItems) {
        final payload = _map(item['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        final carat = payload['carat']?.toString();
        final category = item['category']?.toString();
        missingCount++;
        missingWeight += weight;
        missingWage += wage;
        missingCost += cost;
        if (carat == "18") {
          missing18++;
          missingWeight18 += weight;
        }
        if (carat == "21") {
          missing21++;
          missingWeight21 += weight;
        }
        if (carat == "22") {
          missing22++;
          missingWeight22 += weight;
        }
        if (category == "bullion") {
          missingBullion++;
          missingWeightBullion += weight;
        }
        if (category == "gem") {
          missingGem++;
        }
      }

      int salesTotalCount = sales.length;
      double salesTotalWeight = 0, salesTotalWage = 0, salesTotalCost = 0;
      int salesCount18 = 0,
          salesCount21 = 0,
          salesCount22 = 0,
          salesCountBullion = 0,
          salesCountGem = 0;
      double salesWeight18 = 0,
          salesWeight21 = 0,
          salesWeight22 = 0,
          salesWeightBullion = 0;
      for (var sale in sales) {
        final payload = _map(sale['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        salesTotalWeight += weight;
        salesTotalWage += wage;
        salesTotalCost += cost;
        final carat = payload['carat']?.toString();
        final category = sale['category']?.toString();
        if (carat == "18") {
          salesCount18++;
          salesWeight18 += weight;
        }
        if (carat == "21") {
          salesCount21++;
          salesWeight21 += weight;
        }
        if (carat == "22") {
          salesCount22++;
          salesWeight22 += weight;
        }
        if (category == "bullion") {
          salesCountBullion++;
          salesWeightBullion += weight;
        }
        if (category == "gem") {
          salesCountGem++;
        }
      }

      int branchTransfersTotalCount = branchTransfers.length;
      double branchTransfersTotalWeight = 0,
          branchTransfersTotalWage = 0,
          branchTransfersTotalCost = 0;
      int branchTransfersCount18 = 0,
          branchTransfersCount21 = 0,
          branchTransfersCount22 = 0,
          branchTransfersCountBullion = 0,
          branchTransfersCountGem = 0;
      double branchTransfersWeight18 = 0,
          branchTransfersWeight21 = 0,
          branchTransfersWeight22 = 0,
          branchTransfersWeightBullion = 0;
      for (var branchTransfer in branchTransfers) {
        final payload = _map(branchTransfer['payload']);
        final weight = _num(payload['weight']);
        final wage = _num(payload['wage']);
        final cost = _num(payload['cost']);
        branchTransfersTotalWeight += weight;
        branchTransfersTotalWage += wage;
        branchTransfersTotalCost += cost;
        final carat = payload['carat']?.toString();
        final category = branchTransfer['category']?.toString();
        if (carat == "18") {
          branchTransfersCount18++;
          branchTransfersWeight18 += weight;
        }
        if (carat == "21") {
          branchTransfersCount21++;
          branchTransfersWeight21 += weight;
        }
        if (carat == "22") {
          branchTransfersCount22++;
          branchTransfersWeight22 += weight;
        }
        if (category == "bullion") {
          branchTransfersCountBullion++;
          branchTransfersWeightBullion += weight;
        }
        if (category == "gem") {
          branchTransfersCountGem++;
        }
      }

      int scrapTransactionsTotalCount = 0;
      double scrapTransactionsTotalWeight = 0,
          scrapTransactionsTotalcash = 0,
          scrapTransactionsTotalnetwork = 0,
          scrapTransactionsTotaltotal = 0;
      int scrapTransactionsCount18 = 0,
          scrapTransactionsCount14 = 0,
          scrapTransactionsCount24 = 0,
          scrapTransactionsCount21 = 0,
          scrapTransactionsCount22 = 0;
      double scrapTransactionsWeight18 = 0,
          scrapTransactionsWeight14 = 0,
          scrapTransactionsWeight24 = 0,
          scrapTransactionsWeight21 = 0,
          scrapTransactionsWeight22 = 0;
      for (var scrapTransaction in scrapTransactions) {
        final weight = _num(scrapTransaction['weight']);
        final cash = _num(scrapTransaction['cash']);
        final network = _num(scrapTransaction['network']);
        final total = _num(scrapTransaction['total']);
        final carat = scrapTransaction['carat']?.toString();
        final type =
            scrapTransaction['type']?.toString().trim().toLowerCase() ?? '';
        if (type.isNotEmpty && (type == 'sale' || type == 'add')) {
          scrapTransactionsTotalCount += 1;
          scrapTransactionsTotalWeight += weight;
          scrapTransactionsTotalcash += cash;
          scrapTransactionsTotalnetwork += network;
          scrapTransactionsTotaltotal += total;
          if (carat == "14") {
            scrapTransactionsCount14++;
            scrapTransactionsWeight14 += weight;
          }
          if (carat == "18") {
            scrapTransactionsCount18++;
            scrapTransactionsWeight18 += weight;
          }
          if (carat == "21") {
            scrapTransactionsCount21++;
            scrapTransactionsWeight21 += weight;
          }
          if (carat == "22") {
            scrapTransactionsCount22++;
            scrapTransactionsWeight22 += weight;
          }
          if (carat == "24") {
            scrapTransactionsCount24++;
            scrapTransactionsWeight24 += weight;
          }
        }
      }

      int vouchersTotalCount = 0,
          voucherspaymentCount = 0,
          vouchersreceiptCount = 0;
      double vouchersTotalWeight = 0,
          vouchersTotalcash = 0,
          vouchersTotalnetwork = 0,
          vouchersTotaltotal = 0;
      int vouchersCount18 = 0, vouchersCount21 = 0, vouchersCount22 = 0;
      double vouchersWeight18 = 0, vouchersWeight21 = 0, vouchersWeight22 = 0;
      for (var voucher in vouchers) {
        final weight = _num(voucher['weight']);
        final cash = _num(voucher['cash']);
        final network = _num(voucher['network']);
        final total = _num(voucher['total']);
        final carat = voucher['carat']?.toString();
        final type = voucher['type']?.toString().trim().toLowerCase() ?? '';
        vouchersTotalCount += 1;
        if (type == 'payment') {
          voucherspaymentCount += 1;
          vouchersTotalWeight += weight;
          vouchersTotalcash += cash;
          vouchersTotalnetwork += network;
          vouchersTotaltotal += total;
          if (carat == "18") {
            vouchersCount18++;
            vouchersWeight18 += weight;
          }
          if (carat == "21") {
            vouchersCount21++;
            vouchersWeight21 += weight;
          }
          if (carat == "22") {
            vouchersCount22++;
            vouchersWeight22 += weight;
          }
        } else if (type == 'receipt') {
          vouchersreceiptCount += 1;
          vouchersTotalWeight -= weight;
          vouchersTotalcash -= cash;
          vouchersTotalnetwork -= network;
          vouchersTotaltotal -= total;
          if (carat == "18") {
            vouchersCount18++;
            vouchersWeight18 -= weight;
          }
          if (carat == "21") {
            vouchersCount21++;
            vouchersWeight21 -= weight;
          }
          if (carat == "22") {
            vouchersCount22++;
            vouchersWeight22 -= weight;
          }
        }
      }

      int expensesTotalCount = 0;
      double expensesTotal = 0;
      for (var expense in expenses) {
        final amount = _num(expense['amount']);
        expensesTotal += amount;
        expensesTotalCount += 1;
      }

      int managementDepositsTotalCount = 0;
      double managementDepositsTotalcash = 0,
          managementDepositsTotalnetwork = 0,
          managementDepositsTotaltotal = 0;
      for (var managementDeposit in managementDeposits) {
        managementDepositsTotalCount += 1;
        managementDepositsTotalcash += _num(managementDeposit['cash']);
        managementDepositsTotalnetwork += _num(managementDeposit['visa']);
        managementDepositsTotaltotal += _num(managementDeposit['total']);
      }

      int managementImportedTotalCount = 0;
      double managementImportedTotalcash = 0,
          managementImportedTotalnetwork = 0,
          managementImportedTotaltotal = 0;
      for (var managementImport in managementImported) {
        managementImportedTotalCount += 1;
        managementImportedTotalcash += _num(managementImport['cash']);
        managementImportedTotalnetwork += _num(managementImport['visa']);
        managementImportedTotaltotal += _num(managementImport['total']);
      }

      final Map<String, Map<String, double>> sellersTotals = {};
      for (var sale in sales) {
        final payment = _map(sale['payment']);
        final soldBy = payment['soldBy']?.toString() ?? 'غير معروف';
        final total = _num(payment['total']);
        final cash = _num(payment['cash']);
        final visa = _num(payment['visa']);
        sellersTotals.putIfAbsent(
            soldBy, () => {'total': 0, 'cash': 0, 'visa': 0});
        sellersTotals[soldBy]!['total'] =
            sellersTotals[soldBy]!['total']! + total;
        sellersTotals[soldBy]!['cash'] = sellersTotals[soldBy]!['cash']! + cash;
        sellersTotals[soldBy]!['visa'] = sellersTotals[soldBy]!['visa']! + visa;
      }

      final image = pw.MemoryImage(
        (await rootBundle.load('assets/gold.png')).buffer.asUint8List(),
      );

      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
        build: (context) {
          final pageWidth = PdfPageFormat.a4.width;
          final pageHeight = PdfPageFormat.a4.height;
          return pw.Stack(children: [
            pw.Container(
              width: pageWidth,
              height: pageHeight,
              decoration: pw.BoxDecoration(
                color: PdfColors.white,
                border: pw.Border.all(color: PdfColors.amber600, width: 3),
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.all(40),
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.start,
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Image(image, width: 60, height: 60),
                  pw.SizedBox(height: 10),
                  pw.Text("تقارير الإجماليات",
                      style: pw.TextStyle(
                          fontSize: 26,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.black),
                      textAlign: pw.TextAlign.center),
                  pw.SizedBox(height: 6),
                  pw.Container(
                      height: 2,
                      width: pageWidth * 0.4,
                      color: PdfColors.amber600),
                  pw.SizedBox(height: 20),
                  pw.Text(
                    "الفترة من ${DateFormat('yyyy/MM/dd').format(start)} "
                    "إلى ${DateFormat('yyyy/MM/dd').format(end)}",
                    style: pw.TextStyle(fontSize: 16, color: PdfColors.black),
                    textAlign: pw.TextAlign.center,
                  ),
                ],
              ),
            ),
          ]);
        },
      ));

      pw.MultiPage _totalPage(String title, pw.Widget totals) => pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            textDirection: pw.TextDirection.rtl,
            theme:
                pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
            build: (context) => [
              pw.Text(title,
                  style: pw.TextStyle(
                      fontSize: 16, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              totals,
            ],
          );

      if (allowed.contains(ReportSection.openingBalance)) {
        pdf.addPage(_totalPage(
            "إجماليات الرصيد الافتتاحي",
            _buildTotals(
                openingCount,
                opening18,
                opening21,
                opening22,
                openingBullion,
                openingGem,
                openingWeight,
                openingWage,
                openingCost,
                openingWeight18,
                openingWeight21,
                openingWeight22,
                openingWeightBullion)));
      }
      if (allowed.contains(ReportSection.entry)) {
        pdf.addPage(_totalPage(
            "إجماليات الإدخال",
            _buildTotals(
                totalCount,
                count18,
                count21,
                count22,
                countBullion,
                countGem,
                totalWeight,
                totalWage,
                totalCost,
                weight18,
                weight21,
                weight22,
                weightBullion)));
      }
      if (allowed.contains(ReportSection.missing)) {
        pdf.addPage(_totalPage(
            "إجماليات المفقود",
            _buildTotals(
                missingCount,
                missing18,
                missing21,
                missing22,
                missingBullion,
                missingGem,
                missingWeight,
                missingWage,
                missingCost,
                missingWeight18,
                missingWeight21,
                missingWeight22,
                missingWeightBullion)));
      }
      if (allowed.contains(ReportSection.inventory)) {
        pdf.addPage(_totalPage(
            "إجماليات الجرد",
            _buildTotals(
                invTotalCount,
                invCount18,
                invCount21,
                invCount22,
                invCountBullion,
                invCountGem,
                invTotalWeight,
                invTotalWage,
                invTotalCost,
                invWeight18,
                invWeight21,
                invWeight22,
                invWeightBullion)));
      }
      if (allowed.contains(ReportSection.updates)) {
        pdf.addPage(_totalPage(
            "إجماليات التعديلات",
            _buildTotals(
                updatedCount,
                updated18,
                updated21,
                updated22,
                updatedBullion,
                updatedGem,
                updatedWeight,
                updatedWage,
                updatedCost,
                updatedWeight18,
                updatedWeight21,
                updatedWeight22,
                updatedWeightBullion)));
      }
      if (allowed.contains(ReportSection.sales)) {
        pdf.addPage(_totalPage(
            "إجماليات المبيعات",
            _buildTotals(
                salesTotalCount,
                salesCount18,
                salesCount21,
                salesCount22,
                salesCountBullion,
                salesCountGem,
                salesTotalWeight,
                salesTotalWage,
                salesTotalCost,
                salesWeight18,
                salesWeight21,
                salesWeight22,
                salesWeightBullion)));
      }
      if (allowed.contains(ReportSection.sellersTotals)) {
        pdf.addPage(pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          textDirection: pw.TextDirection.rtl,
          theme: pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
          build: (context) => [
            pw.Text("إجماليات البائعين",
                style:
                    pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: const {
                0: pw.FlexColumnWidth(3),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(2),
                3: pw.FlexColumnWidth(2),
              },
              children: [
                pw.TableRow(
                    decoration:
                        const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      _cell("البائع", bold: true),
                      _cell("الإجمالي", bold: true),
                      _cell("كاش", bold: true),
                      _cell("شبكة", bold: true)
                    ]),
                ...sellersTotals.entries.map((e) => pw.TableRow(children: [
                      _cell(e.key),
                      _cell((e.value['total'] ?? 0).toStringAsFixed(2)),
                      _cell((e.value['cash'] ?? 0).toStringAsFixed(2)),
                      _cell((e.value['visa'] ?? 0).toStringAsFixed(2)),
                    ])),
              ],
            ),
          ],
        ));
      }
      if (allowed.contains(ReportSection.transfers)) {
        pdf.addPage(_totalPage(
            "إجماليات التحويلات",
            _buildTotals(
                branchTransfersTotalCount,
                branchTransfersCount18,
                branchTransfersCount21,
                branchTransfersCount22,
                branchTransfersCountBullion,
                branchTransfersCountGem,
                branchTransfersTotalWeight,
                branchTransfersTotalWage,
                branchTransfersTotalCost,
                branchTransfersWeight18,
                branchTransfersWeight21,
                branchTransfersWeight22,
                branchTransfersWeightBullion)));
      }
      if (allowed.contains(ReportSection.scrap)) {
        pdf.addPage(_totalPage(
          "إجماليات الكسر",
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Bullet(
                text: "إجمالي عدد الشرائح: $scrapTransactionsTotalCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد شرائح عيار 14 : $scrapTransactionsCount14 ( وزن: ${scrapTransactionsWeight14.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد شرائح عيار 18 : $scrapTransactionsCount18 ( وزن: ${scrapTransactionsWeight18.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد شرائح عيار 21 : $scrapTransactionsCount21 ( وزن: ${scrapTransactionsWeight21.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد شرائح عيار 22 : $scrapTransactionsCount22 ( وزن: ${scrapTransactionsWeight22.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد شرائح عيار 24 : $scrapTransactionsCount24 ( وزن: ${scrapTransactionsWeight24.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الوزن الكلي : ${scrapTransactionsTotalWeight.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الشبكة الكلي : ${scrapTransactionsTotalnetwork.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الكاش الكلي : ${scrapTransactionsTotalcash.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي السعر الكلي : ${scrapTransactionsTotaltotal.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
          ]),
        ));
      }
      if (allowed.contains(ReportSection.vouchers)) {
        pdf.addPage(_totalPage(
          "إجماليات السندات",
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Bullet(
                text: "إجمالي عدد السندات: $vouchersTotalCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text: "إجمالي عدد سندات الصرف: $voucherspaymentCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text: "إجمالي عدد سندات القبض: $vouchersreceiptCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد سندات عيار 18 : $vouchersCount18 ( وزن: ${vouchersWeight18.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد سندات عيار 21 : $vouchersCount21 ( وزن: ${vouchersWeight21.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "عدد سندات عيار 22 : $vouchersCount22 ( وزن: ${vouchersWeight22.toStringAsFixed(2)} )",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الوزن الكلي : ${vouchersTotalWeight.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الشبكة الكلي : ${vouchersTotalnetwork.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الكاش الكلي : ${vouchersTotalcash.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي السعر الكلي : ${vouchersTotaltotal.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
          ]),
        ));
      }
      if (allowed.contains(ReportSection.expenses)) {
        pdf.addPage(_totalPage(
          "إجماليات المصروفات",
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Bullet(
                text: "إجمالي عدد المصروفات: $expensesTotalCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي قيمة المصروفات: ${expensesTotal.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
          ]),
        ));
      }
      if (allowed.contains(ReportSection.deposits)) {
        pdf.addPage(_totalPage(
          "إجماليات التوريد للادارة",
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Bullet(
                text: "إجمالي عدد التوريدات: $managementDepositsTotalCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الشبكة الكلي : ${managementDepositsTotalnetwork.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الكاش الكلي : ${managementDepositsTotalcash.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي السعر الكلي : ${managementDepositsTotaltotal.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
          ]),
        ));
      }
      if (allowed.contains(ReportSection.imports)) {
        pdf.addPage(_totalPage(
          "إجماليات الاستيرادات من الادارة",
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.end, children: [
            pw.Bullet(
                text: "إجمالي عدد التوريدات: $managementImportedTotalCount",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الشبكة الكلي : ${managementImportedTotalnetwork.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي الكاش الكلي : ${managementImportedTotalcash.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
            pw.Bullet(
                text:
                    "إجمالي السعر الكلي : ${managementImportedTotaltotal.toStringAsFixed(2)}",
                style: pw.TextStyle(fontSize: 10)),
          ]),
        ));
      }

      // ============================================================
      // قسم الأصناف في تقرير الإجماليات (Total)
      // ============================================================
      // ============================================================
      // قسم الأصناف (ذهب + أحجار + سبائك) — نسخة تدعم الانقسام
      // ============================================================
      if (allowed.contains(ReportSection.items)) {
        try {
          final categorized = await _getItemsByCategory();
          final gold = categorized['gold']!;
          final gem = categorized['gem']!;
          final bullion = categorized['bullion']!;
          final grandTotal = gold.length + gem.length + bullion.length;

          Map<String, dynamic> computeTotals(List<Map<String, dynamic>> list) {
            int c18 = 0, c21 = 0, c22 = 0, cBull = 0, cGem = 0;
            double w18 = 0, w21 = 0, w22 = 0, wBull = 0;
            double totalW = 0, totalG = 0, totalC = 0;
            for (final it in list) {
              final p = _map(it['payload']);
              final w = _num(p['weight']);
              final g = _num(p['wage']);
              final c = _num(p['cost']);
              totalW += w;
              totalG += g;
              totalC += c;
              final cr = p['carat']?.toString();
              final ct = it['category']?.toString();
              if (cr == '18') {
                c18++;
                w18 += w;
              } else if (cr == '21') {
                c21++;
                w21 += w;
              } else if (cr == '22') {
                c22++;
                w22 += w;
              }
              if (ct == 'bullion') {
                cBull++;
                wBull += w;
              }
              if (ct == 'gem') cGem++;
            }
            return {
              'count': list.length,
              'c18': c18,
              'c21': c21,
              'c22': c22,
              'cBull': cBull,
              'cGem': cGem,
              'w18': w18,
              'w21': w21,
              'w22': w22,
              'wBull': wBull,
              'totalW': totalW,
              'totalG': totalG,
              'totalC': totalC,
            };
          }

          final goldT = computeTotals(gold);
          final gemT = computeTotals(gem);
          final bullT = computeTotals(bullion);

          // 🔑 helper: يرجّع List<pw.Widget> عشان نـ flatten كل حاجة
          List<pw.Widget> categoryWidgets(String title,
              List<Map<String, dynamic>> list, Map<String, dynamic> t) {
            final widgets = <pw.Widget>[];

            // عنوان القسم
            widgets.add(pw.Container(
              width: double.infinity,
              padding:
                  const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: pw.BoxDecoration(
                color: PdfColors.amber100,
                borderRadius: pw.BorderRadius.circular(4),
              ),
              child: pw.Text("$title  (${list.length} قطعة)",
                  style: pw.TextStyle(
                      fontSize: 12, fontWeight: pw.FontWeight.bold)),
            ));
            widgets.add(pw.SizedBox(height: 6));

            // الجدول (مباشرة في multi-page build عشان يقدر ينقسم)
            if (list.isEmpty) {
              widgets.add(pw.Padding(
                padding: const pw.EdgeInsets.all(8),
                child: pw.Text("لا توجد أصناف في هذا القسم",
                    style: const pw.TextStyle(
                        fontSize: 10, color: PdfColors.grey700)),
              ));
            } else {
              widgets.add(_buildItemTableOnly(
                items: list,
                dateField: 'date',
              ));
            }

            // الإجماليات
            widgets.add(pw.SizedBox(height: 10));
            widgets.add(pw.Text("إجماليات $title",
                style: pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold)));
            widgets.add(_buildTotals(
              _int(t['count']),
              _int(t['c18']),
              _int(t['c21']),
              _int(t['c22']),
              _int(t['cBull']),
              _int(t['cGem']),
              _num(t['totalW']),
              _num(t['totalG']),
              _num(t['totalC']),
              _num(t['w18']),
              _num(t['w21']),
              _num(t['w22']),
              _num(t['wBull']),
            ));
            widgets.add(pw.SizedBox(height: 16));

            return widgets;
          }

          pdf.addPage(pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            textDirection: pw.TextDirection.rtl,
            theme:
                pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
            build: (context) => [
              pw.Text("جدول الأصناف الموجودة",
                  style: pw.TextStyle(
                      fontSize: 18, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 6),
              pw.Text(
                  "حالة حالية (غير مفلترة بالتاريخ) — إجمالي $grandTotal قطعة",
                  style: const pw.TextStyle(
                      fontSize: 10, color: PdfColors.grey700)),
              pw.SizedBox(height: 12),
              ...categoryWidgets("ذهب", gold, goldT),
              ...categoryWidgets("أحجار", gem, gemT),
              ...categoryWidgets("سبائك", bullion, bullT),
            ],
          ));
        } catch (e, st) {
          _logError("Items by Category Page", e, st);
        }
      }

      if (allowed.contains(ReportSection.safeTotals)) {
        try {
          final safeResults = await Future.wait<QuerySnapshot>([
            FS.salesCol().get(),
            FS.scrapCol().where("type", isEqualTo: "sale").get(),
            FS.scrapCol().where("type", isEqualTo: "add").get(),
            FS.vouchersCol().where("type", isEqualTo: "payment").get(),
            FS.expensesCol().get(),
            FS.depositsCol().get(),
            FS.ImportedCol().get(),
          ]);
          double sum = 0.0, cash = 0.0, visa = 0.0;
          for (var d in safeResults[0].docs) {
            final data = d.data() as Map<String, dynamic>;
            final p = _map(data['payment']);
            sum += _num(p['total']);
            cash += _num(p['cash']);
            visa += _num(p['visa']);
          }
          for (var d in safeResults[1].docs) {
            final data = d.data() as Map<String, dynamic>;
            sum += _num(data['total']);
            cash += _num(data['cash']);
            visa += _num(data['network']);
          }
          for (var d in safeResults[2].docs) {
            final data = d.data() as Map<String, dynamic>;
            sum -= _num(data['total']);
            cash -= _num(data['cash']);
            visa -= _num(data['network']);
          }
          for (var d in safeResults[3].docs) {
            final data = d.data() as Map<String, dynamic>;
            sum -= _num(data['total']);
            cash -= _num(data['cash']);
            visa -= _num(data['network']);
          }
          for (var d in safeResults[4].docs) {
            final data = d.data() as Map<String, dynamic>;
            final amount = _num(data['amount']);
            sum -= amount;
            cash -= amount;
          }
          for (var d in safeResults[5].docs) {
            final data = d.data() as Map<String, dynamic>;
            final c = _num(data['cash']);
            final v = _num(data['visa']);
            sum -= c + v;
            cash -= c;
            visa -= v;
          }
          for (var d in safeResults[6].docs) {
            final data = d.data() as Map<String, dynamic>;
            final c = _num(data['cash']);
            final v = _num(data['visa']);
            sum += c + v;
            cash += c;
            visa += v;
          }
          pdf.addPage(pw.MultiPage(
            pageFormat: PdfPageFormat.a4,
            textDirection: pw.TextDirection.rtl,
            theme:
                pw.ThemeData.withFont(base: arabicFont, bold: arabicFontBold),
            build: (context) => [
              pw.SizedBox(height: 15),
              pw.Text("إجماليات الصندوق",
                  style: pw.TextStyle(
                      fontSize: 30, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 8),
              pw.Table(
                border:
                    pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                columnWidths: const {
                  0: pw.FlexColumnWidth(3),
                  1: pw.FlexColumnWidth(2)
                },
                children: [
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text("إجمالي الكاش",
                            style: pw.TextStyle(
                                fontSize: 20, fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(cash.toStringAsFixed(2),
                            style: const pw.TextStyle(fontSize: 20),
                            textAlign: pw.TextAlign.center)),
                  ]),
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text("إجمالي الشبكة",
                            style: pw.TextStyle(
                                fontSize: 20, fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(visa.toStringAsFixed(2),
                            style: const pw.TextStyle(fontSize: 20),
                            textAlign: pw.TextAlign.center)),
                  ]),
                  pw.TableRow(children: [
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text("الإجمالي الكلي",
                            style: pw.TextStyle(
                                fontSize: 20, fontWeight: pw.FontWeight.bold))),
                    pw.Padding(
                        padding: const pw.EdgeInsets.all(4),
                        child: pw.Text(sum.toStringAsFixed(2),
                            style: const pw.TextStyle(fontSize: 20),
                            textAlign: pw.TextAlign.center)),
                  ]),
                ],
              ),
            ],
          ));
        } catch (e, st) {
          _logError("Safe Totals Page (Total)", e, st);
        }
      }

      if (allowed.contains(ReportSection.generalBalance)) {
        try {
          final gb = await _getGeneralBalanceSnapshot();
          pdf.addPage(_buildGeneralBalancePage(gb, arabicFont, arabicFontBold));
        } catch (e, st) {
          _logError("General Balance Page (Total)", e, st);
        }
      }

      return pdf.save();
    } catch (e, st) {
      _logError("generatePdfTotal (Outer)", e, st);
      rethrow;
    }
  }
}
