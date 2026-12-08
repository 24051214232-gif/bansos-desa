import 'package:flutter/material.dart';

import '../../widgets/common.dart';
import '../pengajuan/pengajuan_form_screen.dart';
import 'program_labels.dart';

/// Rincian program bantuan (dilihat warga). Bila [canApply] true dan program
/// dibuka, warga dapat langsung mengajukan bantuan.
class ProgramDetailScreen extends StatelessWidget {
  final Map<String, dynamic> program;
  final bool canApply;

  const ProgramDetailScreen({
    super.key,
    required this.program,
    this.canApply = false,
  });

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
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
    final status = program['status']?.toString();

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Program')),
      bottomNavigationBar: (canApply && status == 'dibuka')
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PengajuanFormScreen(program: program),
                    ),
                  ),
                  icon: const Icon(Icons.edit_document),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Ajukan Bantuan'),
                  ),
                ),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Icon(jenisBantuanIcon(program['jenis']?.toString()),
                  size: 40, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  str(program['nama']),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: StatusChip(
              label: programStatusLabel[status] ?? '-',
              color: programStatusColor(status),
            ),
          ),
          const Divider(height: 32),
          _row('Jenis', jenisBantuanLabel[program['jenis']] ?? '-'),
          _row('Nilai bantuan', formatRupiah(program['nilai_bantuan'])),
          _row('Kuota',
              '${str(program['terisi_count'], '0')} dari ${str(program['kuota'])} terisi'),
          _row('Periode',
              '${formatTanggal(program['periode_mulai'])} - ${formatTanggal(program['periode_selesai'])}'),
          const Divider(height: 32),
          Text('Deskripsi', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(str(program['deskripsi'], 'Tidak ada deskripsi.')),
          const SizedBox(height: 16),
          Text('Persyaratan', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(str(program['persyaratan'], 'Tidak ada persyaratan khusus.')),
        ],
      ),
    );
  }
}
