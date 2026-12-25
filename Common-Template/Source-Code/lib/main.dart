import 'package:material_ui/material_ui.dart';
import 'app.dart';
import 'app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = AppController();
  await controller.initialize();
  runApp(RhymesAndRhythmsApp(controller: controller));
}
