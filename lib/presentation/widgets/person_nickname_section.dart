import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers/person_nickname_providers.dart';
import '../../domain/entities/person_nickname.dart';

class PersonNicknameSection extends ConsumerStatefulWidget {
  final String personId;

  const PersonNicknameSection({super.key, required this.personId});

  @override
  ConsumerState<PersonNicknameSection> createState() =>
      _PersonNicknameSectionState();
}

class _PersonNicknameSectionState extends ConsumerState<PersonNicknameSection> {
  late Future<List<PersonNickname>> _nicknamesFuture;

  @override
  void initState() {
    super.initState();
    _loadNicknames();
  }

  void _loadNicknames() {
    _nicknamesFuture = ref
        .read(personNicknameServiceProvider)
        .getForPerson(widget.personId);
  }

  Future<void> _refreshNicknames() async {
    setState(_loadNicknames);
    await _nicknamesFuture;
  }

  Future<void> _showNicknameDialog({PersonNickname? existing}) async {
    final controller = TextEditingController(text: existing?.nickname ?? '');

    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(existing == null ? 'Add Nickname' : 'Edit Nickname'),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nickname',
              hintText: 'Enter nickname',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              Navigator.of(dialogContext).pop(value);
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(controller.text);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (value == null || value.trim().isEmpty) {
      return;
    }

    final nickname = value.trim();

    try {
      final currentNicknames = await _nicknamesFuture;

      final duplicate = currentNicknames.any(
        (item) =>
            item.id != existing?.id &&
            item.nickname.toLowerCase() == nickname.toLowerCase(),
      );

      if (duplicate) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('This nickname already exists.')),
        );

        return;
      }

      final now = DateTime.now();

      final item = existing == null
          ? PersonNickname(
              id: '${widget.personId}_nickname_${now.microsecondsSinceEpoch}',
              personId: widget.personId,
              nickname: nickname,
              createdAt: now,
              updatedAt: now,
            )
          : existing.copyWith(nickname: nickname, updatedAt: now);

      await ref.read(personNicknameServiceProvider).save(item);

      if (!mounted) return;

      await _refreshNicknames();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to save nickname: $error')),
      );
    }
  }

  Future<void> _deleteNickname(PersonNickname nickname) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Nickname?'),
          content: Text(
            'Are you sure you want to delete "${nickname.nickname}"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ref.read(personNicknameServiceProvider).delete(nickname.id);

      if (!mounted) return;

      await _refreshNicknames();
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to delete nickname: $error')),
      );
    }
  }

  Widget _buildNicknameList(List<PersonNickname> nicknames) {
    if (nicknames.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text('No nicknames added.'),
      );
    }

    return Column(
      children: nicknames.map((nickname) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.label_outline),
          title: Text(nickname.nickname),
          trailing: PopupMenuButton<String>(
            tooltip: 'Nickname options',
            onSelected: (value) {
              if (value == 'edit') {
                _showNicknameDialog(existing: nickname);
              } else if (value == 'delete') {
                _deleteNickname(nickname);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem<String>(
                value: 'edit',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.edit_outlined),
                  title: Text('Edit'),
                ),
              ),
              PopupMenuItem<String>(
                value: 'delete',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.delete_outline),
                  title: Text('Delete'),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PersonNickname>>(
      future: _nicknamesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Unable to load nicknames: ${snapshot.error}'),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _refreshNicknames,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          );
        }

        final nicknames = snapshot.data ?? [];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildNicknameList(nicknames),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _showNicknameDialog(),
              icon: const Icon(Icons.add),
              label: const Text('Add Nickname'),
            ),
          ],
        );
      },
    );
  }
}
