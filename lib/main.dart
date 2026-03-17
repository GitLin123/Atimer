import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/app/router.dart';
import 'src/data/hive/hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();

  runApp(const ProviderScope(child: DefenseTimerApp()));
}

class DefenseTimerApp extends StatelessWidget {
  const DefenseTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B5E20)),
      useMaterial3: true,
    );

    return MaterialApp.router(
      title: '答辩计时器 Pro',
      theme: theme,
      routerConfig: createRouter(),
    );
  }
}
