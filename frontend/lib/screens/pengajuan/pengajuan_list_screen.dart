import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import 'pengajuan_detail_screen.dart';
import 'pengajuan_labels.dart';

/// Daftar pengajuan.
/// Admin: seluruh pengajuan untuk diverifikasi. Warga: riwayat pengajuan sendiri.
class PengajuanListScreen extends StatefulWidget {
  final bool isAdmin;

  const PengajuanListScreen({super.key, required this.isAdmin});

  @override
  State<PengajuanListScreen> createState() => _PengajuanListScreenState();
}

class _PengajuanListScreenState extends State<PengajuanListScreen> {
  final _listKey = GlobalKey<PagedListViewState>();
  late String? _status = widget.isAdmin ? 'diajukan' : null;

  Future<Map<String, dynamic>> _fetch(int page) async {
    final path = widget.isAdmin ? '/pengajuan' : '/pengajuan-saya';
    final res = await ApiClient.instance.get(path, query: {
      'page': page,
      'status': _status,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PengajuanDetailScreen(
          id: (item['id'] as num).toInt(),
          isAdmin: widget.isAdmin,
        ),
      ),
    );
    if (changed == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Verifikasi Pengajuan' : 'Pengajuan Saya'),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip('Semua', null),
                for (final e in pengajuanStatusLabel.entries)
                  _filterChip(e.value, e.key),
              ],
            ),
          ),
          Expanded(
            child: PagedListView(
              key: _listKey,
              fetcher: _fetch,
              emptyMessage: 'Belum ada pengajuan',
              itemBuilder: (context, item) {
                final warga = (item['warga'] as Map?) ?? const {};
                final program = (item['program'] as Map?) ?? const {};
                final status = item['status']?.toString();
                final title = widget.isAdmin
                    ? str(warga['nama'])
                    : str(program['nama']);
                final sub = widget.isAdmin
                    ? '${str(program['nama'])}\nNIK ${str(warga['nik'])} · ${formatTanggal(item['created_at'])}'
                    : 'Diajukan ${formatTanggal(item['created_at'])}';

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    onTap: () => _open(item),
                    title: Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(sub),
                    isThreeLine: widget.isAdmin,
                    trailing: StatusChip(
                      label: pengajuanStatusLabel[status] ?? '-',
                      color: pengajuanStatusColor(status),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _status == value,
        onSelected: (_) {
          setState(() => _status = value);
          _listKey.currentState?.refresh();
        },
      ),
    );
  }
}
