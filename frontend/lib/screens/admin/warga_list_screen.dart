import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import 'warga_form_screen.dart';

class WargaListScreen extends StatefulWidget {
  const WargaListScreen({super.key});

  @override
  State<WargaListScreen> createState() => _WargaListScreenState();
}

class _WargaListScreenState extends State<WargaListScreen> {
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
    final res = await ApiClient.instance.get('/warga', query: {
      'page': page,
      'q': _query,
      'status_ekonomi': _status,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  void _search() {
    setState(() => _query = _searchCtrl.text.trim());
    _listKey.currentState?.refresh();
  }

  Future<void> _openForm([Map<String, dynamic>? warga]) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WargaFormScreen(warga: warga)),
    );
    if (changed == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Data Warga')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Tambah'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Cari nama, NIK, atau alamat',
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
                for (final e in statusEkonomiLabel.entries)
                  _filterChip(e.value, e.key),
              ],
            ),
          ),
          Expanded(
            child: PagedListView(
              key: _listKey,
              fetcher: _fetch,
              emptyMessage: 'Belum ada data warga',
              itemBuilder: (context, w) => ListTile(
                onTap: () => _openForm(w),
                leading: CircleAvatar(
                  child: Text(str(w['nama'], '?').substring(0, 1).toUpperCase()),
                ),
                title: Text(str(w['nama'])),
                subtitle: Text(
                  'NIK ${str(w['nik'])}\nRT ${str(w['rt'])}/RW ${str(w['rw'])} · ${str(w['alamat'])}',
                ),
                isThreeLine: true,
                trailing: StatusChip(
                  label: statusEkonomiLabel[w['status_ekonomi']] ?? '-',
                  color: statusEkonomiColor(w['status_ekonomi']?.toString()),
                ),
              ),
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
