import 'package:flutter/material.dart';

/// Metni parçalara ayırır; `#etiket` parçalarında [isTag] true olur.
///
/// - Tek kelimelik etiketler her zaman tanınır: `#toplantı`, `#iş-planı`.
/// - Boşluklu etiketler (ör. "iş planı") ancak [knownTags] içinde varsa bütün olarak tanınır.
/// - Kelimenin ortasındaki # etiket sayılmaz ("C#", "a#b").
List<({String text, bool isTag})> splitTags(String text, {Iterable<String> knownTags = const []}) {
  final multiWord = knownTags.where((t) => t.contains(' ')).toList()..sort((a, b) => b.length.compareTo(a.length));
  const word = r'[\p{L}\p{N}_]';
  final known = multiWord.isEmpty ? '' : '(?:${multiWord.map(RegExp.escape).join('|')})(?!$word)|';
  final pattern = RegExp('(?<![\\p{L}\\p{N}_#])#(?:$known$word+(?:-$word+)*)', unicode: true, caseSensitive: false);

  final parts = <({String text, bool isTag})>[];
  var index = 0;
  for (final match in pattern.allMatches(text)) {
    if (match.start > index) parts.add((text: text.substring(index, match.start), isTag: false));
    parts.add((text: match[0]!, isTag: true));
    index = match.end;
  }
  if (index < text.length) parts.add((text: text.substring(index), isTag: false));
  return parts;
}

/// Asistan mesajı gibi düz metinlerde #etiketleri görev kartındaki gibi renkli gösterir.
class TagText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Iterable<String> knownTags;

  const TagText(this.text, {super.key, this.style, this.knownTags = const []});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tagStyle = TextStyle(color: colorScheme.primary, fontWeight: FontWeight.w600);

    return Text.rich(
      TextSpan(
        children: [
          for (final part in splitTags(text, knownTags: knownTags))
            TextSpan(text: part.text, style: part.isTag ? tagStyle : null),
        ],
      ),
      style: style,
    );
  }
}
