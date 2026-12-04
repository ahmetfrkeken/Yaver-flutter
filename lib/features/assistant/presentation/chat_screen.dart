import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/data_state.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../core/utils/error_utils.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/data/models/task.dart';
import '../../tasks/presentation/providers/tasks_provider.dart';
import '../data/models/chat_message.dart';
import 'conversation_title.dart';
import 'providers/chat_provider.dart';
import 'providers/conversations_provider.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/delete_proposal_card.dart';

/// Backend'deki sınırla aynı (AssistantModels.kt: MAX_MESSAGE_LENGTH)
const int maxMessageLength = 2000;

class ChatScreen extends ConsumerStatefulWidget {
  final int conversationId;

  const ChatScreen({super.key, required this.conversationId});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();

  ChatNotifier get _notifier => ref.read(chatProvider(widget.conversationId).notifier);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showErrorIfAny(DataState result) {
    if (result is DataError && mounted) DialogUtils.showSnackBar(context, result.userMessage(context));
  }

  Future<void> _send([String? suggestion]) async {
    final text = suggestion ?? _controller.text;
    if (text.trim().isEmpty) return;
    if (suggestion == null) _controller.clear();

    final result = await _notifier.send(text);
    if (!mounted) return;
    if (result is DataError) {
      _showErrorIfAny(result);
      // Yazdığı kaybolmasın: kutu boşsa mesajı geri koy
      if (_controller.text.isEmpty) _controller.text = text;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chat = ref.watch(chatProvider(widget.conversationId));
    final conversations = ref.watch(conversationsProvider);
    final tasks = ref.watch(tasksProvider);
    final knownTags = tasks is DataSuccess<List<Task>> ? collectTags(tasks.data) : const <String>[];

    final conversation = switch (conversations) {
      DataSuccess(:final data) => data.where((c) => c.id == widget.conversationId).firstOrNull,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(
          conversation != null ? conversationTitle(context, conversation) : l10n.assistant,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: switch (chat.messages) {
              DataSuccess(:final data) when data.isEmpty && !chat.isSending => _Suggestions(onTap: _send),
              DataSuccess(:final data) => _MessageList(
                messages: data,
                chat: chat,
                knownTags: knownTags,
                onConfirm: (m) async => _showErrorIfAny(await _notifier.confirmAction(m)),
                onCancel: (m) async => _showErrorIfAny(await _notifier.cancelAction(m)),
              ),
              DataError() && final error => ErrorStateView(
                message: error.userMessage(context),
                onRetry: () => _notifier.fetchMessages(),
              ),
              DataLoading() || DataInitial() => const LoadingView(),
            },
          ),
          _InputBar(controller: _controller, enabled: chat.messages is DataSuccess && !chat.isSending, onSend: _send),
        ],
      ),
    );
  }
}

class _MessageList extends StatelessWidget {
  final List<ChatMessage> messages;
  final ChatState chat;
  final Iterable<String> knownTags;
  final ValueChanged<ChatMessage> onConfirm;
  final ValueChanged<ChatMessage> onCancel;

  const _MessageList({
    required this.messages,
    required this.chat,
    required this.knownTags,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      for (final message in messages)
        ChatBubble(
          key: ValueKey(message.id),
          text: message.content,
          isUser: message.isUser,
          knownTags: knownTags,
          footer: message.action == null
              ? null
              : DeleteProposalCard(
                  action: message.action!,
                  isResolving: chat.resolvingIds.contains(message.id),
                  onConfirm: () => onConfirm(message),
                  onCancel: () => onCancel(message),
                ),
        ),
      if (chat.sendingText case final text?) ...[
        ChatBubble(text: text, isUser: true, knownTags: knownTags),
        const TypingIndicator(),
      ],
    ];

    // Ters liste: en yeni mesaj altta durur, klavye açılınca da görünür kalır.
    // Not: listeyi SelectionArea ile sarmak, yeni mesaj eklenirken henüz yerleşmemiş öğelerin boyutunu
    // okuyup hata veriyordu (liste boş görünüyordu). Kopyalama, balona uzun basınca yapılıyor.
    return ListView.separated(
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => items[items.length - 1 - index],
    );
  }
}

/// Boş sohbette örnek istekler; dokununca doğrudan gönderilir
class _Suggestions extends StatelessWidget {
  final ValueChanged<String> onTap;

  const _Suggestions({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final suggestions = [l10n.chatSuggestionAdd, l10n.chatSuggestionWeek, l10n.chatSuggestionDone];

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_outlined, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(l10n.chatEmptyTitle, style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              l10n.chatEmptyDescription,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final suggestion in suggestions)
                  ActionChip(label: Text(suggestion), onPressed: () => onTap(suggestion)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  const _InputBar({required this.controller, required this.enabled, required this.onSend});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return Material(
      color: colorScheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  inputFormatters: [LengthLimitingTextInputFormatter(maxMessageLength)],
                  decoration: InputDecoration(
                    hintText: l10n.messageHint,
                    filled: true,
                    fillColor: colorScheme.surface,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Kutu boşken veya cevap beklenirken gönder butonu kapalı
              ValueListenableBuilder(
                valueListenable: controller,
                builder: (context, value, _) => IconButton.filled(
                  tooltip: l10n.send,
                  onPressed: enabled && value.text.trim().isNotEmpty ? onSend : null,
                  icon: const Icon(Icons.arrow_upward_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
