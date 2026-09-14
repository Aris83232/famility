import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router/app_router.dart';
import '../../application/providers/service_providers.dart';

import '../../domain/entities/family.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late Future<List<Family>> _familiesFuture;

  @override
  void initState() {
    super.initState();
    _loadFamilies();
  }

  void _loadFamilies() {
    _familiesFuture = ref.read(getFamiliesProvider).execute();
  }

  Future<void> _refreshFamilies() async {
    setState(() {
      _loadFamilies();
    });

    await _familiesFuture;
  }

  Future<void> _openCreateFamily() async {
    final created = await Navigator.of(context).pushNamed(
      AppRouter.createFamily,
    );

    if (!mounted) return;

    if (created == true) {
      await _refreshFamilies();
    }
  }

  Future<void> _openFamily(String familyId) async {
    await Navigator.of(context).pushNamed(
      AppRouter.family,
      arguments: familyId,
    );

    if (!mounted) return;

    await _refreshFamilies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Famility'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _refreshFamilies,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _familiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _ErrorState(
              message: 'Unable to load families.',
              error: snapshot.error,
              onRetry: _refreshFamilies,
            );
          }

          final families = snapshot.data ?? [];

          if (families.isEmpty) {
            return _EmptyFamilyState(
              onCreateFamily: _openCreateFamily,
            );
          }

          return RefreshIndicator(
            onRefresh: _refreshFamilies,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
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
                      subtitle: const Text('Open family tree'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _openFamily(family.id),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateFamily,
        icon: const Icon(Icons.add),
        label: const Text('Create Family'),
      ),
    );
  }
}

class _EmptyFamilyState extends StatelessWidget {
  final VoidCallback onCreateFamily;

  const _EmptyFamilyState({
    required this.onCreateFamily,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.family_restroom,
              size: 72,
            ),
            const SizedBox(height: 24),
            Text(
              'No Families Yet',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your first family to start building your family tree.',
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

class _ErrorState extends StatelessWidget {
  final String message;
  final Object? error;
  final Future<void> Function() onRetry;

  const _ErrorState({
    required this.message,
    required this.error,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 56,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (error != null) ...[
              const SizedBox(height: 8),
              Text(
                '$error',
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}