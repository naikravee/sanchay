
import 'package:flutter/material.dart';

import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'core/database/app_database.dart';
import 'core/database/database_initializer.dart';
import 'core/di/service_locator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('SANCHAY: Starting database');

  final database = AppDatabase();

  try {
    final databaseInitializer = DatabaseInitializer(database);

    debugPrint('SANCHAY: Initializing database');
    await databaseInitializer.initialize();
    debugPrint('SANCHAY: Database initialized');

    setupDependencies(database);
    debugPrint('SANCHAY: Dependencies registered');

    runApp(const SanchayApp());
    debugPrint('SANCHAY: runApp completed');
  } catch (e, stackTrace) {
    debugPrint('SANCHAY STARTUP ERROR: $e');
    debugPrintStack(stackTrace: stackTrace);
    rethrow;
  }
}

class SanchayApp extends StatelessWidget {
  const SanchayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sanchay',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: AppRouter.router,
    );
  }
}
