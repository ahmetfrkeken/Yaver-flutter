import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../data/models/chat_message.dart';

const _buttonSize = Size(64, 40);

/// Asistanın silme önerisi. Görevler ancak kullanıcı "Sil"e basınca silinir.
class DeleteProposalCard extends StatelessWidget {
  final MessageAction action;

  /// Onay/vazgeç isteği sürüyor: butonlar kapalı
  final bool isResolving;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  const DeleteProposalCard({
    super.key,
    required this.action,
    required this.isResolving,
    required this.onConfirm,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPending = action.isPending;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isPending ? colorScheme.error.withValues(alpha: 0.5) : colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.delete_outline_rounded,
                  size: 20,
                  color: isPending ? colorScheme.error : colorScheme.outline,
                ),
                const SizedBox(width: 8),
                Text(l10n.deleteProposalTitle, style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 8),
            for (final task in action.tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '• ${task.title}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    decoration: action.status == ActionStatus.confirmed ? TextDecoration.lineThrough : null,
                    color: isPending ? null : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 4),
            if (isPending)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (isResolving)
                    const Padding(
                      padding: EdgeInsets.only(right: 12),
                      child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                    ),
                  // Temadaki butonlar tam genişlik (Size.fromHeight); satır içinde sonsuz genişlik hatası vermesin
                  TextButton(
                    onPressed: isResolving ? null : onCancel,
                    style: TextButton.styleFrom(minimumSize: _buttonSize),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: isResolving ? null : onConfirm,
                    style: FilledButton.styleFrom(
                      minimumSize: _buttonSize,
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError,
                    ),
                    child: Text(l10n.delete),
                  ),
                ],
              )
            else
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _ResolvedLabel(confirmed: action.status == ActionStatus.confirmed),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResolvedLabel extends StatelessWidget {
  final bool confirmed;

  const _ResolvedLabel({required this.confirmed});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(confirmed ? Icons.check_circle_outline_rounded : Icons.block_rounded, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          confirmed ? l10n.deleteProposalConfirmed : l10n.deleteProposalCancelled,
          style: theme.textTheme.labelMedium?.copyWith(color: color),
        ),
      ],
    );
  }
}
