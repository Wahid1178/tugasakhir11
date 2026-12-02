import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/report.dart';
import '../services/report_service.dart';

const kCategories = [
  'Jalan berlubang',
  'Lampu jalan mati',
  'Trotoar rusak',
  'Saluran air tersumbat',
  'Lainnya',
];
const kStatuses = ['Menunggu', 'Diproses', 'Selesai'];

/// Satu form dipakai untuk CREATE (report == null) dan UPDATE (report != null).
class ReportFormScreen extends StatefulWidget {
  final Report? report;
  const ReportFormScreen({super.key, this.report});
  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.report?.title);
  late final _location = TextEditingController(text: widget.report?.location);
  late final _desc = TextEditingController(text: widget.report?.description);
  late String _category = widget.report?.category ?? kCategories.first;
  late String _status = widget.report?.status ?? kStatuses.first;
  late DateTime _date = widget.report?.date ?? DateTime.now();
  bool _loading = false;

  bool get _isEdit => widget.report != null;

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final r = Report(
      id: widget.report?.id,
      title: _title.text.trim(),
      category: _category,
      location: _location.text.trim(),
      description: _desc.text.trim(),
      date: _date,
      status: _status,
    );
    try {
      _isEdit ? await ReportService.update(r) : await ReportService.insert(r);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEdit
            ? 'Laporan berhasil diperbarui'
            : 'Laporan berhasil ditambahkan'),
        backgroundColor: Colors.green,
      ));
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Gagal menyimpan: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Laporan' : 'Tambah Laporan')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _form,
          child: Column(children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul laporan'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: const InputDecoration(labelText: 'Kategori'),
              items: kCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(
                  labelText: 'Lokasi', prefixIcon: Icon(Icons.place)),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Lokasi wajib diisi' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _desc,
              maxLines: 4,
              decoration: const InputDecoration(
                  labelText: 'Deskripsi', alignLabelWithHint: true),
              validator: (v) => (v == null || v.trim().length < 10)
                  ? 'Deskripsi minimal 10 karakter'
                  : null,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                    labelText: 'Tanggal',
                    suffixIcon: Icon(Icons.calendar_today)),
                child: Text(DateFormat('dd MMMM yyyy').format(_date)),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status laporan'),
              items: kStatuses
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Kirim Laporan'),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
