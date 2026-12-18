import 'package:flutter/material.dart';

enum CivicStatus {
  active,
  closingSoon,
  closed,
  planned,
  inProgress,
  resolved,
}

extension CivicStatusX on CivicStatus {
  String get label => switch (this) {
        CivicStatus.active => 'Active',
        CivicStatus.closingSoon => 'Closing Soon',
        CivicStatus.closed => 'Closed',
        CivicStatus.planned => 'Planned',
        CivicStatus.inProgress => 'In Progress',
        CivicStatus.resolved => 'Resolved',
      };
}

abstract final class AppThemeTokens {
  static const Color civicBlue = Color(0xFF145A7A);
  static const Color civicBlueDark = Color(0xFF8ED6F2);
  static const Color communityGreen = Color(0xFF2E7D6F);
  static const Color communityGreenDark = Color(0xFF8FE0CC);
  static const Color civicClay = Color(0xFF8B5E3C);
  static const Color civicClayDark = Color(0xFFE8B892);

  static const Color lightSurface = Color(0xFFF7FAFC);
  static const Color lightSurfaceAlt = Color(0xFFEEF3F7);
  static const Color lightOutline = Color(0xFFCBD5E1);
  static const Color darkSurface = Color(0xFF0F1720);
  static const Color darkSurfaceAlt = Color(0xFF17212C);
  static const Color darkOutline = Color(0xFF3F4C5A);
}

class StatusPalette {
  const StatusPalette({
    required this.lightForeground,
    required this.lightContainer,
    required this.darkForeground,
    required this.darkContainer,
  });

  final Color lightForeground;
  final Color lightContainer;
  final Color darkForeground;
  final Color darkContainer;

  Color foreground(Brightness brightness) => brightness == Brightness.dark
      ? darkForeground
      : lightForeground;

  Color container(Brightness brightness) =>
      brightness == Brightness.dark ? darkContainer : lightContainer;
}

abstract final class AppStatusPalette {
  static const StatusPalette active = StatusPalette(
    lightForeground: Color(0xFF1B6E45),
    lightContainer: Color(0xFFDDF3E5),
    darkForeground: Color(0xFF8ED9A9),
    darkContainer: Color(0xFF153A27),
  );

  static const StatusPalette closingSoon = StatusPalette(
    lightForeground: Color(0xFF9A5B00),
    lightContainer: Color(0xFFFFEBC7),
    darkForeground: Color(0xFFFFCE7A),
    darkContainer: Color(0xFF49330C),
  );

  static const StatusPalette closed = StatusPalette(
    lightForeground: Color(0xFF52616C),
    lightContainer: Color(0xFFE7ECF0),
    darkForeground: Color(0xFFB7C4CD),
    darkContainer: Color(0xFF27333D),
  );

  static const StatusPalette planned = StatusPalette(
    lightForeground: Color(0xFF5B4BB7),
    lightContainer: Color(0xFFE8E3FA),
    darkForeground: Color(0xFFC3B8FF),
    darkContainer: Color(0xFF2E2854),
  );

  static const StatusPalette inProgress = StatusPalette(
    lightForeground: Color(0xFF145A7A),
    lightContainer: Color(0xFFD9EEF8),
    darkForeground: Color(0xFF8ED6F2),
    darkContainer: Color(0xFF143F53),
  );

  static const StatusPalette resolved = StatusPalette(
    lightForeground: Color(0xFF1F7468),
    lightContainer: Color(0xFFD9F1EC),
    darkForeground: Color(0xFF92DFD0),
    darkContainer: Color(0xFF15463E),
  );

