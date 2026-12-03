import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/app_localizations.dart';

/// Backend ile aynı kurallar (TaskModels.kt)
const int maxTagLength = 30;
const int maxTagsPerTask = 10;

/// "#Acil  iş" -> "Acil iş". Boşsa null.
String? normalizeTag(String raw) {
  final name = raw.trim().replaceFirst(RegExp(r'^#'), '').trim().replaceAll(RegExp(r'\s+'), ' ');
  return name.isEmpty ? null : name;
}

/// Seçili etiketler (silinebilir chip) + yazma alanı + mevcut etiketlerden öneriler.
/// Enter'a basınca veya virgül yazınca etiket eklenir. Durum (liste) üst widget'tadır.
class TagEditor extends StatelessWidget {
  final TextEditingController controller;
  final List<String> tags;

  /// Kullanıcının diğer görevlerinde kullandığı etiketler
  final List<String> suggestions;

  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  const TagEditor({
    super.key,
    required this.controller,
    required this.tags,
    required this.suggestions,
    required this.onAdd,
    required this.onRemove,
  });

  bool _isSelected(String tag) => tags.any((t) => t.toLowerCase() == tag.toLowerCase());

  void _onChanged(String value) {
    if (!value.contains(',')) return;
    for (final part in value.split(',')) {
      onAdd(part);
    }
    controller.clear();
  }

  void _onSubmitted(String value) {
    onAdd(value);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isFull = tags.length >= maxTagsPerTask;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tags.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final tag in tags)
                InputChip(
                  label: Text('#$tag'),
                  onDeleted: () => onRemove(tag),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        TextField(
          controller: controller,
          enabled: !isFull,
          textInputAction: TextInputAction.done,
          inputFormatters: [LengthLimitingTextInputFormatter(maxTagLength)],
          onChanged: _onChanged,
          // Enter: metin varsa etiketi ekle ve klavye açık kalsın (art arda
          // etiket yazılabilsin), alan boşsa klavyeyi kapat.
          // onEditingComplete verilince TextField kendiliğinden odağı bırakmaz.
          onEditingComplete: () {
            if (controller.text.trim().isEmpty) FocusScope.of(context).unfocus();
          },
          onSubmitted: _onSubmitted,
          decoration: InputDecoration(
            hintText: isFull ? l10n.tooManyTags(maxTagsPerTask) : l10n.tagHint,
            prefixIcon: const Icon(Icons.tag_rounded),
          ),
        ),
        // Yazılan metne uyan, henüz seçilmemiş mevcut etiketler
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final query = value.text.trim().replaceFirst('#', '').toLowerCase();
            final matches = suggestions
                .where((s) => !_isSelected(s) && s.toLowerCase().contains(query))
                .take(8)
                .toList();
            if (matches.isEmpty || isFull) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final tag in matches)
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded, size: 16),
                      label: Text('#$tag'),
                      onPressed: () {
                        onAdd(tag);
                        controller.clear();
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
