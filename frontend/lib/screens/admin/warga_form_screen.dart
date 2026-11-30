import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';

/// Formulir data warga.
///
/// - Admin tambah   : `WargaFormScreen()`
/// - Admin ubah     : `WargaFormScreen(warga: data)`
/// - Warga data diri: `WargaFormScreen(selfProfile: true)`
class WargaFormScreen extends StatefulWidget {
  final Map<String, dynamic>? warga;
  final bool selfProfile;

  const WargaFormScreen({super.key, this.warga, this.selfProfile = false});

  @override
  State<WargaFormScreen> createState() => _WargaFormScreenState();
}

class _WargaFormScreenState extends State<WargaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _api = ApiClient.instance;

  final _nik = TextEditingController();
  final _noKk = TextEditingController();
  final _nama = TextEditingController();
  final _alamat = TextEditingController();
  final _rt = TextEditingController();
  final _rw = TextEditingController();
  final _pekerjaan = TextEditingController();
  final _penghasilan = TextEditingController();
  final _tanggungan = TextEditingController();
  final _noHp = TextEditingController();

  String _jenisKelamin = 'L';
  String _statusEkonomi = 'rentan';
  String? _tanggalLahir;

  bool _loading = false;
  bool _saving = false;

  bool get _isEdit => widget.warga != null;

  String get _title {
    if (widget.selfProfile) return 'Data Diri';
    return _isEdit ? 'Ubah Data Warga' : 'Tambah Warga';
  }

  @override
  void initState() {
    super.initState();
    if (widget.warga != null) _fill(widget.warga!);
    if (widget.selfProfile) _loadProfile();
  }

  @override
  void dispose() {
    for (final c in [
      _nik,
      _noKk,
      _nama,
      _alamat,
      _rt,
      _rw,
      _pekerjaan,
      _penghasilan,
      _tanggungan,
      _noHp,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(Map<String, dynamic> m) {
    _nik.text = str(m['nik'], '');
    _noKk.text = str(m['no_kk'], '');
    _nama.text = str(m['nama'], '');
    _alamat.text = str(m['alamat'], '');
    _rt.text = str(m['rt'], '');
    _rw.text = str(m['rw'], '');
    _pekerjaan.text = str(m['pekerjaan'], '');
    _penghasilan.text = str(m['penghasilan'], '');
    _tanggungan.text = str(m['jumlah_tanggungan'], '');
    _noHp.text = str(m['no_hp'], '');
    _jenisKelamin = str(m['jenis_kelamin'], 'L');
    _statusEkonomi = str(m['status_ekonomi'], 'rentan');
    final tgl = m['tanggal_lahir']?.toString();
    _tanggalLahir = (tgl == null || tgl.length < 10) ? null : tgl.substring(0, 10);
  }

  Future<void> _loadProfile() async {
    setState(() => _loading = true);
    try {
      final res = await _api.get('/profil');
      final data = res['data'];
      if (data != null) {
        _fill(Map<String, dynamic>.from(data as Map));
      }
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_tanggalLahir ?? '') ?? DateTime(1990);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _tanggalLahir = DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final body = <String, dynamic>{
      'nik': _nik.text.trim(),
      'no_kk': _noKk.text.trim(),
      'nama': _nama.text.trim(),
      'jenis_kelamin': _jenisKelamin,
      'tanggal_lahir': _tanggalLahir,
      'alamat': _alamat.text.trim(),
      'rt': _rt.text.trim(),
      'rw': _rw.text.trim(),
      'pekerjaan': _pekerjaan.text.trim(),
      'penghasilan': int.tryParse(_penghasilan.text.trim()) ?? 0,
      'jumlah_tanggungan': int.tryParse(_tanggungan.text.trim()) ?? 0,
      'no_hp': _noHp.text.trim(),
    };
    if (!widget.selfProfile) body['status_ekonomi'] = _statusEkonomi;

    setState(() => _saving = true);
    try {
      if (widget.selfProfile) {
        await _api.put('/profil', body);
      } else if (_isEdit) {
        await _api.put('/warga/${widget.warga!['id']}', body);
      } else {
        await _api.post('/warga', body);
      }
      if (!mounted) return;
      showSnack(context, 'Data berhasil disimpan');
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
      title: 'Hapus data warga?',
      message: 'Data ${_nama.text} akan dihapus permanen.',
      confirmLabel: 'Hapus',
    );
    if (!ok) return;
    try {
      await _api.delete('/warga/${widget.warga!['id']}');
      if (!mounted) return;
      showSnack(context, 'Data warga dihapus');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  Widget _text(
    String label,
    TextEditingController controller, {
    TextInputType? keyboard,
    bool required = true,
    int? maxLength,
    String? Function(String?)? extraValidator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLength: maxLength,
        decoration: InputDecoration(
          labelText: label,
          counterText: '',
        ),
        validator: (v) {
          final value = v?.trim() ?? '';
          if (required && value.isEmpty) return '$label wajib diisi';
          return extraValidator?.call(value);
        },
      ),
    );
  }

  String? _digits16(String? v) {
    if (v == null || v.isEmpty) return null;
    return RegExp(r'^\d{16}$').hasMatch(v) ? null : 'Harus 16 digit angka';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          if (_isEdit && !widget.selfProfile)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _text('NIK', _nik,
                          keyboard: TextInputType.number,
                          maxLength: 16,
                          extraValidator: _digits16),
                      _text('No. KK (opsional)', _noKk,
                          keyboard: TextInputType.number,
                          required: false,
                          maxLength: 16,
                          extraValidator: _digits16),
                      _text('Nama lengkap', _nama),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DropdownButtonFormField<String>(
                          value: _jenisKelamin,
                          decoration: const InputDecoration(
                            labelText: 'Jenis kelamin',
                          ),
                          items: const [
                            DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                            DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                          ],
                          onChanged: (v) =>
                              setState(() => _jenisKelamin = v ?? 'L'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: InkWell(
                          onTap: _pickDate,
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Tanggal lahir (opsional)',
                              suffixIcon: Icon(Icons.calendar_today),
                            ),
                            child: Text(formatTanggal(_tanggalLahir)),
                          ),
                        ),
                      ),
                      _text('Alamat', _alamat),
                      Row(
                        children: [
                          Expanded(
                            child: _text('RT', _rt,
                                keyboard: TextInputType.number, maxLength: 5),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _text('RW', _rw,
                                keyboard: TextInputType.number, maxLength: 5),
                          ),
                        ],
                      ),
                      _text('Pekerjaan (opsional)', _pekerjaan, required: false),
                      _text('Penghasilan per bulan (Rp)', _penghasilan,
                          keyboard: TextInputType.number,
                          extraValidator: (v) => int.tryParse(v ?? '') == null
                              ? 'Isi dengan angka'
                              : null),
                      _text('Jumlah tanggungan', _tanggungan,
                          keyboard: TextInputType.number,
                          extraValidator: (v) => int.tryParse(v ?? '') == null
                              ? 'Isi dengan angka'
                              : null),
                      _text('No. HP (opsional)', _noHp,
                          keyboard: TextInputType.phone, required: false),
                      if (!widget.selfProfile)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: DropdownButtonFormField<String>(
                            value: _statusEkonomi,
                            decoration: const InputDecoration(
                              labelText: 'Status ekonomi',
                            ),
                            items: statusEkonomiLabel.entries
                                .map((e) => DropdownMenuItem(
                                    value: e.key, child: Text(e.value)))
                                .toList(),
                            onChanged: (v) => setState(
                                () => _statusEkonomi = v ?? 'rentan'),
                          ),
                        ),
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
