import 'package:flutter/material.dart';

import '../../../data/models/ambience_model.dart';
import '../../../shared/widgets/fallback_asset_image.dart';

class AmbienceCard extends StatelessWidget {
  const AmbienceCard({
    super.key,
    required this.ambience,
    required this.onTap,
  });

  final AmbienceModel ambience;
  final VoidCallback onTap;

  String get _durationLabel {
    final minutes = ambience.duration ~/ 60;
    final seconds = ambience.duration % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Hero(
                tag: 'ambience-${ambience.id}',
                child: FallbackAssetImage(
                  assetPath: ambience.image,
                  semanticLabel: ambience.title,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ambience.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Chip(label: Text(ambience.tag)),
                      const SizedBox(width: 8),
                      Text(_durationLabel),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
