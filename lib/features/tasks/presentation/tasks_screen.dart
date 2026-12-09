import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/network/data_state.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../core/utils/error_utils.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/data/models/category.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../data/models/task.dart';
import 'providers/task_filter_provider.dart';
import 'providers/tasks_provider.dart';
import 'widgets/task_tile.dart';

class TasksScreen extends ConsumerWidget {
  const TasksScreen({super.key});

  /// Mutasyon sonucu hata ise snackbar gösterir
  void _showErrorIfAny(BuildContext context, DataState result) {
    if (result is DataError && context.mounted) {
      DialogUtils.showSnackBar(context, result.userMessage(context));
    }
  }

  void _openForm(BuildContext context, [Task? task]) => context.push(AppRoutes.taskForm, extra: task);

  Future<void> _toggleTask(BuildContext context, WidgetRef ref, Task task) async {
    final result = await ref.read(tasksProvider.notifier).toggleDone(task);
    if (context.mounted) _showErrorIfAny(context, result);
  }

  Future<bool> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: l10n.deleteTaskConfirmation,
      confirmText: l10n.delete,
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    return confirmed ?? false;
  }

  Future<void> _deleteTask(BuildContext context, WidgetRef ref, Task task) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await ref.read(tasksProvider.notifier).deleteTask(task);
    if (!context.mounted) return;
    if (result is DataError) {
      _showErrorIfAny(context, result);
    } else {
      DialogUtils.showSnackBar(context, l10n.taskDeleted);
    }
  }

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    ref.read(categoriesProvider.notifier).fetchCategories(silent: true);
    final result = await ref.read(tasksProvider.notifier).fetchTasks(silent: true);
    if (context.mounted) _showErrorIfAny(context, result);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tasksState = ref.watch(tasksProvider);
    // Liste her değiştiğinde (asistanın yaptıkları dahil) hatırlatıcılar yeniden kurulur
    ref.listen(tasksProvider, (_, next) {
      if (next is DataSuccess<List<Task>>) getIt<ReminderService>().syncTasks(next.data);
    });
    final categoriesState = ref.watch(categoriesProvider);
    final categories = categoriesState is DataSuccess<List<Category>> ? categoriesState.data : <Category>[];
    final filter = ref.watch(taskFilterProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myTasks, style: const TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: l10n.assistant,
            onPressed: () => context.push(AppRoutes.assistant),
            icon: const Icon(Icons.auto_awesome_outlined),
          ),
          IconButton(
            tooltip: l10n.profile,
            onPressed: () => context.push(AppRoutes.profile),
            icon: const Icon(Icons.person_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: tasksState is DataSuccess<List<Task>>
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addTask),
            )
          : null,
      body: switch (tasksState) {
        // Boş listede de aşağı çekip yenilenebilsin (görev başka cihazdan eklenmiş olabilir)
        DataSuccess(:final data) when data.isEmpty => RefreshIndicator(
            onRefresh: () => _refresh(context, ref),
            child: _FullHeightScroll(
              child: EmptyStateView(
                icon: Icons.checklist_rounded,
                title: l10n.emptyTasksTitle,
                description: l10n.emptyTasksDescription,
              ),
            ),
          ),
        DataSuccess(:final data) => RefreshIndicator(
            onRefresh: () => _refresh(context, ref),
            child: _TaskList(
              tasks: data.where(filter.matches).toList(),
              categories: categories,
              filter: filter,
              onToggle: (task) => _toggleTask(context, ref, task),
              onTap: (task) => _openForm(context, task),
              onTagTap: (tag) => ref.read(taskFilterProvider.notifier).setTag(tag),
              confirmDelete: () => _confirmDelete(context),
              onDeleted: (task) => _deleteTask(context, ref, task),
            ),
          ),
        DataError() => ErrorStateView(
            message: tasksState.userMessage(context),
            onRetry: () => ref.read(tasksProvider.notifier).fetchTasks(),
          ),
        DataLoading() || DataInitial() => const LoadingView(),
      },
    );
  }
}

