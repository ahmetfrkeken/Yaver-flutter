import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/data_state.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../core/utils/error_utils.dart';
import '../../../core/widgets/state_views.dart';
import '../../../l10n/app_localizations.dart';
import '../../tasks/presentation/providers/task_filter_provider.dart';
import '../../tasks/presentation/providers/tasks_provider.dart';
import '../data/models/category.dart';
import 'providers/categories_provider.dart';
import 'widgets/category_dialog.dart';

/// Kategorileri ekleme, düzenleme ve silme ekranı (Profil'den açılır)
class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  void _showErrorIfAny(BuildContext context, DataState result) {
    if (result is DataError && context.mounted) {
      DialogUtils.showSnackBar(context, result.userMessage(context));
    }
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final input = await showCategoryDialog(context);
    if (input == null || !context.mounted) return;
    final result = await ref.read(categoriesProvider.notifier).addCategory(input);
    if (context.mounted) _showErrorIfAny(context, result);
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, Category category) async {
    final input = await showCategoryDialog(context, initial: category);
    if (input == null || !context.mounted) return;
    final result = await ref.read(categoriesProvider.notifier).updateCategory(category, input);
    if (context.mounted) _showErrorIfAny(context, result);
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Category category) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await DialogUtils.showConfirmationDialog(
      context,
      title: l10n.deleteCategoryConfirmation,
      confirmText: l10n.delete,
      icon: Icons.delete_outline_rounded,
      isDestructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(categoriesProvider.notifier).deleteCategory(category);
    if (!context.mounted) return;

    if (result is DataError) {
      _showErrorIfAny(context, result);
      return;
    }
    // Backend görevlerin kategorisini boşalttı; listeyi ve filtreyi güncelle
    ref.read(taskFilterProvider.notifier).onCategoryDeleted(category.id);
    ref.read(tasksProvider.notifier).fetchTasks(silent: true);
    DialogUtils.showSnackBar(context, l10n.categoryDeleted);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final state = ref.watch(categoriesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categories)),
      floatingActionButton: state is DataSuccess<List<Category>>
          ? FloatingActionButton.extended(
              onPressed: () => _add(context, ref),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.newCategory),
            )
          : null,
      body: switch (state) {
        DataSuccess(:final data) when data.isEmpty => EmptyStateView(
            icon: Icons.label_outline_rounded,
            title: l10n.emptyCategoriesTitle,
            description: l10n.emptyCategoriesDescription,
          ),
        DataSuccess(:final data) => ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            itemCount: data.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final category = data[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: category.displayColor, radius: 10),
                  title: Text(category.name),
                  onTap: () => _edit(context, ref, category),
                  trailing: IconButton(
                    tooltip: l10n.delete,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () => _delete(context, ref, category),
                  ),
                ),
              );
            },
          ),
        DataError() => ErrorStateView(
            message: state.userMessage(context),
            onRetry: () => ref.read(categoriesProvider.notifier).fetchCategories(),
          ),
        DataLoading() || DataInitial() => const LoadingView(),
      },
    );
  }
}
