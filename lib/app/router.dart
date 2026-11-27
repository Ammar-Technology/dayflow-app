import 'package:dayflow/features/calendar/presentation/upcoming_page.dart';
import 'package:dayflow/features/onboarding/presentation/onboarding_page.dart';
import 'package:dayflow/features/settings/presentation/settings_page.dart';
import 'package:dayflow/features/tasks/presentation/task_detail_page.dart';
import 'package:dayflow/features/tasks/presentation/today_page.dart';
import 'package:go_router/go_router.dart';

GoRouter createRouter() {
  return GoRouter(
    initialLocation: '/today',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(
        path: '/today', 
        builder: (context, state) => const TodayPage()
      ),
      GoRoute(
        path: '/upcoming',
        builder: (context, state) => const UpcomingPage(),
      ),
      GoRoute(
        path: '/task/:id',
        // TODO(phase-3): pass state.pathParameters['id'] to TaskDetailPage.
        // and load the task from the database. The id is currently ignored.
        builder: (context, state) => const TaskDetailPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
}