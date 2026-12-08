import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../program/program_labels.dart';
import 'pengajuan_labels.dart';

/// Detail pengajuan. Admin dapat menyetujui/menolak, warga dapat membatalkan.
/// Menutup layar dengan hasil `true` bila ada perubahan data.
class PengajuanDetailScreen extends StatefulWidget {
  final int id;
  final bool isAdmin;

  const PengajuanDetailScreen({
    super.key,
    required this.id,
    required this.isAdmin,
  });

  @override
  State<PengajuanDetailScreen> createState() => _PengajuanDetailScreenState();
}

class _PengajuanDetailScreenState extends State<PengajuanDetailScreen> {
  final _api = ApiClient.instance;

  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await _api.get('/pengajuan/${widget.id}');
      _data = Map<String, dynamic>.from(res['data'] as Map);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String?> _askCatatan({required String title, required bool required}) {
    final controller = TextEditingController();
    String? errorText;
    return showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(title),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: required ? 'Alasan penolakan' : 'Catatan (opsional)',
              errorText: errorText,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                final text = controller.text.trim();
                if (required && text.isEmpty) {
                  setLocal(() => errorText = 'Wajib diisi');
                  return;
                }
                Navigator.pop(ctx, text);
              },
              child: const Text('Kirim'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verifikasi(String status) async {
    final setuju = status == 'disetujui';
    final catatan = await _askCatatan(
      title: setuju ? 'Setujui pengajuan' : 'Tolak pengajuan',
      required: !setuju,
    );
    if (catatan == null) return;

    setState(() => _busy = true);
    try {
      await _api.put('/pengajuan/${widget.id}/verifikasi', {
        'status': status,
        'catatan': catatan,
      });
      if (!mounted) return;
      showSnack(context, setuju ? 'Pengajuan disetujui' : 'Pengajuan ditolak');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _batalkan() async {
    final ok = await showConfirm(
      context,
      title: 'Batalkan pengajuan?',
      message: 'Pengajuan yang dibatalkan akan dihapus.',
      confirmLabel: 'Batalkan',
    );
    if (!ok) return;

    setState(() => _busy = true);
    try {
      await _api.delete('/pengajuan/${widget.id}');
      if (!mounted) return;
      showSnack(context, 'Pengajuan dibatalkan');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: Colors.white70)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pengajuan')),
      body: _body(),
      bottomNavigationBar: _actions(),
    );
  }

  Widget _body() {
    if (_loading) return const LoadingView();
    if (_error != null) return ErrorView(message: _error!, onRetry: _load);

    final d = _data!;
    final warga = Map<String, dynamic>.from((d['warga'] as Map?) ?? {});
    final program = Map<String, dynamic>.from((d['program'] as Map?) ?? {});
    final verifikator = d['verifikator'] as Map?;
    final status = d['status']?.toString();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _section('Status', [
          Row(
            children: [
              StatusChip(
                label: pengajuanStatusLabel[status] ?? '-',
                color: pengajuanStatusColor(status),
              ),
              const Spacer(),
              Text(formatTanggal(d['created_at'])),
            ],
          ),
          if (status != 'diajukan') ...[
            const SizedBox(height: 8),
            _row('Diverifikasi', formatTanggal(d['tanggal_verifikasi'])),
            _row('Oleh', str(verifikator?['name'])),
            _row('Catatan', str(d['catatan_verifikasi'])),
          ],
        ]),
        _section('Program', [
          _row('Nama', str(program['nama'])),
          _row('Jenis', jenisBantuanLabel[program['jenis']] ?? '-'),
          _row('Nilai', formatRupiah(program['nilai_bantuan'])),
        ]),
        if (widget.isAdmin)
          _section('Data Pemohon', [
            _row('Nama', str(warga['nama'])),
            _row('NIK', str(warga['nik'])),
            _row('Alamat',
                '${str(warga['alamat'])}, RT ${str(warga['rt'])}/RW ${str(warga['rw'])}'),
            _row('Pekerjaan', str(warga['pekerjaan'])),
            _row('Penghasilan', formatRupiah(warga['penghasilan'])),
            _row('Tanggungan', '${str(warga['jumlah_tanggungan'], '0')} orang'),
            _row('Status ekonomi',
                statusEkonomiLabel[warga['status_ekonomi']] ?? '-'),
            _row('No. HP', str(warga['no_hp'])),
          ]),
        _section('Alasan Pengajuan', [Text(str(d['alasan']))]),
      ],
    );
  }

  Widget? _actions() {
    if (_loading || _data == null) return null;
    if (_data!['status'] != 'diajukan') return null;

    if (widget.isAdmin) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : () => _verifikasi('ditolak'),
                  icon: const Icon(Icons.close),
                  label: const Text('Tolak'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade300,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _busy ? null : () => _verifikasi('disetujui'),
                  icon: const Icon(Icons.check),
                  label: const Text('Setujui'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: OutlinedButton.icon(
          onPressed: _busy ? null : _batalkan,
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('Batalkan Pengajuan'),
        ),
      ),
    );
  }
}
