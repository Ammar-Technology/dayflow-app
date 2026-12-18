import 'package:dayflow/app/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:dayflow/app/router.dart';

class App extends StatefulWidget {
  const App({super.key, required this.initialLocation});
  final String initialLocation;
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final _router = createRouter(widget.initialLocation);

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}
