
import 'package:flutter/material.dart';

import 'app/router/app_router.dart';
import 'app/theme/app_theme.dart';
import 'core/database/app_database.dart';
import 'core/database/database_initializer.dart';

late final AppDatabase appDatabase;

void main() async {

  WidgetsFlutterBinding.ensureInitialized();

  appDatabase = AppDatabase();

  final databaseInitializer = DatabaseInitializer(appDatabase);
  await databaseInitializer.initialize();

  runApp(const SanchayApp());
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
