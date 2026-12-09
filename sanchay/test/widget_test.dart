
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanchay/main.dart';
import 'package:sanchay/core/database/app_database.dart';
import 'package:sanchay/core/database/database_initializer.dart';
import 'package:sanchay/core/di/service_locator.dart';

void main() {
  late AppDatabase database;

  setUp(() async {
    await getIt.reset();

    database = AppDatabase.forTesting(NativeDatabase.memory());

    final initializer = DatabaseInitializer(database);
    await initializer.initialize();

    setupDependencies(database);
  });

  tearDown(() async {
    await getIt.reset();
    await database.close();
  });

  testWidgets('Sanchay app renders successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const SanchayApp());

    expect(find.byType(SanchayApp), findsOneWidget);
  });
}
