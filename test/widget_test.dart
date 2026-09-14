import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart';

import 'package:famility/app/app.dart';
import 'package:famility/application/providers/database_provider.dart';
import 'package:famility/data/database/app_database.dart';

void main() {
  testWidgets('Famility app starts successfully', (tester) async {
    final database = AppDatabase.forTesting(
      NativeDatabase.memory(),
    );

    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
        ],
        child: const FamilityApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Famility'), findsOneWidget);
  });
}