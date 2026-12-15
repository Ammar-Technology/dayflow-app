import 'package:dayflow/app/theme/app_colors.dart';
import 'package:dayflow/app/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,

    // Primary colors.
    primary: AppColors.lightPrimary,
    onPrimary: AppColors.lightOnPrimary,
    primaryContainer: AppColors.lightPrimaryContainer,
    onPrimaryContainer: AppColors.lightOnPrimaryContainer,

    // Secondary colors.
    secondary: AppColors.lightSecondary,
    onSecondary: AppColors.lightOnSecondary,
    secondaryContainer: AppColors.lightSecondaryContainer,
    onSecondaryContainer: AppColors.lightOnSecondaryContainer,

    // Tertiary colors.
    tertiary: AppColors.lightTertiary,
    onTertiary: AppColors.lightOnTertiary,
    tertiaryContainer: AppColors.lightTertiaryContainer,
    onTertiaryContainer: AppColors.lightOnTertiaryContainer,

    // Error colors.
    error: AppColors.lightError,
    onError: AppColors.lightOnError,
    errorContainer: AppColors.lightErrorContainer,
    onErrorContainer: AppColors.lightOnErrorContainer,

    // Surface, text, and outline colors.
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightOnSurface,
    onSurfaceVariant: AppColors.lightOnSurfaceVariant,
    outline: AppColors.lightOutline,
    outlineVariant: AppColors.lightOutlineVariant,

    // Elevation and overlay colors.
    shadow: AppColors.lightShadow,
    scrim: AppColors.lightScrim,

    // Inverse colors and surface tint.
    inverseSurface: AppColors.lightInverseSurface,
    onInverseSurface: AppColors.lightOnInverseSurface,
    inversePrimary: AppColors.lightInversePrimary,
    surfaceTint: AppColors.lightSurfaceTint,

    // Fixed primary colors.
    primaryFixed: AppColors.lightPrimaryFixed,
    primaryFixedDim: AppColors.lightPrimaryFixedDim,
    onPrimaryFixed: AppColors.lightOnPrimaryFixed,
    onPrimaryFixedVariant: AppColors.lightOnPrimaryFixedVariant,

    // Fixed secondary colors.
    secondaryFixed: AppColors.lightSecondaryFixed,
    secondaryFixedDim: AppColors.lightSecondaryFixedDim,
    onSecondaryFixed: AppColors.lightOnSecondaryFixed,
    onSecondaryFixedVariant: AppColors.lightOnSecondaryFixedVariant,

    // Fixed tertiary colors.
    tertiaryFixed: AppColors.lightTertiaryFixed,
    tertiaryFixedDim: AppColors.lightTertiaryFixedDim,
    onTertiaryFixed: AppColors.lightOnTertiaryFixed,
    onTertiaryFixedVariant: AppColors.lightOnTertiaryFixedVariant,

    // Surface elevation hierarchy.
    surfaceDim: AppColors.lightSurfaceDim,
    surfaceBright: AppColors.lightSurfaceBright,
    surfaceContainerLowest: AppColors.lightSurfaceContainerLowest,
    surfaceContainerLow: AppColors.lightSurfaceContainerLow,
    surfaceContainer: AppColors.lightSurfaceContainer,
    surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
    surfaceContainerHighest: AppColors.lightSurfaceContainerHighest,
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,

    // Primary colors.
    primary: AppColors.darkPrimary,
    onPrimary: AppColors.darkOnPrimary,
    primaryContainer: AppColors.darkPrimaryContainer,
    onPrimaryContainer: AppColors.darkOnPrimaryContainer,

    // Secondary colors.
    secondary: AppColors.darkSecondary,
    onSecondary: AppColors.darkOnSecondary,
    secondaryContainer: AppColors.darkSecondaryContainer,
    onSecondaryContainer: AppColors.darkOnSecondaryContainer,

    // Tertiary colors.
    tertiary: AppColors.darkTertiary,
    onTertiary: AppColors.darkOnTertiary,
    tertiaryContainer: AppColors.darkTertiaryContainer,
    onTertiaryContainer: AppColors.darkOnTertiaryContainer,

    // Error colors.
    error: AppColors.darkError,
    onError: AppColors.darkOnError,
    errorContainer: AppColors.darkErrorContainer,
    onErrorContainer: AppColors.darkOnErrorContainer,

    // Surface, text, and outline colors.
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkOnSurface,
    onSurfaceVariant: AppColors.darkOnSurfaceVariant,
    outline: AppColors.darkOutline,
    outlineVariant: AppColors.darkOutlineVariant,

    // Elevation and overlay colors.
    shadow: AppColors.darkShadow,
    scrim: AppColors.darkScrim,

    // Inverse colors and surface tint.
    inverseSurface: AppColors.darkInverseSurface,
    onInverseSurface: AppColors.darkOnInverseSurface,
    inversePrimary: AppColors.darkInversePrimary,
    surfaceTint: AppColors.darkSurfaceTint,

    // Fixed primary colors.
    primaryFixed: AppColors.darkPrimaryFixed,
    primaryFixedDim: AppColors.darkPrimaryFixedDim,
    onPrimaryFixed: AppColors.darkOnPrimaryFixed,
    onPrimaryFixedVariant: AppColors.darkOnPrimaryFixedVariant,

    // Fixed secondary colors.
    secondaryFixed: AppColors.darkSecondaryFixed,
    secondaryFixedDim: AppColors.darkSecondaryFixedDim,
    onSecondaryFixed: AppColors.darkOnSecondaryFixed,
    onSecondaryFixedVariant: AppColors.darkOnSecondaryFixedVariant,

    // Fixed tertiary colors.
    tertiaryFixed: AppColors.darkTertiaryFixed,
    tertiaryFixedDim: AppColors.darkTertiaryFixedDim,
    onTertiaryFixed: AppColors.darkOnTertiaryFixed,
    onTertiaryFixedVariant: AppColors.darkOnTertiaryFixedVariant,

    // Surface elevation hierarchy.
    surfaceDim: AppColors.darkSurfaceDim,
    surfaceBright: AppColors.darkSurfaceBright,
    surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
    surfaceContainerLow: AppColors.darkSurfaceContainerLow,
    surfaceContainer: AppColors.darkSurfaceContainer,
    surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
  );

  static const TextTheme textTheme = TextTheme(
    // Display styles.
    displayLarge: AppTextStyles.displayLarge,
    displayMedium: AppTextStyles.displayMedium,
    displaySmall: AppTextStyles.displaySmall,

    // Headline styles.
    headlineLarge: AppTextStyles.headlineLarge,
    headlineMedium: AppTextStyles.headlineMedium,
    headlineSmall: AppTextStyles.headlineSmall,

    // Title styles.
    titleLarge: AppTextStyles.titleLarge,
    titleMedium: AppTextStyles.titleMedium,
    titleSmall: AppTextStyles.titleSmall,

    // Body styles.
    bodyLarge: AppTextStyles.bodyLarge,
    bodyMedium: AppTextStyles.bodyMedium,
    bodySmall: AppTextStyles.bodySmall,

    // Label styles.
    labelLarge: AppTextStyles.labelLarge,
    labelMedium: AppTextStyles.labelMedium,
    labelSmall: AppTextStyles.labelSmall,
  );

  static ThemeData get light => ThemeData(
    useMaterial3: true,
    colorScheme: lightScheme,
    textTheme: textTheme,
    fontFamily: AppTextStyles.cairo,
  );

  static ThemeData get dark => ThemeData(
    useMaterial3: true,
    colorScheme: darkScheme,
    textTheme: textTheme,
    fontFamily: AppTextStyles.cairo,
  );
}
