import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/design/design_config.dart';
import '../../generated/design/design_tokens.dart';
import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light([DesignConfig? runtime]) {
    final design = runtime ?? DesignConfig.current;
    final primary = design.primary;
    final secondary = design.secondary;
    final background = design.background;
    final surface = design.surface;
    final textPrimary = design.textPrimary;
    final textSecondary = design.textSecondary;
    final border = design.border;
    final fontFamily = design.fontFamily;

    final base = ThemeData(
      brightness: Brightness.light,
      useMaterial3: true,
      fontFamily: fontFamily,
    );

    TextStyle withFont(TextStyle style) => style.copyWith(fontFamily: fontFamily);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
      ),
      colorScheme: ColorScheme.light(
        primary: primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: primary.withValues(alpha: .15),
        onPrimaryContainer: textPrimary,
        secondary: secondary,
        onSecondary: AppColors.onPrimary,
        secondaryContainer: primary.withValues(alpha: .15),
        onSecondaryContainer: textPrimary,
        surface: surface,
        onSurface: textPrimary,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: primary.withValues(alpha: .15),
        secondarySelectedColor: primary.withValues(alpha: .15),
        checkmarkColor: primary,
        shape: const StadiumBorder(),
        side: BorderSide(color: border),
        labelStyle: TextStyle(color: textPrimary, fontFamily: fontFamily),
        secondaryLabelStyle: TextStyle(
          color: textPrimary,
          fontFamily: fontFamily,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      textTheme: base.textTheme
          .apply(bodyColor: textPrimary, displayColor: textPrimary)
          .copyWith(
            displayLarge: withFont(DesignTypography.displayLarge),
            headlineLarge: withFont(DesignTypography.headlineLarge),
            headlineMedium: withFont(DesignTypography.headlineMedium),
            titleLarge: withFont(DesignTypography.titleLarge),
            titleMedium: withFont(DesignTypography.titleMedium),
            bodyLarge: withFont(DesignTypography.bodyLarge),
            bodyMedium: withFont(DesignTypography.bodyMedium),
            labelLarge: withFont(DesignTypography.labelLarge),
            labelMedium: withFont(DesignTypography.labelMedium),
          ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: textSecondary,
          textStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: fontFamily,
          ),
        ),
      ),
      dividerColor: border,
      cardColor: surface,
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          fontFamily: fontFamily,
        ),
        contentTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 16,
          height: 1.4,
          fontFamily: fontFamily,
        ),
      ),
    );
  }

  static ThemeData dark([DesignConfig? runtime]) {
    final design = runtime ?? DesignConfig.current;
    final fontFamily = design.fontFamily;
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      fontFamily: fontFamily,
    );
    final textPrimary = DesignDarkColors.textPrimary;
    final textSecondary = DesignDarkColors.textSecondary;
    final background = DesignDarkColors.background;
    final surface = DesignDarkColors.surface;
    final border = DesignDarkColors.border;

    TextStyle withFont(TextStyle style) => style.copyWith(fontFamily: fontFamily);

    return base.copyWith(
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
      ),
      colorScheme: ColorScheme.dark(
        primary: DesignColors.primary,
        onPrimary: DesignColors.onPrimary,
        primaryContainer: DesignColors.primary.withValues(alpha: .22),
        onPrimaryContainer: textPrimary,
        secondary: DesignColors.secondary,
        onSecondary: DesignColors.onPrimary,
        secondaryContainer: DesignColors.primary.withValues(alpha: .22),
        onSecondaryContainer: textPrimary,
        surface: surface,
        onSurface: textPrimary,
      ),
      textTheme: base.textTheme
          .apply(bodyColor: textPrimary, displayColor: textPrimary)
          .copyWith(
            displayLarge: withFont(DesignTypography.displayLarge),
            headlineLarge: withFont(DesignTypography.headlineLarge),
            headlineMedium: withFont(DesignTypography.headlineMedium),
            titleLarge: withFont(DesignTypography.titleLarge),
            titleMedium: withFont(DesignTypography.titleMedium),
            bodyLarge: withFont(DesignTypography.bodyLarge),
            bodyMedium: withFont(DesignTypography.bodyMedium),
            labelLarge: withFont(DesignTypography.labelLarge),
            labelMedium: withFont(DesignTypography.labelMedium),
          ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DesignColors.primary,
          textStyle: TextStyle(
            fontWeight: FontWeight.w600,
            fontFamily: fontFamily,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
      dividerColor: border,
      cardColor: surface,
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: surface,
        selectedColor: DesignColors.primary.withValues(alpha: .22),
        secondarySelectedColor: DesignColors.primary.withValues(alpha: .22),
        checkmarkColor: DesignColors.primary,
        side: BorderSide(color: border),
        labelStyle: TextStyle(color: textPrimary, fontFamily: fontFamily),
        secondaryLabelStyle: TextStyle(
          color: textPrimary,
          fontFamily: fontFamily,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          fontFamily: fontFamily,
        ),
        contentTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 16,
          height: 1.4,
          fontFamily: fontFamily,
        ),
      ),
    );
  }
}
