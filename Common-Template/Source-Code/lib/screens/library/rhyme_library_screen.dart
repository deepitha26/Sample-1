import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/duration_formatter.dart';
import '../../data/models/app_models.dart';
import '../../data/seed/seed_catalog.dart';
import '../../widgets/characters/creature_painter.dart';
import '../../widgets/common/language_toggle_pill.dart';
import '../sing_along/sing_along_screen.dart';

enum LibraryFilter { all, favorites, recent }

/// Displays strictly the selected language library (10 Tamil OR 10 English),
/// plus Favourites and Recently Played sections, with effortless language switching.
class RhymeLibraryScreen extends StatefulWidget {
  final AppController controller;
  final AppLanguage? languageLock;
  final LibraryFilter initialFilter;

  const RhymeLibraryScreen({
    super.key,
    required this.controller,
    this.languageLock,
    this.initialFilter = LibraryFilter.all,
  });

  @override
  State<RhymeLibraryScreen> createState() => _RhymeLibraryScreenState();
}

class _RhymeLibraryScreenState extends State<RhymeLibraryScreen> {
  late LibraryFilter _filter;
  late AppLanguage _activeLang;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _activeLang = widget.languageLock ?? widget.controller.prefs.language;
  }

  List<Rhyme> _items() {
    final all = widget.controller.rhymes;
    final favs = widget.controller.progress.favoriteRhymeIds;
    final recentIds = widget.controller.progress.recentlyPlayedIds;

    if (_filter == LibraryFilter.favorites) {
      return all.where((r) => favs.contains(r.id)).toList();
    }
    if (_filter == LibraryFilter.recent) {
      final result = <Rhyme>[];
      for (final id in recentIds) {
        final match = all.where((r) => r.id == id);
        if (match.isNotEmpty) result.add(match.first);
      }
      return result;
    }
    return all.where((r) => r.hasLanguage(_activeLang)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final prefs = widget.controller.prefs;
        final items = _items();
        final favs = widget.controller.progress.favoriteRhymeIds;
        final completed = widget.controller.progress.completedRhymeIds;
        final isWide = MediaQuery.of(context).size.width >= 680;
        final titleText = _filter == LibraryFilter.favorites
            ? s.favoritesTitle
            : (_filter == LibraryFilter.recent
                ? s.recentTitle
                : (_activeLang == AppLanguage.ta ? s.tamilLibraryTitle : s.englishLibraryTitle));

        return Scaffold(
          appBar: AppBar(
            title: Text(titleText),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Center(
                  child: LanguageTogglePill(
                    current: _activeLang,
                    onSelected: (lang) {
                      setState(() {
                        _activeLang = lang;
                        _filter = LibraryFilter.all;
                      });
                      widget.controller.setLanguage(lang);
                    },
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      FilterChip(
                        selected: _filter == LibraryFilter.all,
                        showCheckmark: false,
                        avatar: const Icon(Icons.library_music_rounded, size: 18),
                        label: Text('${s.filterAll} (${widget.controller.rhymesForLanguage(_activeLang).length})'),
                        onSelected: (_) => setState(() => _filter = LibraryFilter.all),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        selected: _filter == LibraryFilter.favorites,
                        showCheckmark: false,
                        avatar: const Icon(Icons.favorite_rounded, size: 18, color: AppColors.coralAccent),
                        label: Text('${s.filterFavorites} (${favs.length})'),
                        onSelected: (_) => setState(() => _filter = LibraryFilter.favorites),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        selected: _filter == LibraryFilter.recent,
                        showCheckmark: false,
                        avatar: const Icon(Icons.history_rounded, size: 18),
                        label: Text('${s.filterRecent} (${widget.controller.progress.recentlyPlayedIds.length})'),
                        onSelected: (_) => setState(() => _filter = LibraryFilter.recent),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
                  child: Text(s.instrumentalNote, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13)),
                ),
                Expanded(
                  child: items.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(28),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _filter == LibraryFilter.recent
                                      ? Icons.history_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 56,
                                  color: AppColors.coralAccent,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _filter == LibraryFilter.recent ? s.noRecentYet : s.noFavoritesYet,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ],
                            ),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isWide ? 2 : 1,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 14,
                            childAspectRatio: isWide ? 1.52 : 1.55,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final rhyme = items[index];
                            final variant = rhyme.primaryVariant;
                            final isFav = favs.contains(rhyme.id);
                            final isDone = completed.contains(rhyme.id);
                            final mascot = SeedCatalog.creatureById(rhyme.mascotId);

                            return Card(
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => SingAlongScreen(
                                        controller: widget.controller,
                                        playlist: items,
                                        initialIndex: index,
                                      ),
                                    ),
                                  );
                                },
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          Image.asset(
                                            rhyme.coverAsset,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) => Container(
                                              color: rhyme.accentColor.withValues(alpha: 0.2),
                                              child: Icon(Icons.music_note_rounded, size: 48, color: rhyme.accentColor),
                                            ),
                                          ),
                                          Positioned(
                                            left: 10,
                                            bottom: 8,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: Colors.white.withValues(alpha: 0.90),
                                                shape: BoxShape.circle,
                                              ),
                                              child: CreatureArt(creatureId: mascot.id, primaryColor: mascot.color, size: 44),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.black.withValues(alpha: 0.58),
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              child: Text(
                                                '${index + 1}. ${formatMmSs(variant.audioTrack.durationMs)}',
                                                style: const TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                          ),
                                          if (isDone)
                                            Positioned(
                                              bottom: 8,
                                              right: 10,
                                              child: Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: AppColors.amberAccent,
                                                  borderRadius: BorderRadius.circular(14),
                                                ),
                                                child: const Icon(Icons.star_rounded, color: Colors.white, size: 18),
                                              ),
                                            ),
                                          Positioned(
                                            top: 6,
                                            right: 6,
                                            child: Material(
                                              color: Colors.white.withValues(alpha: 0.92),
                                              shape: const CircleBorder(),
                                              child: IconButton(
                                                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                                                icon: Icon(
                                                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                                  color: isFav ? AppColors.coralAccent : AppColors.inkMuted,
                                                ),
                                                onPressed: () => widget.controller.toggleFavorite(rhyme.id),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  variant.title,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                                ),
                                                if (variant.language == AppLanguage.ta && prefs.showBilingualLabels)
                                                  Text(
                                                    variant.transliteration,
                                                    maxLines: 1,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(color: rhyme.accentColor, shape: BoxShape.circle),
                                            child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
