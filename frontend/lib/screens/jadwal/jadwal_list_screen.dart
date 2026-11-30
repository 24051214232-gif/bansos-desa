import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import '../distribusi/jadwal_detail_screen.dart';
import 'jadwal_form_screen.dart';
import 'jadwal_labels.dart';

/// Daftar jadwal distribusi.
/// Admin: semua jadwal (tambah/ubah/hapus). Warga: jadwal mendatang program yang diikuti.
class JadwalListScreen extends StatefulWidget {
  final bool isAdmin;

  const JadwalListScreen({super.key, required this.isAdmin});

  @override
  State<JadwalListScreen> createState() => _JadwalListScreenState();
}

class _JadwalListScreenState extends State<JadwalListScreen> {
  final _listKey = GlobalKey<PagedListViewState>();
  String? _status;

  Future<Map<String, dynamic>> _fetch(int page) async {
    final path = widget.isAdmin ? '/jadwal' : '/jadwal-saya';
    final res = await ApiClient.instance.get(path, query: {
      'page': page,
      'status': widget.isAdmin ? _status : null,
    });
    return Map<String, dynamic>.from(res as Map);
  }

  Future<void> _openForm() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const JadwalFormScreen()),
    );
    if (changed == true) _listKey.currentState?.refresh();
  }

  /// Admin membuka detail jadwal untuk mencatat penyaluran.
  Future<void> _openDetail(Map<String, dynamic> jadwal) async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => JadwalDetailScreen(jadwal: jadwal)),
    );
    if (changed == true) _listKey.currentState?.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isAdmin ? 'Jadwal Distribusi' : 'Jadwal Pengambilan'),
      ),
      floatingActionButton: widget.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _openForm,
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
                  for (final e in jadwalStatusLabel.entries)
                    _filterChip(e.value, e.key),
                ],
              ),
            ),
          Expanded(
            child: PagedListView(
              key: _listKey,
              fetcher: _fetch,
              emptyMessage: widget.isAdmin
                  ? 'Belum ada jadwal distribusi'
                  : 'Belum ada jadwal pengambilan bantuan untuk Anda',
              itemBuilder: (context, j) {
                final program = (j['program'] as Map?) ?? const {};
                final status = j['status']?.toString();
                final selesai = j['jam_selesai'] == null
                    ? ''
                    : ' - ${formatJam(j['jam_selesai'])}';

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    onTap: widget.isAdmin ? () => _openDetail(j) : null,
                    leading: const CircleAvatar(child: Icon(Icons.event)),
                    title: Text(str(program['nama']),
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(
                      '${formatTanggal(j['tanggal'])} · ${formatJam(j['jam_mulai'])}$selesai WIB\n'
                      '${str(j['lokasi'])}',
                    ),
                    isThreeLine: true,
                    trailing: StatusChip(
                      label: jadwalStatusLabel[status] ?? '-',
                      color: jadwalStatusColor(status),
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
