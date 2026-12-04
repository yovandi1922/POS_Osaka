// apps/admin/lib/theme.dart
// Tema "Sky Café" — sama dengan aplikasi kasir: biru muda + putih sebagai dasar,
// biru tua untuk sidebar, judul & angka penting. Sudut membulat + font Nunito.
import 'package:flutter/material.dart';

const kFont = 'Nunito';

class AppColors {
  // Biru tua
  static const navy = Color(0xFF1E3A8A);
  static const navyDeep = Color(0xFF172554);

  // Biru utama (tombol & aksen; teks putih di atasnya tetap kontras)
  static const primary = Color(0xFF2563EB);

  // Biru muda
  static const sky = Color(0xFF38BDF8);
  static const skyLight = Color(0xFF7DD3FC);
  static const skyPale = Color(0xFFBFDBFE);
  static const skySoft = Color(0xFFE0F2FE);
  static const primarySoft = Color(0xFFDBEAFE);
  static const background = Color(0xFFF3F9FF);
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
  static const infoSoft = skySoft;

  // Seri grafik (palet tervalidasi): 1 = omset (biru), 2 = pengeluaran (oranye)
  static const revenue = Color(0xFF2A78D6);
  static const expense = Color(0xFFEB6834);
  static const grid = Color(0xFFE6EFFA);
}

class AppGradients {
  /// Biru tua → biru: sidebar, header, tombol utama yang menonjol.
  static const header = LinearGradient(
    colors: [AppColors.navy, AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Biru → biru muda: aksen ceria.
  static const bright = LinearGradient(
    colors: [AppColors.primary, AppColors.sky],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Latar lembut untuk gelembung emoji besar.
  static const pastel = LinearGradient(
    colors: [AppColors.skySoft, AppColors.primarySoft],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Sidebar: biru tua pekat → biru tua.
  static const sidebar = LinearGradient(
    colors: [AppColors.navyDeep, AppColors.navy],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppShadows {
  static const soft = [BoxShadow(color: Color(0x1A2563EB), blurRadius: 18, offset: Offset(0, 6))];
  static const lifted = [BoxShadow(color: Color(0x332563EB), blurRadius: 24, offset: Offset(0, 10))];
}

ThemeData buildTheme() {
  OutlineInputBorder outline(Color color, [double width = 1.2]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  const button = TextStyle(fontFamily: kFont, fontWeight: FontWeight.w800);

  final base = ThemeData(
    useMaterial3: true,
    fontFamily: kFont,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.sky,
      surface: Colors.white,
      error: AppColors.danger,
    ),
  );
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.background,
    textTheme: base.textTheme.apply(bodyColor: AppColors.text, displayColor: AppColors.navy),
    inputDecorationTheme: InputDecorationTheme(
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      border: outline(AppColors.border),
      enabledBorder: outline(AppColors.border),
      focusedBorder: outline(AppColors.primary, 2),
      errorBorder: outline(AppColors.danger),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      hintStyle: const TextStyle(fontFamily: kFont, color: AppColors.muted),
      labelStyle: const TextStyle(fontFamily: kFont, color: AppColors.muted, fontWeight: FontWeight.w600),
      prefixIconColor: AppColors.primary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primarySoft,
        disabledForegroundColor: AppColors.muted,
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: const StadiumBorder(),
        textStyle: button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: Colors.white,
        minimumSize: const Size(48, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.border, width: 1.5),
        textStyle: button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.primary, textStyle: button),
    ),
    cardTheme: const CardThemeData(
      color: Colors.white,
      elevation: 1,
      shadowColor: Color(0x262563EB),
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: AppColors.hairline),
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: AppColors.skySoft,
      selectedColor: AppColors.primary,
      side: BorderSide.none,
      shape: StadiumBorder(),
      showCheckmark: false,
      labelStyle: TextStyle(fontFamily: kFont, fontWeight: FontWeight.w700, color: AppColors.navy),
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
    dataTableTheme: const DataTableThemeData(
      headingTextStyle:
          TextStyle(fontFamily: kFont, fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.navy, letterSpacing: 0.3),
      headingRowColor: WidgetStatePropertyAll(Color(0xFFF0F7FF)),
      dataTextStyle: TextStyle(fontFamily: kFont, fontSize: 14, color: AppColors.text),
      dividerThickness: 1,
    ),
    dividerTheme: const DividerThemeData(color: AppColors.hairline, thickness: 1),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
      titleTextStyle: TextStyle(fontFamily: kFont, fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.navy),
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
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? AppColors.primary : AppColors.skySoft,
      ),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
    ),
    tooltipTheme: const TooltipThemeData(
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.all(Radius.circular(10))),
      textStyle: TextStyle(fontFamily: kFont, color: Colors.white, fontSize: 12),
    ),
  );
}
