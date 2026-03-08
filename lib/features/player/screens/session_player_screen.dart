import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../journal/screens/reflection_screen.dart';
import '../controllers/session_controller.dart';
import '../widgets/player_controls.dart';

class SessionPlayerScreen extends ConsumerStatefulWidget {
  const SessionPlayerScreen({super.key});

  @override
  ConsumerState<SessionPlayerScreen> createState() => _SessionPlayerScreenState();
}

class _SessionPlayerScreenState extends ConsumerState<SessionPlayerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _confirmEndSession() async {
    final shouldEnd = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('End Session?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('End'),
            ),
          ],
        );
      },
    );

    if (shouldEnd != true) return;

    final state = ref.read(sessionControllerProvider);
    final ambience = state.currentAmbience;

    await ref.read(sessionControllerProvider.notifier).endSession();

    if (!mounted || ambience == null) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => JournalReflectionScaffold(
          ambienceId: ambience.id,
          ambienceTitle: ambience.title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(sessionControllerProvider);

    ref.listen(sessionControllerProvider, (previous, next) {
      if (previous?.playbackError != next.playbackError &&
          next.playbackError != null &&
          mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.playbackError!)),
        );
        ref.read(sessionControllerProvider.notifier).clearPlaybackError();
      }

      if (previous?.isFinished == false &&
          next.isFinished &&
          next.currentAmbience != null &&
          mounted) {
        final ambience = next.currentAmbience!;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => JournalReflectionScaffold(
              ambienceId: ambience.id,
              ambienceTitle: ambience.title,
            ),
          ),
        );
      }
    });

    final ambience = state.currentAmbience;
    if (ambience == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Session Player')),
        body: const Center(child: Text('No active session')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(ambience.title)),
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final t = _pulseController.value;
            return Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.16 + (t * 0.08)),
                    Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: 0.95 - (t * 0.1)),
                  ],
                  radius: 1.1 + (t * 0.25),
                ),
              ),
              child: child,
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Text(
                  ambience.title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text(
                  ambience.tag,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                PlayerControls(
                  isPlaying: state.isPlaying,
                  elapsed: state.elapsedTime,
                  total: state.sessionDuration,
                  onTogglePlay:
                      ref.read(sessionControllerProvider.notifier).togglePlayPause,
                  onSeek: (value) {
                    ref
                        .read(sessionControllerProvider.notifier)
                        .seekTo(Duration(seconds: value.toInt()));
                  },
                  onEnd: _confirmEndSession,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SessionReflectionScreen extends StatelessWidget {
  const SessionReflectionScreen({
    super.key,
    required this.ambienceId,
    required this.ambienceTitle,
  });

  final String ambienceId;
  final String ambienceTitle;

  @override
  Widget build(BuildContext context) {
    return JournalReflectionScaffold(
      ambienceId: ambienceId,
      ambienceTitle: ambienceTitle,
    );
  }
}
