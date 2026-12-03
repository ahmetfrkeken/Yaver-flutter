import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/category.dart';

/// Kategori ekleme / düzenleme diyaloğu. Kaydedilirse girdiyi, vazgeçilirse null döner.
Future<CategoryInput?> showCategoryDialog(BuildContext context, {Category? initial}) {
  return showDialog<CategoryInput>(
    context: context,
    builder: (_) => _CategoryDialog(initial: initial),
  );
}

class _CategoryDialog extends StatefulWidget {
  final Category? initial;

  const _CategoryDialog({this.initial});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  static const int _maxNameLength = 50; // backend: varchar(50)

  late final TextEditingController _nameController = TextEditingController(text: widget.initial?.name);
  final _formKey = GlobalKey<FormState>();
  late Color _color = widget.initial?.displayColor ?? AppColors.categoryPalette.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      CategoryInput(name: _nameController.text.trim(), color: ColorUtils.toHex(_color)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: Text(widget.initial == null ? l10n.newCategory : l10n.editCategory),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              maxLength: _maxNameLength,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(labelText: l10n.categoryName),
              validator: (v) => (v == null || v.trim().isEmpty) ? l10n.fieldCannotBeEmpty : null,
            ),
            const SizedBox(height: 8),
            Text(l10n.categoryColor, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final color in AppColors.categoryPalette)
                  GestureDetector(
                    onTap: () => setState(() => _color = color),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _color == color ? colorScheme.onSurface : Colors.transparent,
                          width: 3,
                        ),
                      ),
                      child: _color == color ? const Icon(Icons.check_rounded, color: Colors.white, size: 20) : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.cancel)),
        TextButton(onPressed: _submit, child: Text(widget.initial == null ? l10n.add : l10n.save)),
      ],
    );
  }
}