/// Kısa içerikte de pull-to-refresh çalışsın diye tam ekran kaydırılabilir alan
class _FullHeightScroll extends StatelessWidget {
  final Widget child;

  const _FullHeightScroll({required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: constraints.maxHeight, child: child),
        ),
      );
}

class _TaskList extends ConsumerWidget {
  /// Filtrelenmiş görevler
  final List<Task> tasks;
  final List<Category> categories;
  final TaskFilter filter;
  final ValueChanged<Task> onToggle;
  final ValueChanged<Task> onTap;
  final ValueChanged<String> onTagTap;
  final Future<bool> Function() confirmDelete;
  final ValueChanged<Task> onDeleted;

  const _TaskList({
    required this.tasks,
    required this.categories,
    required this.filter,
    required this.onToggle,
    required this.onTap,
    required this.onTagTap,
    required this.confirmDelete,
    required this.onDeleted,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final categoriesById = {for (final c in categories) c.id: c};
    final pending = tasks.where((t) => !t.done).toList();
    // Tamamlananlar: en son tamamlanan üstte
    final completed = tasks.where((t) => t.done).toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    Widget tile(Task task) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TaskTile(
            task: task,
            category: categoriesById[task.categoryId],
            onToggle: () => onToggle(task),
            onTap: () => onTap(task),
            onTagTap: onTagTap,
            confirmDelete: confirmDelete,
            onDeleted: () => onDeleted(task),
          ),
        );

    return ListView(
      // Liste kısa olsa bile pull-to-refresh çalışsın
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        _ProgressCard(done: completed.length, total: tasks.length),
        if (categories.isNotEmpty || filter.isActive) ...[
          const SizedBox(height: 12),
          _FilterBar(categories: categories, filter: filter),
        ],
        const SizedBox(height: 20),
        if (tasks.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: EmptyStateView(
              icon: Icons.filter_alt_off_rounded,
              title: l10n.noTasksForFilterTitle,
              description: l10n.noTasksForFilterDescription,
            ),
          ),
        if (pending.isNotEmpty) ...[
          _SectionHeader(title: l10n.pendingSection, count: pending.length),
          ...pending.map(tile),
        ],
        if (completed.isNotEmpty) ...[
          const SizedBox(height: 12),
          _SectionHeader(title: l10n.completedSection, count: completed.length),
          ...completed.map(tile),
        ],
      ],
    );
  }
}

/// "Tümü" + kategoriler + (seçiliyse) etiket filtresi, yatay kaydırılır
class _FilterBar extends ConsumerWidget {
  final List<Category> categories;
  final TaskFilter filter;

  const _FilterBar({required this.categories, required this.filter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notifier = ref.read(taskFilterProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text(l10n.allTasksFilter),
            selected: !filter.isActive,
            onSelected: (_) => notifier.clear(),
          ),
          if (filter.tag != null) ...[
            const SizedBox(width: 8),
            InputChip(
              label: Text('#${filter.tag}'),
              selected: true,
              onDeleted: () => notifier.setTag(null),
              deleteButtonTooltipMessage: l10n.clearFilter,
            ),
          ],
          for (final category in categories) ...[
            const SizedBox(width: 8),
            ChoiceChip(
              avatar: CircleAvatar(backgroundColor: category.displayColor, radius: 6),
              // Seçim işareti renk noktasının üstüne binmesin; seçili hâli arka plan gösterir
              showCheckmark: false,
              label: Text(category.name),
              selected: filter.categoryId == category.id,
              onSelected: (_) => notifier.toggleCategory(category.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int done;
  final int total;

  const _ProgressCard({required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = total == 0 ? 0.0 : done / total;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context)!.tasksProgress(done, total),
            style: theme.textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colorScheme.onPrimaryContainer.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        '$title · $count',
        style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
