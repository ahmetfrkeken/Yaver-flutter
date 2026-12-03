import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../categories/data/models/category.dart';
import '../../data/models/task.dart';
import '../../data/models/task_priority.dart';
import 'due_date_format.dart';

class TaskTile extends StatelessWidget {
  final Task task;

  /// Görevin kategorisi (yoksa veya silinmişse null)
  final Category? category;

  final VoidCallback onToggle;
  final VoidCallback onTap;

  /// Etikete dokununca listeyi o etikete göre filtrelemek için
  final ValueChanged<String> onTagTap;

  /// Kaydırınca sorulur; true dönerse kart kaybolur ve [onDeleted] çağrılır.
  final Future<bool> Function() confirmDelete;

  /// Kart ekrandan kalktığı anda çağrılır. Görev listeden hemen (senkron) çıkarılmalı,
  /// yoksa Dismissible "hâlâ ağaçta" hatası verir. TasksNotifier.deleteTask bunu yapar.
  final VoidCallback onDeleted;

  const TaskTile({
    super.key,
    required this.task,
    required this.category,
    required this.onToggle,
    required this.onTap,
    required this.onTagTap,
    required this.confirmDelete,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasDetails = task.note != null || task.dueDate != null || category != null || task.tags.isNotEmpty;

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
            padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
            child: Row(
              crossAxisAlignment: hasDetails ? CrossAxisAlignment.start : CrossAxisAlignment.center,
              children: [
                Checkbox(
                  value: task.done,
                  onChanged: (_) => onToggle(),
                  shape: const CircleBorder(),
                  activeColor: AppColors.success,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: hasDetails ? 10 : 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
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
                            if (!task.done) _PriorityIcon(priority: task.priority),
                          ],
                        ),
                        if (task.note != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            task.note!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                          ),
                        ],
                        if (task.dueDate != null || category != null || task.tags.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 10,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (task.dueDate != null) _DueDateLabel(task: task),
                              if (category != null) _CategoryLabel(category: category!),
                              for (final tag in task.tags)
                                GestureDetector(
                                  onTap: () => onTagTap(tag),
                                  child: Text(
                                    '#$tag',
                                    style: theme.textTheme.labelMedium?.copyWith(color: colorScheme.primary),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Yüksek öncelik kırmızı bayrak, düşük öncelik gri ok; normalde ikon yok
class _PriorityIcon extends StatelessWidget {
  final TaskPriority priority;

  const _PriorityIcon({required this.priority});

  @override
  Widget build(BuildContext context) => switch (priority) {
        TaskPriority.high => const Icon(Icons.flag_rounded, size: 18, color: AppColors.danger),
        TaskPriority.low => Icon(
            Icons.arrow_downward_rounded,
            size: 16,
            color: Theme.of(context).colorScheme.outline,
          ),
        TaskPriority.normal => const SizedBox.shrink(),
      };
}

class _DueDateLabel extends StatelessWidget {
  final Task task;

  const _DueDateLabel({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final overdue = task.isOverdue(DateUtils.dateOnly(DateTime.now()));
    final color = overdue ? AppColors.danger : theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.event_rounded, size: 14, color: color),
        const SizedBox(width: 3),
        Text(
          formatDueDate(context, task.dueDate!),
          style: theme.textTheme.labelMedium?.copyWith(
            color: color,
            fontWeight: overdue ? FontWeight.w600 : null,
          ),
        ),
      ],
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  final Category category;

  const _CategoryLabel({required this.category});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: category.displayColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          category.name,
          style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
