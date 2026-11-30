import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Palet warna aplikasi: hijau tua dengan aksen emas.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF0B4A36);
  static const Color primaryDark = Color(0xFF063526);
  static const Color primaryLight = Color(0xFF1F7A5A);
  static const Color gold = Color(0xFFE3A82B);
  static const Color ink = Color(0xFF16231D);
  static const Color background = Color(0xFFF6F8F7);
  static const Color border = Color(0xFFE3EAE6);
  static const Color mint = Color(0xFFEAF3EF);

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryLight, primary, primaryDark],
  );
}

/// Gaya teks judul (serif) agar tampil elegan.
class AppText {
  AppText._();

  static const String serifFamily = 'Georgia';
  static const List<String> serifFallback = [
    'Times New Roman',
    'Noto Serif',
    'serif',
  ];

  static TextStyle serif({
    double size = 20,
    Color color = AppColors.primary,
    FontWeight weight = FontWeight.bold,
  }) {
    return TextStyle(
      fontFamily: serifFamily,
      fontFamilyFallback: serifFallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.2,
    );
  }
}

/// Judul bagian dengan garis emas kecil di bawahnya.
class SectionTitle extends StatelessWidget {
  final String title;

  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppText.serif(size: 20)),
        const SizedBox(height: 6),
        Container(
          width: 36,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }
}

/// Ikon bulat berbingkai hijau (dipakai pada menu dan statistik).
class RingIcon extends StatelessWidget {
  final IconData icon;
  final double size;

  const RingIcon({super.key, required this.icon, this.size = 52});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.mint,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.primary, width: 1.4),
      ),
      child: Icon(icon, size: size * 0.5, color: AppColors.primary),
    );
  }
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    secondary: AppColors.gold,
    onSecondary: AppColors.ink,
    surface: Colors.white,
  );

  final base = ThemeData(useMaterial3: true, colorScheme: scheme).textTheme;
  TextStyle? serifOf(TextStyle? s) => s?.copyWith(
        fontFamily: AppText.serifFamily,
        fontFamilyFallback: AppText.serifFallback,
        fontWeight: FontWeight.bold,
      );
  final textTheme = base
      .copyWith(
        headlineMedium: serifOf(base.headlineMedium),
        headlineSmall: serifOf(base.headlineSmall),
        titleLarge: serifOf(base.titleLarge),
      )
      .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);

  OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: textTheme,
    scaffoldBackgroundColor: AppColors.background,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: Colors.black26,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      iconTheme: const IconThemeData(color: AppColors.primary),
      titleTextStyle: AppText.serif(size: 20),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shadowColor: const Color(0x14000000),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: inputBorder(const Color(0xFFD3DDD8)),
      enabledBorder: inputBorder(const Color(0xFFD3DDD8)),
      focusedBorder: inputBorder(AppColors.primary, 2),
      errorBorder: inputBorder(Colors.red.shade400),
      focusedErrorBorder: inputBorder(Colors.red.shade400, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(64, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.4,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        side: const BorderSide(color: AppColors.primary),
        minimumSize: const Size(64, 46),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.primary),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFFD7EBE2),
      checkmarkColor: AppColors.primary,
      side: const BorderSide(color: Color(0xFFCFE0D8)),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.gold,
      foregroundColor: AppColors.ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primaryDark,
      contentTextStyle: const TextStyle(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    listTileTheme: const ListTileThemeData(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    ),
    dividerTheme: const DividerThemeData(color: AppColors.border),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}
