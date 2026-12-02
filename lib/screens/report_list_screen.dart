import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import 'report_form_screen.dart';

Color statusColor(String s) => switch (s) {
      'Selesai' => Colors.green,
      'Diproses' => Colors.orange,
      _ => Colors.red,
    };

class ReportListScreen extends StatefulWidget {
  const ReportListScreen({super.key});
  @override
  State<ReportListScreen> createState() => _ReportListScreenState();
}

class _ReportListScreenState extends State<ReportListScreen> {
  List<Report> _all = [];
  bool _loading = true;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
    ReportService.changes.addListener(_load);
  }

  @override
  void dispose() {
    ReportService.changes.removeListener(_load);
    super.dispose();
  }

  // READ
  Future<void> _load() async {
    try {
      final d = await ReportService.fetchAll();
      if (mounted) setState(() => _all = d);
    } catch (e) {
      _snack('Gagal memuat data: $e', error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _snack(String m, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(m), backgroundColor: error ? Colors.red : Colors.green));
  }

  // DELETE dengan konfirmasi AlertDialog
  Future<void> _confirmDelete(Report r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus laporan?'),
        content: Text('Laporan "${r.title}" akan dihapus permanen.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ReportService.delete(r.id!);
      _snack('Laporan berhasil dihapus');
    } catch (e) {
      _snack('Gagal menghapus: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _all
        .where((r) =>
            r.title.toLowerCase().contains(_query.toLowerCase()) ||
            r.category.toLowerCase().contains(_query.toLowerCase()))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Laporan')),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Lapor'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const ReportFormScreen())),
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                hintText: 'Cari judul / kategori',
                prefixIcon: Icon(Icons.search)),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : list.isEmpty
                  ? const Center(child: Text('Belum ada laporan'))
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: list.length,
                        itemBuilder: (_, i) {
                          final r = list[i];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            child: ListTile(
                              title: Text(r.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold)),
                              subtitle: Text(
                                  '${r.category} • ${r.location}\n'
                                  '${DateFormat('dd MMM yyyy').format(r.date)} • ${r.status}'),
                              isThreeLine: true,
                              leading: CircleAvatar(
                                  backgroundColor: statusColor(r.status),
                                  child: const Icon(Icons.report,
                                      color: Colors.white)),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                ReportFormScreen(report: r))),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete,
                                        color: Colors.red),
                                    onPressed: () => _confirmDelete(r),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ]),
    );
  }
}
