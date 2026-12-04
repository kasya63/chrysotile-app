import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/features/feed/moderation_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

class BlockedUsersScreen extends ConsumerWidget {
  const BlockedUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blocked = ref.watch(moderationProvider).blockedUsers;

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.blockedUsers)),
      body: ReadableWidth(child: blocked.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  context.l10n.blockedEmpty,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ),
            )
          : ListView.separated(
              itemCount: blocked.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final user = blocked[index];
                return ListTile(
                  leading: const Icon(Icons.person_off_outlined),
                  title: Text(user.name.isNotEmpty ? user.name : context.l10n.userFallback),
                  trailing: TextButton(
                    onPressed: () async {
                      await ref
                          .read(moderationProvider.notifier)
                          .unblock(user.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.userUnblocked(user.name)),
                          ),
                        );
                      }
                    },
                    child: Text(context.l10n.unblock),
                  ),
                );
              },
            )),
    );
  }
}
