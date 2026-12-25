import 'package:material_ui/material_ui.dart';
import '../../data/models/app_models.dart';
import '../../services/audio/audio_service.dart';

/// Displays synchronized karaoke lyrics with BOTH colour contrast and an explicit
/// visible active marker icon (`Icons.music_note_rounded`) for accessibility.
class KaraokeLyricsView extends StatelessWidget {
  final List<LyricSegment> segments;
  final int positionMs;
  final Color accentColor;
  final bool reducedMotion;

  const KaraokeLyricsView({
    super.key,
    required this.segments,
    required this.positionMs,
    required this.accentColor,
    this.reducedMotion = false,
  });

  @override
  Widget build(BuildContext context) {
    if (segments.isEmpty) {
      return const SizedBox.shrink();
    }

    final activeLine = KaraokeTimingHelper.activeLineIndex(segments, positionMs);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(segments.length, (i) {
        final seg = segments[i];
        final isActive = i == activeLine;
        final activeWord = isActive
            ? KaraokeTimingHelper.activeWordIndex(seg, positionMs)
            : -1;

        final bgColor = isActive
            ? accentColor.withValues(alpha: isDark ? 0.28 : 0.16)
            : Colors.transparent;

        return Semantics(
          selected: isActive,
          label: isActive ? 'Now singing: ${seg.text}' : seg.text,
          child: AnimatedContainer(
            duration: Duration(milliseconds: reducedMotion ? 0 : 180),
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(18),
              border: isActive
                  ? Border.all(color: accentColor, width: 2.2)
                  : Border.all(color: Colors.transparent, width: 2.2),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 28,
                  child: isActive
                      ? Icon(Icons.music_note_rounded, color: accentColor, size: 24)
                      : Icon(
                          Icons.circle,
                          size: 7,
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.22),
                        ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: seg.words.isNotEmpty && isActive
                      ? Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: List.generate(seg.words.length, (w) {
                            final word = seg.words[w];
                            final isCurrentWord = w == activeWord;
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                              decoration: isCurrentWord
                                  ? BoxDecoration(
                                      color: accentColor.withValues(alpha: 0.26),
                                      borderRadius: BorderRadius.circular(8),
                                    )
                                  : null,
                              child: Text(
                                word.text,
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontSize: isCurrentWord ? 21 : 20,
                                      height: 1.45,
                                      fontWeight: isCurrentWord ? FontWeight.w700 : FontWeight.w600,
                                      color: isCurrentWord
                                          ? (isDark ? Colors.white : accentColor)
                                          : Theme.of(context).colorScheme.onSurface,
                                    ),
                              ),
                            );
                          }),
                        )
                      : Text(
                          seg.text,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontSize: isActive ? 20 : 17.5,
                                height: 1.45,
                                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                                color: isActive
                                    ? Theme.of(context).colorScheme.onSurface
                                    : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                              ),
                        ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
