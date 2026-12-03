import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/data_state.dart';
import '../../../core/utils/dialog_utils.dart';
import '../../../core/utils/error_utils.dart';
import '../../../l10n/app_localizations.dart';
import '../../categories/data/models/category.dart';
import '../../categories/presentation/providers/categories_provider.dart';
import '../../categories/presentation/widgets/category_dialog.dart';
import '../data/models/task.dart';
import '../data/models/task_input.dart';
import '../data/models/task_priority.dart';
import 'providers/tasks_provider.dart';
import 'widgets/due_date_format.dart';
import 'widgets/tag_editor.dart';

/// Görev ekleme ([task] null) ve düzenleme ekranı.
/// Kaydedince TasksNotifier üzerinden backend'e gider, başarılıysa geri döner.
class TaskFormScreen extends ConsumerStatefulWidget {
  final Task? task;

  const TaskFormScreen({super.key, this.task});

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  // Backend ile aynı sınırlar (TaskModels.kt)
  static const int _maxTitleLength = 255;
  static const int _maxNoteLength = 1000;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController = TextEditingController(text: widget.task?.title);
  late final TextEditingController _noteController = TextEditingController(text: widget.task?.note);
  final _tagController = TextEditingController();

  late DateTime? _dueDate = widget.task?.dueDate;
  late TaskPriority _priority = widget.task?.priority ?? TaskPriority.normal;
  late int? _categoryId = widget.task?.categoryId;
  late final List<String> _tags = [...?widget.task?.tags];
  bool _saving = false;

  bool get _isEditing => widget.task != null;

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  void _addTag(String raw) {
    final tag = normalizeTag(raw);
    if (tag == null || _tags.length >= maxTagsPerTask) return;
    if (_tags.any((t) => t.toLowerCase() == tag.toLowerCase())) return;
    setState(() => _tags.add(tag));
  }

  Future<void> _pickDueDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? today,
      // Geçmiş tarihli görev düzenlenirken de seçilebilsin
      firstDate: DateTime(today.year - 5),
      lastDate: DateTime(today.year + 10),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _createCategory() async {
    final input = await showCategoryDialog(context);
    if (input == null || !mounted) return;

    final result = await ref.read(categoriesProvider.notifier).addCategory(input);
    if (!mounted) return;
    switch (result) {
      case DataSuccess(:final data):
        setState(() => _categoryId = data.id);
      case DataError():
        DialogUtils.showSnackBar(context, result.userMessage(context));
      default:
        break;
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // Yazılıp Enter'a basılmamış etiket de kaydedilsin
    if (_tagController.text.trim().isNotEmpty) {
      _addTag(_tagController.text);
      _tagController.clear();
    }

    final note = _noteController.text.trim();
    final input = TaskInput(
      title: _titleController.text.trim(),
      note: note.isEmpty ? null : note,
      dueDate: _dueDate,
      priority: _priority,
      categoryId: _categoryId,
      tags: _tags,
    );

    setState(() => _saving = true);
    final notifier = ref.read(tasksProvider.notifier);
    final result = _isEditing ? await notifier.editTask(widget.task!, input) : await notifier.addTask(input);
    if (!mounted) return;
    setState(() => _saving = false);

    if (result is DataError<Task>) {
      DialogUtils.showSnackBar(context, result.userMessage(context));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final categoriesState = ref.watch(categoriesProvider);
    final categories = categoriesState is DataSuccess<List<Category>> ? categoriesState.data : <Category>[];
    final tasksState = ref.watch(tasksProvider);
    final tagSuggestions = tasksState is DataSuccess<List<Task>> ? collectTags(tasksState.data) : <String>[];

    Widget sectionTitle(String text) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(text, style: theme.textTheme.labelLarge),
        );

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? l10n.editTask : l10n.addTask)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: !_isEditing,
                maxLength: _maxTitleLength,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(hintText: l10n.taskTitleHint),
                validator: (v) => (v == null || v.trim().isEmpty) ? l10n.fieldCannotBeEmpty : null,
              ),
              const SizedBox(height: 4),
              TextFormField(
                controller: _noteController,
                maxLength: _maxNoteLength,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l10n.taskNoteHint),
              ),

              sectionTitle(l10n.dueDate),
              Wrap(
                spacing: 8,
                children: [
                  InputChip(
                    avatar: const Icon(Icons.event_rounded, size: 18),
                    label: Text(_dueDate == null ? l10n.addDueDate : formatDueDate(context, _dueDate!)),
                    onPressed: _pickDueDate,
                    onDeleted: _dueDate == null ? null : () => setState(() => _dueDate = null),
                    deleteButtonTooltipMessage: l10n.removeDueDate,
                  ),
                ],
              ),

              sectionTitle(l10n.priority),
              SegmentedButton<TaskPriority>(
                segments: [
                  ButtonSegment(value: TaskPriority.low, label: Text(l10n.priorityLow)),
                  ButtonSegment(value: TaskPriority.normal, label: Text(l10n.priorityNormal)),
                  ButtonSegment(
                    value: TaskPriority.high,
                    label: Text(l10n.priorityHigh),
                    icon: const Icon(Icons.flag_rounded),
                  ),
                ],
                selected: {_priority},
                onSelectionChanged: (selection) => setState(() => _priority = selection.first),
              ),

              sectionTitle(l10n.category),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  ChoiceChip(
                    label: Text(l10n.noCategory),
                    selected: _categoryId == null,
                    onSelected: (_) => setState(() => _categoryId = null),
                  ),
                  for (final category in categories)
                    ChoiceChip(
                      avatar: CircleAvatar(backgroundColor: category.displayColor, radius: 6),
                      // Seçim işareti renk noktasının üstüne binmesin; seçili hâli arka plan gösterir
                      showCheckmark: false,
                      label: Text(category.name),
                      selected: _categoryId == category.id,
                      onSelected: (_) => setState(() => _categoryId = category.id),
                    ),
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 18),
                    label: Text(l10n.newCategory),
                    onPressed: _createCategory,
                  ),
                ],
              ),

              sectionTitle(l10n.tags),
              TagEditor(
                controller: _tagController,
                tags: _tags,
                suggestions: tagSuggestions,
                onAdd: _addTag,
                onRemove: (tag) => setState(() => _tags.remove(tag)),
              ),

              const SizedBox(height: 32),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                    : Text(_isEditing ? l10n.save : l10n.add),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
