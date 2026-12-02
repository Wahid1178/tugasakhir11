import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import 'report_list_screen.dart' show statusColor;

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Report> _data = [];
  bool _loading = true;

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

  Future<void> _load() async {
    try {
      final d = await ReportService.fetchAll();
      if (mounted) setState(() => _data = d);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  int _count(String s) => _data.where((r) => r.status == s).length;

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final name = user?.userMetadata?['name'] ?? user?.email ?? 'Warga';
    return Scaffold(
      appBar: AppBar(title: const Text('SmartReport')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Halo, $name',
                      style: Theme.of(context).textTheme.titleLarge),
                  const Text('Ringkasan laporan fasilitas publik Anda'),
                  const SizedBox(height: 16),
                  Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(children: [
                        const Icon(Icons.assignment, size: 40),
                        const SizedBox(width: 16),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${_data.length}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                              const Text('Total laporan'),
                            ]),
                      ]),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    for (final s in ['Menunggu', 'Diproses', 'Selesai'])
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Column(children: [
                              Text('${_count(s)}',
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: statusColor(s))),
                              Text(s),
                            ]),
                          ),
                        ),
                      ),
                  ]),
                  const SizedBox(height: 16),
                  Text('Laporan terbaru',
                      style: Theme.of(context).textTheme.titleMedium),
                  if (_data.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: Text('Belum ada laporan')),
                    ),
                  for (final r in _data.take(3))
                    Card(
                      child: ListTile(
                        title: Text(r.title),
                        subtitle: Text('${r.category} • ${r.location}'),
                        trailing: Text(r.status,
                            style: TextStyle(color: statusColor(r.status))),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
