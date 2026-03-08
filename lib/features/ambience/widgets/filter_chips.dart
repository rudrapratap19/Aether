import 'package:flutter/material.dart';

class AmbienceFilterChips extends StatelessWidget {
  const AmbienceFilterChips({
    super.key,
    required this.tags,
    required this.selectedTag,
    required this.onSelected,
  });

  final List<String> tags;
  final String? selectedTag;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final tag = tags[index];
          final selected = tag == selectedTag;
          return FilterChip(
            label: Text(tag),
            selected: selected,
            onSelected: (_) => onSelected(selected ? null : tag),
          );
        },
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemCount: tags.length,
      ),
    );
  }
}
