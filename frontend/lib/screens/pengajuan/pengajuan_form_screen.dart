import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../program/program_labels.dart';
import 'pengajuan_list_screen.dart';

/// Warga mengisi alasan lalu mengajukan bantuan pada sebuah program.
class PengajuanFormScreen extends StatefulWidget {
  final Map<String, dynamic> program;

  const PengajuanFormScreen({super.key, required this.program});

  @override
  State<PengajuanFormScreen> createState() => _PengajuanFormScreenState();
}

class _PengajuanFormScreenState extends State<PengajuanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _alasan = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _alasan.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ApiClient.instance.post('/pengajuan', {
        'program_id': widget.program['id'],
        'alasan': _alasan.text.trim(),
      });
      if (!mounted) return;
      showSnack(context, 'Pengajuan berhasil dikirim');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => const PengajuanListScreen(isAdmin: false),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.program;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajukan Bantuan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: ListTile(
                    leading: Icon(jenisBantuanIcon(p['jenis']?.toString())),
                    title: Text(str(p['nama'])),
                    subtitle: Text(
                        '${jenisBantuanLabel[p['jenis']] ?? '-'} · ${formatRupiah(p['nilai_bantuan'])}'),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _alasan,
                  maxLines: 6,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    labelText: 'Alasan mengajukan bantuan',
                    hintText:
                        'Jelaskan kondisi ekonomi atau kebutuhan keluarga Anda',
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => (v == null || v.trim().length < 10)
                      ? 'Alasan minimal 10 karakter'
                      : null,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Data diri Anda akan diverifikasi oleh perangkat desa. '
                  'Pastikan Data Diri sudah terisi dengan benar.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Kirim Pengajuan'),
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
