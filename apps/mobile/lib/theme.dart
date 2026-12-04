// apps/mobile/lib/theme.dart
// Tema "Sky Café": biru muda + putih sebagai dasar, biru tua untuk aksen & teks penting.
// Bentuk serba membulat (kartu 20px, tombol pil) + font Nunito agar terasa ramah dan sedikit imut.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const kFont = 'Nunito';

class AppColors {
  // Biru tua — header, judul, angka penting.
  static const navy = Color(0xFF1E3A8A);
  static const navyDeep = Color(0xFF172554);

  // Biru utama — tombol & aksen (teks putih di atasnya tetap kontras).
  static const primary = Color(0xFF2563EB);
  static const primaryDark = navy;

  // Biru muda — latar lembut, chip, highlight.
  static const sky = Color(0xFF38BDF8);
  static const skyLight = Color(0xFF7DD3FC);
  static const skySoft = Color(0xFFE0F2FE);
  static const primarySoft = Color(0xFFDBEAFE);
  static const background = Color(0xFFF3F9FF);
  static const surface = Colors.white;
  static const border = Color(0xFFDCEBFB);
  static const hairline = Color(0xFFEAF3FF);

  static const text = Color(0xFF1E2A4A);
  static const muted = Color(0xFF64748B);

  static const success = Color(0xFF059669);
  static const successSoft = Color(0xFFD1FAE5);
  static const warning = Color(0xFFD97706);
  static const warningSoft = Color(0xFFFEF3C7);
  static const danger = Color(0xFFE11D48);
  static const dangerSoft = Color(0xFFFFE4E6);
  static const info = primary;

  // Variasi pastel untuk kartu aksi cepat.
  static const pastelSky = Color(0xFFE0F2FE);
  static const pastelIndigo = Color(0xFFE0E7FF);
  static const pastelBlue = Color(0xFFDBEAFE);
  static const pastelCyan = Color(0xFFCFFAFE);
}

class AppGradients {
  /// Biru tua → biru: header & tombol utama yang menonjol.
  static const header = LinearGradient(
    colors: [AppColors.navy, AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Biru → biru muda: aksen ceria (badge, tombol +, bar grafik).
  static const bright = LinearGradient(
    colors: [AppColors.primary, AppColors.sky],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Latar kotak emoji menu.
  static const pastel = LinearGradient(
    colors: [AppColors.skySoft, AppColors.primarySoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppShadows {
  static const soft = [BoxShadow(color: Color(0x1A2563EB), blurRadius: 18, offset: Offset(0, 6))];
  static const lifted = [BoxShadow(color: Color(0x332563EB), blurRadius: 24, offset: Offset(0, 10))];
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.sky,
    surface: AppColors.surface,
    error: AppColors.danger,
  );
  OutlineInputBorder outline(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color, width: width),
      );
  const button = TextStyle(fontFamily: kFont, fontSize: 16, fontWeight: FontWeight.w800);

  final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: kFont);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.navy),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.navy,
      foregroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: TextStyle(fontFamily: kFont, fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: outline(AppColors.border),
      enabledBorder: outline(AppColors.border),
      focusedBorder: outline(AppColors.primary, 2),
      errorBorder: outline(AppColors.danger),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      hintStyle: const TextStyle(fontFamily: kFont, color: AppColors.muted),
      labelStyle: const TextStyle(fontFamily: kFont, color: AppColors.muted, fontWeight: FontWeight.w600),
      prefixIconColor: AppColors.primary,
      suffixIconColor: AppColors.muted,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primarySoft,
        disabledForegroundColor: AppColors.muted,
        minimumSize: const Size(64, 52),
        shape: const StadiumBorder(),
        textStyle: button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(64, 52),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.primary, width: 1.5),
        textStyle: button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        textStyle: const TextStyle(fontFamily: kFont, fontWeight: FontWeight.w800),
      ),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 3,
      shadowColor: Color(0x332563EB),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: AppColors.hairline),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary,
      disabledColor: AppColors.skySoft,
      side: BorderSide(color: AppColors.border),
      shape: StadiumBorder(),
      showCheckmark: false,
      labelStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, color: AppColors.navy),
      secondaryLabelStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w800, color: Colors.white),
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.primary : Colors.white,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : AppColors.navy,
        ),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.border)),
        textStyle: const WidgetStatePropertyAll(TextStyle(fontFamily: kFont, fontWeight: FontWeight.w800)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.skySoft,
      indicatorShape: const StadiumBorder(),
      elevation: 0,
      height: 70,
      iconTheme: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? const IconThemeData(color: AppColors.navy, size: 26)
            : const IconThemeData(color: AppColors.muted, size: 24),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? const TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.navy)
            : const TextStyle(fontFamily: kFont, fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(28))),
      titleTextStyle: TextStyle(fontFamily: kFont, fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.navy),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      dragHandleColor: AppColors.skyLight,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      contentTextStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, color: Colors.white),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.skySoft,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.hairline, thickness: 1),
    badgeTheme: const BadgeThemeData(
      backgroundColor: Color(0xFFF43F5E),
      textStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w900, fontSize: 11),
    ),
  );
}
