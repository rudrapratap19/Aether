import 'package:flutter/material.dart';

class MoodSelector extends StatelessWidget {
  const MoodSelector({
    super.key,
    required this.moods,
    required this.selectedMood,
    required this.onSelected,
  });

  final List<String> moods;
  final String selectedMood;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: moods
          .map(
            (mood) => ChoiceChip(
              label: Text(mood),
              selected: selectedMood == mood,
              onSelected: (_) => onSelected(mood),
            ),
          )
          .toList(),
    );
  }
}
