import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/app_initializer.dart';
import 'providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = await AppInitializer.bootstrap();
  runApp(
    MultiProvider(
      providers: AppProviders.build(services),
      child: const NextStepApp(),
    ),
  );
}
