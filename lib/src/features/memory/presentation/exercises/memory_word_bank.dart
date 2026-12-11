import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/presentation/memory_widgets.dart';
import 'package:flutter/material.dart';

/// The tiles to tap: words for the blanks, or the shuffled words and
/// phrases of "word order". A used tile keeps its place, faded, so the
/// others never jump around under the player's finger.
class MemoryWordBank extends StatelessWidget {
  const MemoryWordBank({
    super.key,
    required this.tiles,
    required this.usedTiles,
    required this.wrongTile,
    required this.wrongCount,
    required this.enabled,
    required this.onTap,
  });

  final List<MemoryTile> tiles;
  final Set<int> usedTiles;
  final int? wrongTile;
  final int wrongCount;
  final bool enabled;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < tiles.length; i++)
          MemoryShake(
            trigger: i == wrongTile ? wrongCount : 0,
            child: _Tile(
              key: ValueKey('memory-tile-$i'),
              label: tiles[i].label,
              used: usedTiles.contains(i),
              wrong: i == wrongTile,
              onTap: enabled ? () => onTap(i) : null,
            ),
          ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    super.key,
    required this.label,
    required this.used,
    required this.wrong,
    required this.onTap,
  });

  final String label;
  final bool used;
  final bool wrong;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.titleMedium;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 150),
      opacity: used ? 0.25 : 1,
      child: OutlinedButton(
        onPressed: used ? null : onTap,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          backgroundColor: wrong
              ? colors.errorContainer
              : colors.surfaceContainerLow,
          foregroundColor: wrong ? colors.onErrorContainer : colors.onSurface,
          side: BorderSide(
            color: wrong ? colors.error : colors.outlineVariant,
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          // A tile's bottom edge, like a key you press.
          elevation: used ? 0 : 1,
        ),
        child: Text(label, style: text),
      ),
    );
  }
}
