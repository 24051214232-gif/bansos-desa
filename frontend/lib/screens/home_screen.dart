import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/api_client.dart';
import '../widgets/common.dart';
import '../widgets/user_avatar.dart';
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

  Future<void> _pilihFoto(ImageSource source) async {
    final auth = context.read<AuthProvider>();
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 800,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      await auth.ubahFoto(bytes, picked.name);
      if (mounted) showSnack(context, 'Foto profil berhasil diperbarui.');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    } catch (_) {
      if (mounted) showSnack(context, 'Foto tidak dapat dipilih.');
    }
  }

  Future<void> _hapusFoto() async {
    final auth = context.read<AuthProvider>();
    try {
      await auth.hapusFoto();
      if (mounted) showSnack(context, 'Foto profil dihapus.');
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message);
    }
  }

  void _menuFoto(bool adaFoto) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(sheetContext);
                _pilihFoto(ImageSource.gallery);
              },
            ),
            if (!kIsWeb)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Ambil foto'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _pilihFoto(ImageSource.camera);
                },
              ),
            if (adaFoto)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Hapus foto'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  _hapusFoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _avatar(AuthProvider auth) {
    final adaFoto = (auth.fotoUrl ?? '').isNotEmpty;
    return Semantics(
      button: true,
      label: 'Ubah foto profil',
      child: GestureDetector(
        onTap: () => _menuFoto(adaFoto),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(
              url: auth.fotoUrl,
              size: 84,
              fallbackIcon:
                  auth.isAdmin ? Icons.admin_panel_settings : Icons.person,
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: const Icon(
                  Icons.photo_camera,
                  size: 16,
                  color: AppColors.accentDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _navbar() {
    return Row(
      children: [
        const RingIcon(icon: Icons.volunteer_activism, size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: 'SiBansos ', style: AppText.heading(size: 19)),
                TextSpan(
                  text: 'Desa',
                  style: AppText.heading(size: 19, color: AppColors.accent),
                ),
              ],
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: _logout,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            padding: const EdgeInsets.symmetric(horizontal: 14),
          ),
          icon: const Icon(Icons.logout, size: 20),
          label: const Text('Keluar'),
        ),
      ],
    );
  }

  Widget _hero(AuthProvider auth) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.hero,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Stack(
        children: [
          const Positioned(top: -50, right: -40, child: LeafBlob(size: 190)),
          const Positioned(
              bottom: -70, right: 40, child: LeafBlob(size: 170, opacity: 0.1)),
          const Positioned(
            right: 18,
            bottom: 14,
            child: Icon(Icons.eco, size: 72, color: Color(0x442F7D4F)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
            child: Row(
              children: [
                _avatar(auth),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Selamat datang,',
                        style: TextStyle(color: AppColors.muted, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        auth.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.heading(size: 26),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: AppColors.accent, width: 1.4),
                        ),
                        child: Text(
                          auth.isAdmin ? 'ADMIN DESA' : 'WARGA',
                          style: const TextStyle(
                            color: AppColors.accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ),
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
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RingIcon(icon: m.icon, size: 60),
              const SizedBox(height: 12),
              Text(
                m.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.text,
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
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => _summaryKey.currentState?.load(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _navbar(),
              const SizedBox(height: 18),
              _hero(auth),
              const SizedBox(height: 28),
              DashboardSummary(key: _summaryKey, isAdmin: auth.isAdmin),
              const SizedBox(height: 28),
              const SectionTitle('Menu'),
              const SizedBox(height: 18),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.05,
                children: [for (final m in menus) _menuTile(m)],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
