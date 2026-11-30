import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import 'distribusi_labels.dart';

/// Riwayat penerimaan bantuan milik warga yang sedang login.
class RiwayatSayaScreen extends StatelessWidget {
  const RiwayatSayaScreen({super.key});

  Future<Map<String, dynamic>> _fetch(int page) async {
    final res = await ApiClient.instance.get('/riwayat-saya', query: {
      'page': page,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Penerimaan')),
      body: PagedListView(
        fetcher: _fetch,
        emptyMessage: 'Belum ada riwayat penerimaan bantuan',
        itemBuilder: (context, item) {
          final jadwal = (item['jadwal'] as Map?) ?? const {};
          final program = (jadwal['program'] as Map?) ?? const {};
          final status = item['status']?.toString();
          final wakil = item['nama_pengambil'] != null
              ? '\nDiambil oleh ${item['nama_pengambil']}'
              : '';

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.task_alt)),
              title: Text(str(program['nama']),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(
                '${formatTanggal(item['tanggal_diterima'])} · ${formatRupiah(program['nilai_bantuan'])}\n'
                '${str(jadwal['lokasi'])}$wakil',
              ),
              isThreeLine: true,
              trailing: StatusChip(
                label: distribusiStatusLabel[status] ?? '-',
                color: distribusiStatusColor(status),
              ),
            ),
          );
        },
      ),
    );
  }
}
