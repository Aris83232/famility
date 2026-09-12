import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';

/// Provides the application's single AppDatabase instance.
///
/// The concrete database is created in main() and supplied through
/// ProviderScope overrides. This keeps database lifecycle management
/// outside the presentation layer.
final databaseProvider = Provider<AppDatabase>((ref) {
  throw StateError(
    'databaseProvider must be overridden before the application starts.',
  );
});
