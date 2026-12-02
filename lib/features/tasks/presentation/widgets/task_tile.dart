import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;

  /// Kaydırınca sorulur; true dönerse kart kaybolur ve [onDeleted] çağrılır.
  final Future<bool> Function() confirmDelete;

  /// Kart ekrandan kalktığı anda çağrılır. Görev listeden hemen (senkron) çıkarılmalı,
  /// yoksa Dismissible "hâlâ ağaçta" hatası verir. TasksNotifier.deleteTask bunu yapar.
  final VoidCallback onDeleted;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    required this.confirmDelete,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(),
      onDismissed: (_) => onDeleted(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(Icons.delete_outline_rounded, color: colorScheme.onErrorContainer),
      ),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Row(
              children: [
                Checkbox(
                  value: task.done,
                  onChanged: (_) => onToggle(),
                  shape: const CircleBorder(),
                  activeColor: AppColors.success,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      decoration: task.done ? TextDecoration.lineThrough : null,
                      color: task.done ? colorScheme.onSurfaceVariant : colorScheme.onSurface,
                    ),
                    child: Text(task.title),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
