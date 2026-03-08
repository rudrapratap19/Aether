import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/primary_button.dart';
import '../../player/controllers/session_controller.dart';
import '../controllers/journal_controller.dart';
import 'journal_history_screen.dart';
import '../widgets/mood_selector.dart';

class JournalReflectionScaffold extends ConsumerStatefulWidget {
  const JournalReflectionScaffold({
    super.key,
    required this.ambienceId,
    required this.ambienceTitle,
  });

  final String ambienceId;
  final String ambienceTitle;

  @override
  ConsumerState<JournalReflectionScaffold> createState() =>
      _JournalReflectionScaffoldState();
}

class _JournalReflectionScaffoldState
    extends ConsumerState<JournalReflectionScaffold> {
  static const List<String> _moods = [
    'Calm',
    'Grounded',
    'Energized',
    'Sleepy',
  ];

  final TextEditingController _textController = TextEditingController();
  String _selectedMood = _moods.first;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    await ref.read(journalControllerProvider.notifier).saveReflection(
          ambienceId: widget.ambienceId,
          ambienceTitle: widget.ambienceTitle,
          mood: _selectedMood,
          text: text,
        );

    await ref.read(sessionControllerProvider.notifier).clearFinishedState();

    if (!mounted) return;
    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const JournalHistoryScreen()),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(journalControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reflection Journal')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What is gently present with you right now?',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _textController,
                minLines: 6,
                maxLines: 8,
                decoration: const InputDecoration(
                  hintText: 'Write your reflection...',
                ),
              ),
              const SizedBox(height: 16),
              MoodSelector(
                moods: _moods,
                selectedMood: _selectedMood,
                onSelected: (value) {
                  setState(() {
                    _selectedMood = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Save',
                isLoading: state.isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
