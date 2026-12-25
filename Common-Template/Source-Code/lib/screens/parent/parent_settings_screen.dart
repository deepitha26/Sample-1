import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../settings/settings_screen.dart';

/// Adult-gated Parent Dashboard displaying completed rhymes, recently played songs,
/// favourites, completed games, learning progress, listening progress, audio &
/// notification shortcuts, child safety info, attributions, and local reset.
class ParentSettingsScreen extends StatelessWidget {
  final AppController controller;
  const ParentSettingsScreen({super.key, required this.controller});

  Future<void> _confirmReset(BuildContext context) async {
    final s = controller.strings;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(s.resetConfirmTitle),
        content: Text(s.resetConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(s.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.coralAccent),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (ok == true) await controller.resetLocalProgress();
  }

  void _showAttributions(BuildContext context) {
    final s = controller.strings;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        builder: (_, sc) => ListView(
          controller: sc,
          padding: const EdgeInsets.all(20),
          children: [
            Text(s.attributionsTitle, style: Theme.of(ctx).textTheme.headlineMedium),
            const SizedBox(height: 12),
            ...controller.attributions.map(
              (a) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.title, style: Theme.of(ctx).textTheme.titleMedium),
                      if (a.lyricSource != 'N/A') Text('Lyrics: ${a.lyricSource}', style: Theme.of(ctx).textTheme.bodyMedium),
                      if (a.audioSource != 'N/A') Text('Audio: ${a.audioSource}', style: Theme.of(ctx).textTheme.bodyMedium),
                      Text('Art/Font: ${a.illustrationSource}', style: Theme.of(ctx).textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text('Status: ${a.reviewStatus}',
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.tealPrimary)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final prog = controller.progress;
        final prefs = controller.prefs;

        String titleForId(String id) {
          final m = controller.rhymes.where((r) => r.id == id);
          return m.isEmpty ? id : m.first.primaryVariant.title;
        }

        return Scaffold(
          appBar: AppBar(title: Text(s.parentDashboardTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Summary tiles
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.progressDisclaimer, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(child: _tile('${prog.completedRhymeIds.length}/20', s.completedRhymes, AppColors.coralAccent)),
                            const SizedBox(width: 8),
                            Expanded(child: _tile('${prog.totalGamesCompleted}', s.completedGames, AppColors.tealPrimary)),
                            const SizedBox(width: 8),
                            Expanded(child: _tile('${prog.listeningActivitiesCompleted}', s.listeningProgress, AppColors.lavenderAccent)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Game-by-game & Learning breakdown
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.completedGames, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        _kv(s.game1Title, '${prog.gameCompletions['instrument_match'] ?? 0}'),
                        _kv(s.game2Title, '${prog.gameCompletions['animal_bird'] ?? 0}'),
                        _kv(s.game3Title, '${prog.gameCompletions['rhythm_tap'] ?? 0}'),
                        _kv(s.game4Title, '${prog.gameCompletions['instrument_quiz'] ?? 0}'),
                        _kv(s.game5Title, '${prog.gameCompletions['sound_memory'] ?? 0}'),
                        const Divider(height: 18),
                        _kv(s.isTamil ? 'கருவித் தட்டுகள்' : 'Instrument taps', '${prog.instrumentTaps}'),
                        _kv(s.isTamil ? 'விலங்கு/பறவைத் தட்டுகள்' : 'Animal & bird taps', '${prog.animalBirdTaps}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Recently played & Favourites lists
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.recentTitle, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        if (prog.recentlyPlayedIds.isEmpty)
                          Text(s.noRecentYet, style: Theme.of(context).textTheme.bodyMedium)
                        else
                          ...prog.recentlyPlayedIds.take(5).map((id) => Text('• ${titleForId(id)}')),
                        const Divider(height: 18),
                        Text(s.favoritesTitle, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        if (prog.favoriteRhymeIds.isEmpty)
                          Text(s.noFavoritesYet, style: Theme.of(context).textTheme.bodyMedium)
                        else
                          ...prog.favoriteRhymeIds.map((id) => Text('♥ ${titleForId(id)}')),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Audio & Notifications quick controls
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.tune_rounded, color: AppColors.tealPrimary),
                    title: Text(s.settingsTitle),
                    subtitle: Text(
                      '${s.notificationsLabel}: ${prefs.notificationsEnabled ? 'ON' : 'OFF'} • '
                      '${s.soundEnabledLabel}: ${prefs.isAudioSuppressed ? 'OFF' : 'ON'}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SettingsScreen(controller: controller)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Privacy & Attributions
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.privacyTitle, style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(s.privacyBody, style: Theme.of(context).textTheme.bodyMedium),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => _showAttributions(context),
                          icon: const Icon(Icons.menu_book_rounded),
                          label: Text(s.attributionsTitle),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.coralAccent,
                    side: const BorderSide(color: AppColors.coralAccent),
                    minimumSize: const Size.fromHeight(54),
                  ),
                  onPressed: () => _confirmReset(context),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(s.resetProgress),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tile(String value, String label, Color color) => Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
          ],
        ),
      );

  Widget _kv(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(label)),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
      );
}
