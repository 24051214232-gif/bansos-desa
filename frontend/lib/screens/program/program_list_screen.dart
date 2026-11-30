import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import 'program_detail_screen.dart';
import 'program_form_screen.dart';
import 'program_labels.dart';

/// Daftar program bantuan.
/// Admin: bisa tambah/ubah/hapus. Warga: hanya melihat program yang dibuka.
class ProgramListScreen extends StatefulWidget {
  final bool isAdmin;

  const ProgramListScreen({super.key, required this.isAdmin});

  @override
  State<ProgramListScreen> createState() => _ProgramListScreenState();
}

class _ProgramListScreenState extends State<ProgramListScreen> {
  final _listKey = GlobalKey<PagedListViewState>();
  String? _status;

  Future<Map<String, dynamic>> _fetch(int page) async {
    final res = await ApiClient.instance.get('/program-bantuan', query: {
      'page': page,
      'status': widget.isAdmin ? _status : null,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<void> _open(Map<String, dynamic> program) async {
    if (widget.isAdmin) {
      final changed = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => ProgramFormScreen(program: program)),
      );
      if (changed == true) _listKey.currentState?.refresh();
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) =>
                ProgramDetailScreen(program: program, canApply: true)),
      );
    }
  }

  Future<void> _add() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ProgramFormScreen()),
    );
    if (changed == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Program Bantuan')),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
      body: Column(
        children: [
          if (widget.isAdmin)
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _filterChip('Semua', null),
                  for (final e in programStatusLabel.entries)
                    _filterChip(e.value, e.key),
                ],
              ),
            ),
          Expanded(
            child: PagedListView(
              key: _listKey,
              fetcher: _fetch,
              emptyMessage: widget.isAdmin
                  ? 'Belum ada program bantuan'
                  : 'Belum ada program bantuan yang dibuka',
              itemBuilder: (context, p) {
                final status = p['status']?.toString();
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    onTap: () => _open(p),
                    leading: CircleAvatar(
                      child: Icon(jenisBantuanIcon(p['jenis']?.toString())),
                    ),
                    title: Text(str(p['nama']),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${jenisBantuanLabel[p['jenis']] ?? '-'} · ${formatRupiah(p['nilai_bantuan'])}\n'
                      'Kuota ${str(p['terisi_count'], '0')}/${str(p['kuota'])} terisi · ${formatTanggal(p['periode_mulai'])} - ${formatTanggal(p['periode_selesai'])}',
                    ),
                    isThreeLine: true,
                    trailing: StatusChip(
                      label: programStatusLabel[status] ?? '-',
                      color: programStatusColor(status),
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
