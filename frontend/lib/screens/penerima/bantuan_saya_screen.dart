import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import '../program/program_labels.dart';
import 'penerima_labels.dart';

/// Daftar bantuan yang diterima warga yang sedang login.
class BantuanSayaScreen extends StatelessWidget {
  const BantuanSayaScreen({super.key});

  Future<Map<String, dynamic>> _fetch(int page) async {
    final res = await ApiClient.instance.get('/bantuan-saya', query: {
      'page': page,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bantuan Saya')),
      body: PagedListView(
        fetcher: _fetch,
        emptyMessage:
            'Anda belum terdaftar sebagai penerima bantuan.\nAjukan bantuan pada menu Program Bantuan.',
        itemBuilder: (context, item) {
          final program = (item['program'] as Map?) ?? const {};
          final status = item['status']?.toString();
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(jenisBantuanIcon(program['jenis']?.toString())),
              ),
              title: Text(str(program['nama']),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${jenisBantuanLabel[program['jenis']] ?? '-'} · ${formatRupiah(program['nilai_bantuan'])}\n'
                'Terdaftar ${formatTanggal(item['created_at'])}',
              ),
              isThreeLine: true,
              trailing: StatusChip(
                label: penerimaStatusLabel[status] ?? '-',
                color: penerimaStatusColor(status),
              ),
            ),
          );
        },
      ),
    );
  }
}
