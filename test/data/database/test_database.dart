import 'package:drift/native.dart';

import 'package:famility/data/database/app_database.dart';

AppDatabase createTestDatabase() {
  return AppDatabase.forTesting(
    NativeDatabase.memory(),
  );
}