import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/ambience_model.dart';
import '../../../shared/widgets/fallback_asset_image.dart';
import '../../../shared/widgets/primary_button.dart';
import '../../player/controllers/session_controller.dart';
import '../../player/screens/session_player_screen.dart';
import '../../player/widgets/mini_player.dart';

class AmbienceDetailScreen extends ConsumerWidget {
  const AmbienceDetailScreen({
    super.key,
    required this.ambience,
  });

  final AmbienceModel ambience;

  String get _durationLabel {
    final minutes = ambience.duration ~/ 60;
    final seconds = ambience.duration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        final endedAmbience = next.currentAmbience!;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => SessionReflectionScreen(
              ambienceId: endedAmbience.id,
              ambienceTitle: endedAmbience.title,
            ),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Ambience Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Hero(
                  tag: 'ambience-${ambience.id}',
                  child: FallbackAssetImage(
                    assetPath: ambience.image,
                    semanticLabel: ambience.title,
                    height: 220,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                ambience.title,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Chip(label: Text(ambience.tag)),
                  const SizedBox(width: 8),
                  Text(_durationLabel),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                ambience.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ambience.recipe
                    .map((item) => Chip(label: Text(item)))
                    .toList(),
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                label: 'Start Session',
                onPressed: () async {
                  final started = await ref
                      .read(sessionControllerProvider.notifier)
                      .startSession(ambience);
                  if (context.mounted && started) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const SessionPlayerScreen(),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const MiniPlayer(),
    );
  }
}
