import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';

/// Kartu ringkasan statistik di beranda. Admin dan warga memakai endpoint berbeda.
class DashboardSummary extends StatefulWidget {
  final bool isAdmin;

  const DashboardSummary({super.key, required this.isAdmin});

  @override
  State<DashboardSummary> createState() => DashboardSummaryState();
}

class DashboardSummaryState extends State<DashboardSummary> {
  Map<String, dynamic>? _data;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final path = widget.isAdmin ? '/dashboard-admin' : '/dashboard-warga';
      final res = await ApiClient.instance.get(path);
      _data = Map<String, dynamic>.from(res['data'] as Map);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent),
            const SizedBox(width: 8),
            Expanded(child: Text(_error!)),
            TextButton(onPressed: load, child: const Text('Muat ulang')),
          ],
        ),
      );
    }

    final d = _data!;
    final stats = widget.isAdmin
        ? [
            _Stat('Total Warga', d['total_warga'], Icons.groups, Colors.indigo),
            _Stat('Program Dibuka', d['program_dibuka'],
                Icons.volunteer_activism, Colors.teal),
            _Stat('Menunggu Verifikasi', d['pengajuan_menunggu'],
                Icons.hourglass_top, Colors.orange),
            _Stat('Penerima Aktif', d['penerima_aktif'], Icons.how_to_reg,
                Colors.green),
            _Stat('Disetujui', d['pengajuan_disetujui'], Icons.check_circle,
                Colors.green.shade800),
            _Stat('Ditolak', d['pengajuan_ditolak'], Icons.cancel,
                Colors.red),
            _Stat('Penyaluran Bulan Ini', d['penyaluran_bulan_ini'],
                Icons.local_shipping, Colors.blue),
          ]
        : [
            _Stat('Menunggu', d['pengajuan_menunggu'], Icons.hourglass_top,
                Colors.orange),
            _Stat('Disetujui', d['pengajuan_disetujui'], Icons.check_circle,
                Colors.green),
            _Stat('Ditolak', d['pengajuan_ditolak'], Icons.cancel, Colors.red),
            _Stat('Bantuan Aktif', d['bantuan_aktif'], Icons.card_giftcard,
                Colors.teal),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.isAdmin && d['data_diri_lengkap'] == false)
          Card(
            color: Colors.amber.shade100,
            child: const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Data diri belum lengkap'),
              subtitle: Text(
                  'Lengkapi menu Data Diri agar dapat mengajukan bantuan.'),
            ),
          ),
        if (!widget.isAdmin && d['data_diri_lengkap'] == false)
          const SizedBox(height: 16),
        const SectionTitle('Ringkasan'),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
          children: [for (final s in stats) _StatCard(stat: s)],
        ),
        const SizedBox(height: 16),
        _jadwalCard(context),
      ],
    );
  }

  Widget _jadwalCard(BuildContext context) {
    final List<Map<String, dynamic>> list;
    if (widget.isAdmin) {
      list = ((_data!['jadwal_mendatang'] as List?) ?? const [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } else {
      final next = _data!['jadwal_berikutnya'];
      list = next == null ? [] : [Map<String, dynamic>.from(next as Map)];
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isAdmin
                  ? 'Jadwal distribusi mendatang'
                  : 'Jadwal pengambilan berikutnya',
              style: AppText.serif(size: 16),
            ),
            const SizedBox(height: 4),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Belum ada jadwal.'),
              )
            else
              for (final j in list)
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event, color: AppColors.primary),
                  title: Text(str((j['program'] as Map?)?['nama'])),
                  subtitle: Text(
                      '${formatTanggal(j['tanggal'])} · ${formatJam(j['jam_mulai'])} WIB · ${str(j['lokasi'])}'),
                ),
          ],
        ),
      ),
    );
  }
}

class _Stat {
  final String label;
  final dynamic value;
  final IconData icon;
  final Color color;

  const _Stat(this.label, this.value, this.icon, this.color);
}

class _StatCard extends StatelessWidget {
  final _Stat stat;

  const _StatCard({required this.stat});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            RingIcon(icon: stat.icon, size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    str(stat.value, '0'),
                    style: AppText.serif(size: 22),
                  ),
                  Text(stat.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
