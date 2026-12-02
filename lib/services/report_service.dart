import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/report.dart';

class ReportService {
  static final _db = Supabase.instance.client;

  /// Dinaikkan setiap data berubah agar Beranda & Daftar ikut refresh.
  static final ValueNotifier<int> changes = ValueNotifier(0);

  // READ
  static Future<List<Report>> fetchAll() async {
    final data = await _db
        .from('reports')
        .select()
        .order('created_at', ascending: false);
    return (data as List)
        .map((e) => Report.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  // CREATE
  static Future<void> insert(Report r) async {
    await _db.from('reports').insert(r.toMap());
    changes.value++;
  }

  // UPDATE
  static Future<void> update(Report r) async {
    await _db.from('reports').update(r.toMap()).eq('id', r.id!);
    changes.value++;
  }

  // DELETE
  static Future<void> delete(String id) async {
    await _db.from('reports').delete().eq('id', id);
    changes.value++;
  }
}
