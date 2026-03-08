import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/empty_state.dart';
import '../../journal/screens/reflection_screen.dart';
import '../../journal/screens/journal_history_screen.dart';
import '../../player/controllers/session_controller.dart';
import '../../player/widgets/mini_player.dart';
import '../controllers/ambience_controller.dart';
import '../widgets/ambience_card.dart';
import '../widgets/filter_chips.dart';
import '../widgets/search_bar.dart';
import 'ambience_detail_screen.dart';

class AmbienceHomeScreen extends ConsumerWidget {
  const AmbienceHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(ambienceControllerProvider);
    final controller = ref.read(ambienceControllerProvider.notifier);

    ref.listen(sessionControllerProvider, (previous, next) {
      if (previous?.playbackError != next.playbackError &&
          next.playbackError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.playbackError!)),
        );
        ref.read(sessionControllerProvider.notifier).clearPlaybackError();
      }

      if (previous?.isFinished == false &&
          next.isFinished &&
          next.currentAmbience != null) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => JournalReflectionScaffold(
              ambienceId: next.currentAmbience!.id,
              ambienceTitle: next.currentAmbience!.title,
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Aether'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const JournalHistoryScreen()),
              );
            },
            icon: const Icon(Icons.menu_book_rounded),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AmbienceSearchBar(
              value: state.searchQuery,
              onChanged: controller.setQuery,
            ),
            const SizedBox(height: 12),
            AmbienceFilterChips(
              tags: availableTags,
              selectedTag: state.selectedTag,
              onSelected: controller.setTag,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (state.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.error != null) {
                    return EmptyState(
                      message: state.error!,
                      actionLabel: 'Retry',
                      onAction: controller.loadAmbiences,
                    );
                  }

                  final items = state.filteredAmbiences;
                  if (items.isEmpty) {
                    return EmptyState(
                      message: 'No ambiences found',
                      actionLabel: 'Clear Filters',
                      onAction: controller.clearFilters,
                    );
                  }

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth > 460;
                      return GridView.builder(
                        itemCount: items.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: isWide ? 2 : 1,
                          childAspectRatio: isWide ? 0.94 : 1.55,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemBuilder: (context, index) {
                          final ambience = items[index];
                          return AmbienceCard(
                            ambience: ambience,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      AmbienceDetailScreen(ambience: ambience),
                                ),
                              );
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
