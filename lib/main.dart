import 'package:material_ui/material_ui.dart';
import 'package:dayflow/app/app.dart';
import 'package:dayflow/features/profile/data/profile_storage.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final profile = await ProfileStorage().load();
  final start = profile == null ? '/onboarding' : '/today';
  runApp(App(initialLocation: start));
}
