import 'package:dayflow/app/theme/app_tokens.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:ui';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _AppState();
}

class _AppState extends State<OnboardingPage> {
  @override
  Widget build(BuildContext context) {
    final scale = (MediaQuery.sizeOf(context).width / 400).clamp(1.0, 1.5);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(
              sigmaX: 6,
              sigmaY: 6,
              tileMode: TileMode.decal,
            ),
            child: Image.asset(
              'assets/images/background_onboarding.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Container(color: Colors.black.withValues(alpha: 0.35)),
          Positioned(
            top: -50 * scale,
            left: -40 * scale,
            child: Container(
              width: 250 * scale,
              height: 250 * scale,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            top: 200 * scale,
            right: -60 * scale,
            child: Container(
              width: 200 * scale,
              height: 200 * scale,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: -90 * scale,
            left: 40 * scale,
            child: Container(
              width: 250 * scale,
              height: 250 * scale,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Center(
            child: Container(
              width: 320 * scale,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              ),
              child: Row(
                spacing: 12,
                children: [
                  Image.asset(
                    'assets/images/app_logo.png',
                    fit: BoxFit.cover,
                    width: 40 * scale,
                    height: 40 * scale,
                  ),
                  Text(
                    'Set up your account',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontSize: 16 * scale,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
