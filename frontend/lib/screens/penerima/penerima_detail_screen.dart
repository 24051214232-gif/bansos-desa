import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import 'penerima_labels.dart';

/// Ubah status/catatan penerima atau hapus penerima (admin).
class PenerimaDetailScreen extends StatefulWidget {
  final Map<String, dynamic> penerima;

  const PenerimaDetailScreen({super.key, required this.penerima});

  @override
  State<PenerimaDetailScreen> createState() => _PenerimaDetailScreenState();
}

class _PenerimaDetailScreenState extends State<PenerimaDetailScreen> {
  final _api = ApiClient.instance;
  final _catatan = TextEditingController();

  late String _status = str(widget.penerima['status'], 'aktif');
  bool _saving = false;

  int get _id => (widget.penerima['id'] as num).toInt();

  @override
  void initState() {
    super.initState();
    _catatan.text = str(widget.penerima['catatan'], '');
  }

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _api.put('/penerima/$_id', {
        'status': _status,
        'catatan': _catatan.text.trim(),
      });
      if (!mounted) return;
      showSnack(context, 'Data penerima diperbarui');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final ok = await showConfirm(
      context,
      title: 'Hapus penerima?',
      message: 'Penerima akan dihapus dari program ini.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await _api.delete('/penerima/$_id');
      if (!mounted) return;
      showSnack(context, 'Penerima dihapus');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: const TextStyle(color: Colors.white70)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warga = (widget.penerima['warga'] as Map?) ?? const {};
    final program = (widget.penerima['program'] as Map?) ?? const {};

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Penerima'),
        actions: [
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Nama', str(warga['nama'])),
                  _row('NIK', str(warga['nik'])),
                  _row('Alamat',
                      '${str(warga['alamat'])}, RT ${str(warga['rt'])}/RW ${str(warga['rw'])}'),
                  const Divider(),
                  _row('Program', str(program['nama'])),
                  _row('Nilai', formatRupiah(program['nilai_bantuan'])),
                  _row('Terdaftar', formatTanggal(widget.penerima['created_at'])),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _status,
            decoration: const InputDecoration(
              labelText: 'Status penerima',
            ),
            items: penerimaStatusLabel.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                .toList(),
            onChanged: (v) => setState(() => _status = v ?? 'aktif'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _catatan,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: _saving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan Perubahan'),
            ),
          ),
        ],
      ),
    );
  }
}
