import 'package:flutter/material.dart';

import '../../services/api_client.dart';
import '../../widgets/common.dart';
import '../../widgets/paged_list.dart';
import '../jadwal/jadwal_form_screen.dart';
import '../jadwal/jadwal_labels.dart';
import 'distribusi_labels.dart';

/// Detail jadwal (admin): daftar penerima dan pencatatan penyaluran bantuan.
/// Menutup layar dengan hasil `true` bila jadwal atau data penyaluran berubah.
class JadwalDetailScreen extends StatefulWidget {
  final Map<String, dynamic> jadwal;

  const JadwalDetailScreen({super.key, required this.jadwal});

  @override
  State<JadwalDetailScreen> createState() => _JadwalDetailScreenState();
}

class _JadwalDetailScreenState extends State<JadwalDetailScreen> {
  final _api = ApiClient.instance;
  final _listKey = GlobalKey<PagedListViewState>();
  final _searchCtrl = TextEditingController();

  String _query = '';
  String? _filter; // null = semua, 'belum', 'sudah'
  Map<String, dynamic> _ringkasan = const {};
  bool _changed = false;

  int get _jadwalId => (widget.jadwal['id'] as num).toInt();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<Map<String, dynamic>> _fetch(int page) async {
    final res = await _api.get('/jadwal/$_jadwalId/penerima', query: {
      'page': page,
      'q': _query,
      'filter': _filter,
    });
    final map = Map<String, dynamic>.from(res as Map);
    final ringkasan = map['ringkasan'];
    if (ringkasan is Map && mounted) {
      setState(() => _ringkasan = Map<String, dynamic>.from(ringkasan));
    }
    return map;
  }

  void _search() {
    setState(() => _query = _searchCtrl.text.trim());
    _listKey.currentState?.refresh();
  }

  Future<void> _edit() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => JadwalFormScreen(jadwal: widget.jadwal),
      ),
    );
    if (changed == true && mounted) Navigator.of(context).pop(true);
  }

  Future<Map<String, String>?> _askPenyaluran(String namaWarga) {
    final pengambil = TextEditingController();
    final catatan = TextEditingController();
    var status = 'diterima';
    String? errorText;

    return showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Catat penyaluran'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(namaWarga,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Diterima langsung'),
                  value: 'diterima',
                  groupValue: status,
                  onChanged: (v) => setLocal(() => status = v!),
                ),
                RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Diwakilkan'),
                  value: 'diwakilkan',
                  groupValue: status,
                  onChanged: (v) => setLocal(() => status = v!),
                ),
                if (status == 'diwakilkan')
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: TextField(
                      controller: pengambil,
                      decoration: InputDecoration(
                        labelText: 'Nama pengambil',
                        errorText: errorText,
                      ),
                    ),
                  ),
                TextField(
                  controller: catatan,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan (opsional)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (status == 'diwakilkan' && pengambil.text.trim().isEmpty) {
                  setLocal(() => errorText = 'Nama pengambil wajib diisi');
                  return;
                }
                Navigator.pop(ctx, {
                  'status': status,
                  'nama_pengambil': pengambil.text.trim(),
                  'catatan': catatan.text.trim(),
                });
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _catat(Map<String, dynamic> penerima) async {
    final warga = (penerima['warga'] as Map?) ?? const {};
    final input = await _askPenyaluran(str(warga['nama']));
    if (input == null) return;

    try {
      await _api.post('/distribusi', {
        'jadwal_id': _jadwalId,
        'penerima_id': penerima['id'],
        ...input,
      });
      _changed = true;
      if (!mounted) return;
      showSnack(context, 'Penyaluran dicatat');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  Future<void> _batalkan(Map<String, dynamic> distribusi, String nama) async {
    final ok = await showConfirm(
      context,
      title: 'Batalkan pencatatan?',
      message: 'Catatan penyaluran untuk $nama akan dihapus.',
      confirmLabel: 'Batalkan',
    );
    if (!ok) return;

    try {
      await _api.delete('/distribusi/${distribusi['id']}');
      _changed = true;
      if (!mounted) return;
      showSnack(context, 'Pencatatan dibatalkan');
      _listKey.currentState?.refresh();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final j = widget.jadwal;
    final program = (j['program'] as Map?) ?? const {};
    final status = j['status']?.toString();
    final selesai =
        j['jam_selesai'] == null ? '' : ' - ${formatJam(j['jam_selesai'])}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_changed);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Distribusi Bantuan'),
          actions: [
            IconButton(
              tooltip: 'Ubah jadwal',
              icon: const Icon(Icons.edit_calendar),
              onPressed: _edit,
            ),
          ],
        ),
        body: Column(
          children: [
            Card(
              margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            str(program['nama']),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        StatusChip(
                          label: jadwalStatusLabel[status] ?? '-',
                          color: jadwalStatusColor(status),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                        '${formatTanggal(j['tanggal'])} · ${formatJam(j['jam_mulai'])}$selesai WIB'),
                    Text('Lokasi: ${str(j['lokasi'])}'),
                    const SizedBox(height: 10),
                    Text(
                      'Sudah menerima ${str(_ringkasan['sudah'], '0')} dari ${str(_ringkasan['total'], '0')} penerima '
                      '(belum: ${str(_ringkasan['belum'], '0')})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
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
                  _filterChip('Belum menerima', 'belum'),
                  _filterChip('Sudah menerima', 'sudah'),
                ],
              ),
            ),
            Expanded(
              child: PagedListView(
                key: _listKey,
                fetcher: _fetch,
                emptyMessage: 'Tidak ada penerima untuk jadwal ini',
                itemBuilder: (context, item) {
                  final warga = (item['warga'] as Map?) ?? const {};
                  final list = (item['distribusi'] as List?) ?? const [];
                  final dist = list.isEmpty
                      ? null
                      : Map<String, dynamic>.from(list.first as Map);
                  final nama = str(warga['nama']);

                  return ListTile(
                    title: Text(nama),
                    subtitle: Text(dist == null
                        ? 'NIK ${str(warga['nik'])}\nRT ${str(warga['rt'])}/RW ${str(warga['rw'])}'
                        : 'NIK ${str(warga['nik'])}\n${formatTanggal(dist['tanggal_diterima'])}'
                            '${dist['nama_pengambil'] != null ? ' · oleh ${dist['nama_pengambil']}' : ''}'),
                    isThreeLine: true,
                    trailing: dist == null
                        ? FilledButton.tonal(
                            onPressed: () => _catat(item),
                            child: const Text('Catat'),
                          )
                        : StatusChip(
                            label: distribusiStatusLabel[dist['status']] ?? '-',
                            color:
                                distribusiStatusColor(dist['status']?.toString()),
                          ),
                    onLongPress:
                        dist == null ? null : () => _batalkan(dist, nama),
                    onTap: dist == null ? null : () => _batalkan(dist, nama),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == value,
        onSelected: (_) {
          setState(() => _filter = value);
          _listKey.currentState?.refresh();
        },
      ),
    );
  }
}
