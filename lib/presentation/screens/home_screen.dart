import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../../application/providers/service_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _openCreateFamily(BuildContext context) async {
    final created = await Navigator.of(context)
        .pushNamed(AppRouter.createFamily);

    if (created == true && context.mounted) {
      // The HomeScreen is rebuilt through the stateful loader below.
      // Returning to this screen triggers a fresh database read.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Famility')),
      body: FutureBuilder(
        future: ref.read(getFamiliesProvider).execute(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load families.\n\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final families = snapshot.data ?? [];

          if (families.isEmpty) {
            return _EmptyFamilyState(
              onCreateFamily: () => _openCreateFamily(context),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                'Your Families',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              for (final family in families)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.family_restroom),
                    ),
                    title: Text(
                      family.name?.isNotEmpty == true
                          ? family.name!
                          : 'Unnamed Family',
                    ),
                    subtitle: const Text('Family tree'),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateFamily(context),
        icon: const Icon(Icons.add),
        label: const Text('Create Family'),
      ),
    );
  }
}

class _EmptyFamilyState extends StatelessWidget {
  final VoidCallback onCreateFamily;

  const _EmptyFamilyState({required this.onCreateFamily});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.account_tree,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              'Welcome to Famility',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Create your first family tree to get started.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreateFamily,
              icon: const Icon(Icons.add),
              label: const Text('Create Family'),
            ),
          ],
        ),
      ),
    );
  }
}
