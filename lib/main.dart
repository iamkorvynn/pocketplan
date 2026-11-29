import 'package:material_ui/material_ui.dart';

import 'screens/home_shell.dart';
import 'services/pocket_plan_controller.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final PocketPlanController controller = PocketPlanController();
  await controller.initialize();
  runApp(PocketPlanApp(controller: controller));
}

/// Root Material 3 application widget for PocketPlan.
class PocketPlanApp extends StatelessWidget {
  const PocketPlanApp({
    super.key,
    required this.controller,
  });

  final PocketPlanController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'PocketPlan',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.settings.themeMode,
          home: HomeShell(controller: controller),
        );
      },
    );
  }
}
