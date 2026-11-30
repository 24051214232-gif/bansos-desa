import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import 'program_labels.dart';

/// Formulir tambah/ubah program bantuan (admin).
class ProgramFormScreen extends StatefulWidget {
  final Map<String, dynamic>? program;

  const ProgramFormScreen({super.key, this.program});

  @override
  State<ProgramFormScreen> createState() => _ProgramFormScreenState();
}

class _ProgramFormScreenState extends State<ProgramFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiClient.instance;

  final _nama = TextEditingController();
  final _deskripsi = TextEditingController();
  final _persyaratan = TextEditingController();
  final _kuota = TextEditingController();
  final _nilai = TextEditingController();

  String _jenis = 'tunai';
  String _status = 'dibuka';
  String? _mulai;
  String? _selesai;
  bool _saving = false;

  bool get _isEdit => widget.program != null;

  @override
  void initState() {
    super.initState();
    final p = widget.program;
    if (p != null) {
      _nama.text = str(p['nama'], '');
      _deskripsi.text = str(p['deskripsi'], '');
      _persyaratan.text = str(p['persyaratan'], '');
      _kuota.text = str(p['kuota'], '');
      _nilai.text = str(p['nilai_bantuan'], '');
      _jenis = str(p['jenis'], 'tunai');
      _status = str(p['status'], 'dibuka');
      _mulai = _dateOnly(p['periode_mulai']);
      _selesai = _dateOnly(p['periode_selesai']);
    }
  }

  String? _dateOnly(dynamic v) {
    final s = v?.toString();
    return (s == null || s.length < 10) ? null : s.substring(0, 10);
  }

  @override
  void dispose() {
    _nama.dispose();
    _deskripsi.dispose();
    _persyaratan.dispose();
    _kuota.dispose();
    _nilai.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mulai == null || _selesai == null) {
      showSnack(context, 'Periode mulai dan selesai wajib diisi');
      return;
    }

    final body = {
      'nama': _nama.text.trim(),
      'jenis': _jenis,
      'deskripsi': _deskripsi.text.trim(),
      'persyaratan': _persyaratan.text.trim(),
      'kuota': int.tryParse(_kuota.text.trim()) ?? 0,
      'nilai_bantuan': int.tryParse(_nilai.text.trim()) ?? 0,
      'periode_mulai': _mulai,
      'periode_selesai': _selesai,
      'status': _status,
    };

    setState(() => _saving = true);
    try {
      if (_isEdit) {
        await _api.put('/program-bantuan/${widget.program!['id']}', body);
      } else {
        await _api.post('/program-bantuan', body);
      }
      if (!mounted) return;
      showSnack(context, 'Program berhasil disimpan');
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
      title: 'Hapus program?',
      message: 'Program "${_nama.text}" akan dihapus permanen.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await _api.delete('/program-bantuan/${widget.program!['id']}');
      if (!mounted) return;
      showSnack(context, 'Program dihapus');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  String? _requiredNumber(String? v, String label) {
    final n = int.tryParse(v?.trim() ?? '');
    return n == null ? '$label harus berupa angka' : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Program' : 'Tambah Program'),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nama,
                  decoration: const InputDecoration(
                    labelText: 'Nama program',
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama program wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _jenis,
                  decoration: const InputDecoration(
                    labelText: 'Jenis bantuan',
                  ),
                  items: jenisBantuanLabel.entries
                      .map((e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _jenis = v ?? 'tunai'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _deskripsi,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi (opsional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _persyaratan,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Persyaratan (opsional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _kuota,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Kuota penerima',
                        ),
                        validator: (v) {
                          final err = _requiredNumber(v, 'Kuota');
                          if (err != null) return err;
                          return int.parse(v!.trim()) < 1
                              ? 'Minimal 1'
                              : null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _nilai,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Nilai bantuan (Rp)',
                        ),
                        validator: (v) => _requiredNumber(v, 'Nilai'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DateField(
                  label: 'Periode mulai',
                  value: _mulai,
                  onPicked: (v) => setState(() => _mulai = v),
                ),
                const SizedBox(height: 16),
                DateField(
                  label: 'Periode selesai',
                  value: _selesai,
                  onPicked: (v) => setState(() => _selesai = v),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _status,
                  decoration: const InputDecoration(
                    labelText: 'Status program',
                  ),
                  items: programStatusLabel.entries
                      .map((e) =>
                          DropdownMenuItem(value: e.key, child: Text(e.value)))
                      .toList(),
                  onChanged: (v) => setState(() => _status = v ?? 'dibuka'),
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