  static StatusPalette forStatus(CivicStatus status) => switch (status) {
        CivicStatus.active => active,
        CivicStatus.closingSoon => closingSoon,
        CivicStatus.closed => closed,
        CivicStatus.planned => planned,
        CivicStatus.inProgress => inProgress,
        CivicStatus.resolved => resolved,
      };
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static TextTheme typography(Brightness brightness) {
    final base = brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;

    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 57,
        height: 64 / 57,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 28,
        height: 36 / 28,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.bodyLarge?.copyWith(fontSize: 16, height: 24 / 16),
      bodyMedium: base.bodyMedium?.copyWith(fontSize: 14, height: 20 / 14),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        height: 16 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  static Color statusColor(CivicStatus status, Brightness brightness) =>
      AppStatusPalette.forStatus(status).foreground(brightness);

  static Color statusContainerColor(
          CivicStatus status, Brightness brightness) =>
      AppStatusPalette.forStatus(status).container(brightness);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final seed = ColorScheme.fromSeed(
      seedColor: AppThemeTokens.civicBlue,
      brightness: brightness,
    );

    final colorScheme = seed.copyWith(
      primary: isDark ? AppThemeTokens.civicBlueDark : AppThemeTokens.civicBlue,
      onPrimary: isDark ? const Color(0xFF0B3344) : Colors.white,
      primaryContainer:
          isDark ? const Color(0xFF14475D) : const Color(0xFFD3ECF7),
      onPrimaryContainer:
          isDark ? const Color(0xFFD3ECF7) : const Color(0xFF0C3B50),
      secondary: isDark
          ? AppThemeTokens.communityGreenDark
          : AppThemeTokens.communityGreen,
      onSecondary: isDark ? const Color(0xFF0D3F36) : Colors.white,
      secondaryContainer:
          isDark ? const Color(0xFF155448) : const Color(0xFFD6F1E8),
      onSecondaryContainer:
          isDark ? const Color(0xFFD6F1E8) : const Color(0xFF0F4A40),
      tertiary: isDark ? AppThemeTokens.civicClayDark : AppThemeTokens.civicClay,
      onTertiary: isDark ? const Color(0xFF4A2E1A) : Colors.white,
      tertiaryContainer:
          isDark ? const Color(0xFF5B3B25) : const Color(0xFFF5E3D4),
      onTertiaryContainer:
          isDark ? const Color(0xFFF5E3D4) : const Color(0xFF4A2E1A),
      surface: isDark
          ? AppThemeTokens.darkSurface
          : AppThemeTokens.lightSurface,
      onSurface: isDark ? const Color(0xFFE6EDF3) : const Color(0xFF17212C),
      surfaceTint: isDark ? AppThemeTokens.civicBlueDark : AppThemeTokens.civicBlue,
      outline: isDark
          ? AppThemeTokens.darkOutline
          : AppThemeTokens.lightOutline,
    );

    final textTheme = typography(brightness);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: isDark
          ? AppThemeTokens.darkSurface
          : AppThemeTokens.lightSurface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        backgroundColor: isDark
          ? AppThemeTokens.darkSurface
          : AppThemeTokens.lightSurface,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: isDark ? AppThemeTokens.darkSurfaceAlt : Colors.white,
        surfaceTintColor: Colors.transparent,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outline.withOpacity(0.35)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.secondaryContainer,
        disabledColor: colorScheme.surface.withOpacity(0.6),
        selectedColor: colorScheme.primaryContainer,
        secondarySelectedColor: colorScheme.tertiaryContainer,
        labelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onSecondaryContainer,
        ),
        secondaryLabelStyle: textTheme.labelLarge?.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        side: BorderSide(color: colorScheme.outline.withOpacity(0.3)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
          ? AppThemeTokens.darkSurfaceAlt
          : AppThemeTokens.lightSurfaceAlt,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withOpacity(0.6),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outline.withOpacity(0.6)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          side: BorderSide(color: colorScheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colorScheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        elevation: 0,
        backgroundColor: isDark
          ? AppThemeTokens.darkSurfaceAlt
          : AppThemeTokens.lightSurfaceAlt,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outline.withOpacity(0.35),
        space: 1,
        thickness: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.primary,
        titleTextStyle: textTheme.titleMedium?.copyWith(
          color: colorScheme.onSurface,
        ),
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface.withOpacity(0.7),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
