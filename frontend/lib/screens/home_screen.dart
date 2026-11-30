import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/common.dart';
import 'admin/warga_form_screen.dart';
import 'admin/warga_list_screen.dart';
import 'dashboard_summary.dart';
import 'distribusi/riwayat_saya_screen.dart';
import 'jadwal/jadwal_list_screen.dart';
import 'penerima/bantuan_saya_screen.dart';
import 'penerima/penerima_list_screen.dart';
import 'pengajuan/pengajuan_list_screen.dart';
import 'program/program_list_screen.dart';

class _MenuItem {
  final IconData icon;
  final String label;
  final WidgetBuilder builder;

  const _MenuItem(this.icon, this.label, this.builder);
}

/// Beranda berisi ringkasan dan menu sesuai peran (admin atau warga).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _summaryKey = GlobalKey<DashboardSummaryState>();

  List<_MenuItem> _menus(bool isAdmin) {
    if (isAdmin) {
      return [
        _MenuItem(Icons.groups, 'Data Warga', (_) => const WargaListScreen()),
        _MenuItem(Icons.volunteer_activism, 'Program Bantuan',
            (_) => const ProgramListScreen(isAdmin: true)),
        _MenuItem(Icons.fact_check, 'Verifikasi Pengajuan',
            (_) => const PengajuanListScreen(isAdmin: true)),
        _MenuItem(Icons.how_to_reg, 'Kelola Penerima',
            (_) => const PenerimaListScreen()),
        _MenuItem(Icons.local_shipping, 'Jadwal & Distribusi',
            (_) => const JadwalListScreen(isAdmin: true)),
      ];
    }
    return [
      _MenuItem(Icons.badge, 'Data Diri',
          (_) => const WargaFormScreen(selfProfile: true)),
      _MenuItem(Icons.volunteer_activism, 'Program Bantuan',
          (_) => const ProgramListScreen(isAdmin: false)),
      _MenuItem(Icons.assignment, 'Pengajuan Saya',
          (_) => const PengajuanListScreen(isAdmin: false)),
      _MenuItem(Icons.card_giftcard, 'Bantuan Saya',
          (_) => const BantuanSayaScreen()),
      _MenuItem(Icons.event_available, 'Jadwal Pengambilan',
          (_) => const JadwalListScreen(isAdmin: false)),
      _MenuItem(Icons.history, 'Riwayat Penerimaan',
          (_) => const RiwayatSayaScreen()),
    ];
  }

  Future<void> _logout() async {
    final ok = await showConfirm(
      context,
      title: 'Keluar dari akun?',
      message: 'Anda harus masuk kembali untuk memakai aplikasi.',
      confirmLabel: 'Keluar',
    );
    if (ok && mounted) context.read<AuthProvider>().logout();
  }

  Widget _decoCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.06),
      ),
    );
  }

  Widget _header(AuthProvider auth) {
    final top = MediaQuery.of(context).padding.top;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        gradient: AppColors.hero,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Stack(
        children: [
          Positioned(top: -50, right: -40, child: _decoCircle(180)),
          Positioned(bottom: -70, left: -30, child: _decoCircle(180)),
          Padding(
            padding: EdgeInsets.fromLTRB(20, top + 16, 12, 28),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold,
                  ),
                  child: CircleAvatar(
                    radius: 27,
                    backgroundColor: Colors.white,
                    child: Icon(
                      auth.isAdmin ? Icons.admin_panel_settings : Icons.person,
                      size: 30,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selamat datang,',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        auth.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.serif(size: 22, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: AppColors.gold, width: 1.2),
                        ),
                        child: Text(
                          auth.isAdmin ? 'ADMIN DESA' : 'WARGA',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Keluar',
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: _logout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(_MenuItem m) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.of(context)
              .push(MaterialPageRoute(builder: m.builder));
          // Muat ulang angka ringkasan setelah kembali dari menu.
          _summaryKey.currentState?.load();
        },
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RingIcon(icon: m.icon, size: 52),
              const SizedBox(height: 10),
              Text(
                m.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.5,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final menus = _menus(auth.isAdmin);

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async => _summaryKey.currentState?.load(),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _header(auth),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardSummary(key: _summaryKey, isAdmin: auth.isAdmin),
                  const SizedBox(height: 24),
                  const SectionTitle('Menu'),
                  const SizedBox(height: 14),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.95,
                    children: [for (final m in menus) _menuTile(m)],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
