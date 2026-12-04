import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/dialog_utils.dart';

import '../../../../l10n/app_localizations.dart';
import 'tag_text.dart';

/// Kullanıcı mesajları sağda, asistanınkiler solda. Balona uzun basınca metin kopyalanır.
class ChatBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final Iterable<String> knownTags;

  /// Mesajın altında gösterilir (ör. silme önerisi kartı)
  final Widget? footer;

  const ChatBubble({super.key, required this.text, required this.isUser, this.knownTags = const [], this.footer});

  Future<void> _copy(BuildContext context) async {
    final copied = AppLocalizations.of(context)!.messageCopied;
    await Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.selectionClick();
    if (context.mounted) DialogUtils.showSnackBar(context, copied);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.82;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onLongPress: () => _copy(context),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: isUser ? colorScheme.primaryContainer : colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: TagText(
                    text,
                    knownTags: knownTags,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isUser ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
            ),
            if (footer != null) ...[const SizedBox(height: 8), footer!],
          ],
        ),
      ),
    );
  }
}

/// Asistan cevabı beklenirken gösterilir
class TypingIndicator extends StatelessWidget {
  const TypingIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2, color: color)),
              const SizedBox(width: 10),
              Text(
                AppLocalizations.of(context)!.assistantTyping,
                style: theme.textTheme.bodyMedium?.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
