import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Foto profil bulat; menampilkan ikon bila belum ada foto atau gagal dimuat.
class UserAvatar extends StatelessWidget {
  final String? url;
  final double size;
  final IconData fallbackIcon;

  const UserAvatar({
    super.key,
    this.url,
    this.size = 76,
    this.fallbackIcon = Icons.person,
  });

  @override
  Widget build(BuildContext context) {
    final fallback = Icon(fallbackIcon, size: size * 0.5, color: AppColors.accent);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceHigh,
        border: Border.all(color: AppColors.accent, width: 2.5),
      ),
      child: ClipOval(
        child: (url == null || url!.isEmpty)
            ? fallback
            : Image.network(
                url!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, __, ___) => fallback,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : fallback,
              ),
      ),
    );
  }
}
