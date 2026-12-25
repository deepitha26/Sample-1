import 'package:material_ui/material_ui.dart';
import 'app_state.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/splash/splash_screen.dart';

class RhymesAndRhythmsApp extends StatelessWidget {
  final AppController controller;
  final bool autoNavigateSplash;
  const RhymesAndRhythmsApp({
    super.key,
    required this.controller,
    this.autoNavigateSplash = true,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: controller.prefs.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: SplashScreen(controller: controller, autoNavigate: autoNavigateSplash),
        );
      },
    );
  }
}
