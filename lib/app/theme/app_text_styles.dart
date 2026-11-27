import 'package:material_ui/material_ui.dart';

abstract final class AppTextStyles {
  static const String cairo = 'Cairo';

  // Display styles.
  static const TextStyle displayLarge = TextStyle(
    fontFamily: cairo,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 44 / 32,
  );
  static const TextStyle displayMedium = TextStyle(
    fontFamily: cairo,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 38 / 28,
  );
  static const TextStyle displaySmall = TextStyle(
    fontFamily: cairo,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 36 / 26,
  );

  // Headline styles.
  static const TextStyle headlineLarge = TextStyle(
    fontFamily: cairo,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 42 / 32,
  );
  static const TextStyle headlineMedium = TextStyle(
    fontFamily: cairo,
    fontSize: 26,
    fontWeight: FontWeight.w600,
    height: 34 / 26,
  );
  static const TextStyle headlineSmall = TextStyle(
    fontFamily: cairo,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 26 / 18,
  );

  // Title styles.
  static const TextStyle titleLarge = TextStyle(
    fontFamily: cairo,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 26 / 18,
  );
  static const TextStyle titleMedium = TextStyle(
    fontFamily: cairo,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 22 / 15,
  );
  static const TextStyle titleSmall = TextStyle(
    fontFamily: cairo,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );

  // Body styles.
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: cairo,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: cairo,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 21 / 14,
  );
  static const TextStyle bodySmall = TextStyle(
    fontFamily: cairo,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 19 / 13,
  );

  // Label styles.
  static const TextStyle labelLarge = TextStyle(
    fontFamily: cairo,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 20 / 14,
  );
  static const TextStyle labelMedium = TextStyle(
    fontFamily: cairo,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
  static const TextStyle labelSmall = TextStyle(
    fontFamily: cairo,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
}
