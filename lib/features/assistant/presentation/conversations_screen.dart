import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/data_state.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../core/utils/error_utils.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../data/models/conversation.dart';
import 'conversation_title.dart';
import 'providers/conversations_provider.dart';

/// Asistan sohbetleri. Yeni sohbet açılır ya da eskisine devam edilir; sola kaydırınca silinir.
class ConversationsScreen extends ConsumerStatefulWidget {
  const ConversationsScreen({super.key});

  @override
  ConsumerState<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends ConsumerState<ConversationsScreen> {
  bool _creating = false;

  void _open(Conversation conversation) => context.push(AppRoutes.chat(conversation.id));

  Future<void> _startConversation() async {
    setState(() => _creating = true);
    final result = await ref.read(conversationsProvider.notifier).createConversation();
    if (!mounted) return;
    setState(() => _creating = false);

    switch (result) {
      case DataSuccess(:final data):
        _open(data);
      case DataError():
        DialogUtils.showSnackBar(context, result.userMessage(context));
      default:
        break;
    }
  }

  Future<bool> _confirmDelete() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: l10n.deleteConversationConfirmation,
      confirmText: l10n.delete,
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    return confirmed ?? false;
  }

  Future<void> _delete(Conversation conversation) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await ref.read(conversationsProvider.notifier).deleteConversation(conversation);
    if (!mounted) return;
    DialogUtils.showSnackBar(context, result is DataError ? result.userMessage(context) : l10n.conversationDeleted);
  }

  Future<void> _refresh() async {
    final result = await ref.read(conversationsProvider.notifier).fetchConversations(silent: true);
    if (result case DataError() when mounted) DialogUtils.showSnackBar(context, result.userMessage(context));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(conversationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.assistant, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      floatingActionButton: state is DataSuccess
          ? FloatingActionButton.extended(
              onPressed: _creating ? null : _startConversation,
              icon: _creating
                  ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_comment_outlined),
              label: Text(l10n.newConversation),
            )
          : null,
      body: switch (state) {
        DataSuccess(:final data) when data.isEmpty => EmptyStateView(
          icon: Icons.auto_awesome_outlined,
          title: l10n.emptyConversationsTitle,
          description: l10n.emptyConversationsDescription,
        ),
        DataSuccess(:final data) => RefreshIndicator(
          onRefresh: _refresh,
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            itemCount: data.length,
            itemBuilder: (context, index) {
              final conversation = data[index];
              return Dismissible(
                key: ValueKey(conversation.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) => _confirmDelete(),
                onDismissed: (_) => _delete(conversation),
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  color: Theme.of(context).colorScheme.errorContainer,
                  child: Icon(Icons.delete_outline_rounded, color: Theme.of(context).colorScheme.onErrorContainer),
                ),
                child: ListTile(
                  leading: const Icon(Icons.chat_bubble_outline_rounded),
                  title: Text(conversationTitle(context, conversation), maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Text(
                    formatConversationTime(context, conversation.updatedAt),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  onTap: () => _open(conversation),
                ),
              );
            },
          ),
        ),
        DataError() => ErrorStateView(
          message: state.userMessage(context),
          onRetry: () => ref.read(conversationsProvider.notifier).fetchConversations(),
        ),
        DataLoading() || DataInitial() => const LoadingView(),
      },
    );
  }
}
