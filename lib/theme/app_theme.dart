import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Design system — PVAI Sem Dor (mockup escuro do plano).
class AppTheme {
  // Marca
  static const brand = Color(0xFF4C7BF0);
  static const brandDeep = Color(0xFF1D4ED8);

  // Escuro (referência visual do artefato)
  static const background = Color(0xFF0B0B0B);
  static const surface = Color(0xFF171717);
  static const surfaceElevated = Color(0xFF222222);
  static const ink = Color(0xFFF5F5F3);
  static const neutral = Color(0xFF9A9893);
  static const border = Color(0xFF2C2C2C);

  // Semânticas
  static const stable = Color(0xFF2F7D57);
  static const attention = Color(0xFFD4A017);
  static const intensePain = Color(0xFFE07070);
  static const danger = Color(0xFFE07070);
  static const success = Color(0xFF2F7D57);

  // Aliases legado
  static const primary = brand;
  static const primaryBlue = brand;
  static const primaryDark = Color(0xFF0B0B0B);
  static const primaryLight = Color(0xFF6B93F5);
  static const primarySoft = Color(0xFF1A2744);
  static const primaryMuted = Color(0xFF6B6A66);
  static const accentPurple = Color(0xFF5B4B8A);
  static const lightBlue = primaryLight;
  static const logoBackground = background;
  static const backgroundGray = Color(0xFF111111);
  static const backgroundDark = background;
  static const surfaceDark = surface;
  static const surfaceCard = surface;
  static const inkOnDark = ink;
  static const neutralOnDark = neutral;
  static const inputFill = Color(0xFF1E1E1E);
  static const textPrimary = ink;
  static const textSecondary = neutral;
  static const textMuted = Color(0xFF6B6A66);
  static const textOnLight = Color(0xFF0B0B0B);
  static const errorText = intensePain;
  static const devBadge = brand;

  static const cardRadius = 16.0;
  static const fieldRadius = 12.0;
  static const minTouch = 48.0;

  static const gradientHeader = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4C7BF0), Color(0xFF1D4ED8)],
  );

  static const gradientBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0B0B0B), Color(0xFF111111)],
  );

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.35),
      blurRadius: 18,
      offset: const Offset(0, 8),
    ),
  ];

  static BoxDecoration get formCardDecoration => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(cardRadius),
        border: Border.all(color: border),
      );

  static TextStyle displayStyle({Color? color, double size = 30}) => TextStyle(
        fontFamily: 'Georgia',
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1.1,
        color: color ?? ink,
        letterSpacing: -0.5,
      );

  static TextStyle titleStyle({Color? color, double size = 20}) => TextStyle(
        fontFamily: 'Georgia',
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1.2,
        color: color ?? ink,
        letterSpacing: -0.2,
      );

  static TextStyle bodyStyle({Color? color, double size = 15}) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: color ?? ink,
      );

  static TextStyle labelStyle({Color? color}) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        height: 1.3,
        letterSpacing: 0.8,
        color: color ?? neutral,
      );

  static TextStyle dataStyle({Color? color, double size = 14}) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.2,
        color: color ?? ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  static ThemeData get light => dark;

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: brandDeep,
      brightness: Brightness.dark,
      primary: brand,
      surface: surface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme.copyWith(
        primary: brand,
        surface: surface,
        onSurface: ink,
        error: intensePain,
      ),
      scaffoldBackgroundColor: background,
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          fontFamily: 'Georgia',
          fontSize: 22,
          fontWeight: FontWeight.w500,
          color: ink,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: background,
        indicatorColor: brand.withValues(alpha: 0.18),
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? brand : neutral,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(size: 22, color: selected ? brand : neutral);
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(minTouch, 52),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: brand,
          foregroundColor: Colors.white,
          minimumSize: const Size(minTouch, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: const BorderSide(color: border, width: 1.2),
          minimumSize: const Size(minTouch, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(fieldRadius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: brand),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: brand, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
          borderSide: const BorderSide(color: intensePain, width: 1.5),
        ),
        hintStyle: const TextStyle(color: textMuted),
        errorStyle: const TextStyle(
          color: intensePain,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: brand.withValues(alpha: 0.22),
        labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w600),
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      dividerTheme: const DividerThemeData(color: border),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surfaceElevated,
        contentTextStyle: const TextStyle(color: ink),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(fieldRadius),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: border),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: intensePain,
        inactiveTrackColor: border,
        thumbColor: intensePain,
        overlayColor: intensePain.withValues(alpha: 0.15),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: brand,
        linearTrackColor: border,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }
}
