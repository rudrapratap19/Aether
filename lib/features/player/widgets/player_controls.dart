import 'package:flutter/material.dart';

import '../../../shared/widgets/primary_button.dart';

class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.isPlaying,
    required this.elapsed,
    required this.total,
    required this.onTogglePlay,
    required this.onSeek,
    required this.onEnd,
  });

  final bool isPlaying;
  final Duration elapsed;
  final Duration total;
  final VoidCallback onTogglePlay;
  final ValueChanged<double> onSeek;
  final VoidCallback onEnd;

  String _format(Duration value) {
    final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final max = total.inSeconds.toDouble();
    final current = elapsed.inSeconds.clamp(0, total.inSeconds).toDouble();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Slider(
          value: max == 0 ? 0 : current,
          max: max == 0 ? 1 : max,
          onChanged: max == 0 ? null : onSeek,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(_format(elapsed)),
              Text(_format(total)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        IconButton.filled(
          onPressed: onTogglePlay,
          iconSize: 36,
          icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
        ),
        const SizedBox(height: 24),
        PrimaryButton(
          label: 'End Session',
          onPressed: onEnd,
        ),
      ],
    );
  }
}
