import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Görev ekleme / düzenleme için alttan açılan form.
/// Kaydedilirse girilen başlığı, vazgeçilirse null döner.
Future<String?> showTaskInputSheet(BuildContext context, {String? initialTitle}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _TaskInputSheet(initialTitle: initialTitle),
  );
}

class _TaskInputSheet extends StatefulWidget {
  final String? initialTitle;

  const _TaskInputSheet({this.initialTitle});

  @override
  State<_TaskInputSheet> createState() => _TaskInputSheetState();
}

class _TaskInputSheetState extends State<_TaskInputSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialTitle);
  final _formKey = GlobalKey<FormState>();

  bool get _isEditing => widget.initialTitle != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      // Klavye açılınca form yukarı kaysın
      padding: EdgeInsets.fromLTRB(24, 0, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? l10n.editTask : l10n.addTask,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              autofocus: true,
              maxLength: 255, // backend: varchar(255)
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(hintText: l10n.taskTitleHint),
              validator: (v) => (v == null || v.trim().isEmpty) ? l10n.fieldCannotBeEmpty : null,
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _submit,
              child: Text(_isEditing ? l10n.save : l10n.add),
            ),
          ],
        ),
      ),
    );
  }
}
