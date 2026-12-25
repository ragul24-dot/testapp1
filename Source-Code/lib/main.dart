import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';

void main() {
  final config = AppConfig.fromEnvironment();
  runApp(FindoraApp(config: config));
}
