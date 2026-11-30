import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import 'penerima_detail_screen.dart';
import 'penerima_labels.dart';

/// Daftar penerima bantuan (admin).
class PenerimaListScreen extends StatefulWidget {
  const PenerimaListScreen({super.key});

  @override
  State<PenerimaListScreen> createState() => _PenerimaListScreenState();
}

class _PenerimaListScreenState extends State<PenerimaListScreen> {
  final _listKey = GlobalKey<PagedListViewState>();
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _status;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetch(int page) async {
    final res = await ApiClient.instance.get('/penerima', query: {
      'page': page,
      'q': _query,
      'status': _status,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  void _search() {
    setState(() => _query = _searchCtrl.text.trim());
    _listKey.currentState?.refresh();
  }

  Future<void> _open(Map<String, dynamic> item) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => PenerimaDetailScreen(penerima: item)),
    );
    if (changed == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Penerima')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Cari nama atau NIK penerima',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _search,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip('Semua', null),
                for (final e in penerimaStatusLabel.entries)
                  _filterChip(e.value, e.key),
              ],
            ),
          ),
          Expanded(
            child: PagedListView(
              key: _listKey,
              fetcher: _fetch,
              emptyMessage:
                  'Belum ada penerima.\nPenerima muncul otomatis saat pengajuan disetujui.',
              itemBuilder: (context, item) {
                final warga = (item['warga'] as Map?) ?? const {};
                final program = (item['program'] as Map?) ?? const {};
                final status = item['status']?.toString();
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    onTap: () => _open(item),
                    title: Text(str(warga['nama']),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        '${str(program['nama'])}\nNIK ${str(warga['nik'])}'),
                    isThreeLine: true,
                    trailing: StatusChip(
                      label: penerimaStatusLabel[status] ?? '-',
                      color: penerimaStatusColor(status),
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
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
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
