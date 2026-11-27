import 'package:material_ui/material_ui.dart';

abstract final class AppTokens {
  // Spacing follows a 4 px grid and an 8 px layout rhythm.
  static const double grid = 4;
  static const double rhythm = 8;
  static const double gutterXs = 4;
  static const double gutterSm = 8;
  static const double gutterMd = 12;
  static const double gutterLg = 16;
  static const double gutterXl = 24;
  static const double section = 32;
  static const double pageMargin = 20;
  static const double compactPageMargin = 16;

  // Responsive breakpoints and layout dimensions.
  static const double compactMaxWidth = 600;
  static const double mediumMinWidth = 600;
  static const double mediumMaxWidth = 839;
  static const double expandedMinWidth = 840;
  static const double expandedMaxWidth = 1199;
  static const double largeMinWidth = 1200;
  static const double largeMaxWidth = 1599;
  static const double extraLargeMinWidth = 1600;
  static const double bottomNavigationHeight = 64;
  static const double navigationRailWidth = 72;
  static const double mediumContentMaxWidth = 720;
  static const double taskDetailsSidePanelWidth = 360;
  static const double sidebarWidth = 240;
  static const double readingColumnMaxWidth = 760;
  static const double inspectorPanelWidth = 380;
  static const int weeklyCalendarColumns = 7;

  // Corner radii: compact controls through full circular elements.
  static const double radiusXs = 4;
  static const double radiusSm = 6;
  static const double radius = 8;
  static const double radiusMd = 10;
  static const double radiusLg = 12;
  static const double radiusXl = 16;
  static const double radiusFull = 9999;

  // Hairline borders and restrained overlay shadow metrics.
  static const double hairlineWidth = 1;
  static const double lightOverlayShadowOffsetY = 4;
  static const double lightOverlayShadowBlur = 16;
  static const double lightOverlayShadowOpacity = 0.08;
  static const double darkOverlayShadowOffsetY = 8;
  static const double darkOverlayShadowBlur = 24;
  static const double darkOverlayShadowOpacity = 0.45;

  // Interaction, surface, and undo motion timings and curves.
  static const Duration motionFast = Duration(milliseconds: 150);
  static const Duration motionStandard = Duration(milliseconds: 250);
  static const Duration motionSlow = Duration(milliseconds: 400);
  static const Duration undoDuration = Duration(seconds: 5);
  static const Curve motionFastCurve = Cubic(0.2, 0, 0, 1);
  static const Curve motionStandardCurve = Cubic(0.2, 0, 0, 1);
  static const Curve motionSlowCurve = Cubic(0.22, 1, 0.36, 1);
}
