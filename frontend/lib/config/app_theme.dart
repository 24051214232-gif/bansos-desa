import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palet warna aplikasi: latar gelap kehijauan dengan aksen oranye-kuning.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0A0F0D);
  static const Color surface = Color(0xFF121A16);
  static const Color surfaceHigh = Color(0xFF1A2520);
  static const Color border = Color(0xFF26332C);

  static const Color accent = Color(0xFFFFA91F);
  static const Color accentDark = Color(0xFF1C1300);

  static const Color text = Colors.white;
  static const Color muted = Color(0xFFB9C4BE);

  static const Color leaf = Color(0xFF2F7D4F);
  static const Color leafDark = Color(0xFF123524);

  /// Latar hero: hijau tua yang memudar ke hitam.
  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFF1E5A3A), Color(0xFF0F2A1D), Color(0xFF0A0F0D)],
  );
}

/// Gaya teks judul: tebal, putih, mudah dibaca.
class AppText {
  AppText._();

  static TextStyle heading({
    double size = 22,
    Color color = AppColors.text,
    FontWeight weight = FontWeight.w800,
  }) {
    return TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.2,
    );
  }
}

/// Judul bagian di tengah dengan garis oranye kecil di bawahnya.
class SectionTitle extends StatelessWidget {
  final String title;
  final bool center;

  const SectionTitle(this.title, {super.key, this.center = true});

  @override
  Widget build(BuildContext context) {
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: align,
        children: [
          Text(
            title,
            textAlign: center ? TextAlign.center : TextAlign.start,
            style: AppText.heading(size: 22),
          ),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ikon bulat berbingkai oranye (dipakai pada menu dan statistik).
class RingIcon extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;

  const RingIcon({
    super.key,
    required this.icon,
    this.size = 56,
    this.color = AppColors.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(color: color, width: 1.6),
      ),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}

/// Dekorasi lingkaran hijau transparan untuk latar (pengganti foto).
class LeafBlob extends StatelessWidget {
  final double size;
  final double opacity;

  const LeafBlob({super.key, required this.size, this.opacity = 0.14});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.leaf.withValues(alpha: opacity),
      ),
    );
  }
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: AppColors.accent,
    onPrimary: AppColors.accentDark,
    secondary: AppColors.leaf,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    surfaceContainerHighest: AppColors.surfaceHigh,
    outline: AppColors.border,
    error: const Color(0xFFFF7B72),
  );

  // Huruf sedikit diperbesar agar nyaman dibaca warga lanjut usia.
  final textTheme = ThemeData(brightness: Brightness.dark, useMaterial3: true)
      .textTheme
      .apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
        
      );

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: AppColors.background,
    canvasColor: AppColors.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      iconTheme: const IconThemeData(color: AppColors.text),
      titleTextStyle: AppText.heading(size: 20),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      labelStyle: const TextStyle(color: AppColors.muted),
      hintStyle: const TextStyle(color: AppColors.muted),
      prefixIconColor: AppColors.muted,
      suffixIconColor: AppColors.muted,
      border: inputBorder(AppColors.border),
      enabledBorder: inputBorder(AppColors.border),
      focusedBorder: inputBorder(AppColors.accent, 2),
      errorBorder: inputBorder(const Color(0xFFFF7B72)),
      focusedErrorBorder: inputBorder(const Color(0xFFFF7B72), 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.accentDark,
        disabledBackgroundColor: AppColors.surfaceHigh,
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 16,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.accent,
        side: const BorderSide(color: AppColors.accent, width: 1.4),
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.accent.withValues(alpha: 0.25),
      checkmarkColor: AppColors.accent,
      labelStyle: const TextStyle(color: AppColors.text),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.accentDark,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.surfaceHigh,
      contentTextStyle: const TextStyle(color: AppColors.text, fontSize: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: AppColors.accent,
      textColor: AppColors.text,
      subtitleTextStyle: TextStyle(color: AppColors.muted, fontSize: 14),
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
    progressIndicatorTheme:
        const ProgressIndicatorThemeData(color: AppColors.accent),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
  );
}
