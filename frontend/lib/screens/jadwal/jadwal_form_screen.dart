import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import 'jadwal_labels.dart';

/// Formulir tambah/ubah jadwal distribusi (admin).
class JadwalFormScreen extends StatefulWidget {
  final Map<String, dynamic>? jadwal;

  const JadwalFormScreen({super.key, this.jadwal});

  @override
  State<JadwalFormScreen> createState() => _JadwalFormScreenState();
}

class _JadwalFormScreenState extends State<JadwalFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiClient.instance;

  final _lokasi = TextEditingController();
  final _keterangan = TextEditingController();

  List<Map<String, dynamic>> _programs = [];
  int? _programId;
  String? _tanggal;
  String? _jamMulai;
  String? _jamSelesai;
  String _status = 'terjadwal';

  bool _loadingPrograms = true;
  bool _saving = false;

  bool get _isEdit => widget.jadwal != null;

  @override
  void initState() {
    super.initState();
    final j = widget.jadwal;
    if (j != null) {
      _programId = (j['program_id'] as num?)?.toInt();
      _tanggal = _dateOnly(j['tanggal']);
      _jamMulai = _timeOnly(j['jam_mulai']);
      _jamSelesai = _timeOnly(j['jam_selesai']);
      _lokasi.text = str(j['lokasi'], '');
      _keterangan.text = str(j['keterangan'], '');
      _status = str(j['status'], 'terjadwal');
    }
    _loadPrograms();
  }

  @override
  void dispose() {
    _lokasi.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  String? _dateOnly(dynamic v) {
    final s = v?.toString();
    return (s == null || s.length < 10) ? null : s.substring(0, 10);
  }

  String? _timeOnly(dynamic v) {
    final s = v?.toString();
    return (s == null || s.length < 5) ? null : s.substring(0, 5);
  }

  Future<void> _loadPrograms() async {
    try {
      final res = await _api.get('/program-bantuan-opsi');
      _programs = (res['data'] as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loadingPrograms = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null || _jamMulai == null) {
      showSnack(context, 'Tanggal dan jam mulai wajib diisi');
      return;
    }

    final body = {
      'program_id': _programId,
      'tanggal': _tanggal,
      'jam_mulai': _jamMulai,
      'jam_selesai': _jamSelesai,
      'lokasi': _lokasi.text.trim(),
      'keterangan': _keterangan.text.trim(),
      'status': _status,
    };

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await _api.put('/jadwal/${widget.jadwal!['id']}', body);
      } else {
        await _api.post('/jadwal', body);
      }
      if (!mounted) return;
      showSnack(context, 'Jadwal berhasil disimpan');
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
      title: 'Hapus jadwal?',
      message: 'Jadwal distribusi ini akan dihapus permanen.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await _api.delete('/jadwal/${widget.jadwal!['id']}');
      if (!mounted) return;
      showSnack(context, 'Jadwal dihapus');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Jadwal' : 'Tambah Jadwal'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: _loadingPrograms
          ? const LoadingView()
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<int>(
                        value: _programs.any((p) => p['id'] == _programId)
                            ? _programId
                            : null,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Program bantuan',
                        ),
                        items: _programs
                            .map((p) => DropdownMenuItem<int>(
                                  value: (p['id'] as num).toInt(),
                                  child: Text(str(p['nama']),
                                      overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) => setState(() => _programId = v),
                        validator: (v) =>
                            v == null ? 'Pilih program bantuan' : null,
                      ),
                      const SizedBox(height: 16),
                      DateField(
                        label: 'Tanggal distribusi',
                        value: _tanggal,
                        onPicked: (v) => setState(() => _tanggal = v),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TimeField(
                              label: 'Jam mulai',
                              value: _jamMulai,
                              onPicked: (v) => setState(() => _jamMulai = v),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TimeField(
                              label: 'Jam selesai',
                              value: _jamSelesai,
                              onPicked: (v) => setState(() => _jamSelesai = v),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _lokasi,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi pengambilan',
                          hintText: 'Contoh: Balai Desa',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Lokasi wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _keterangan,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan (opsional)',
                          hintText: 'Contoh: Bawa KTP asli saat mengambil',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _status,
                        decoration: const InputDecoration(
                          labelText: 'Status jadwal',
                        ),
                        items: jadwalStatusLabel.entries
                            .map((e) => DropdownMenuItem(
                                value: e.key, child: Text(e.value)))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _status = v ?? 'terjadwal'),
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
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2),
                                )
                              : const Text('Simpan'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
