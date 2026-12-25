import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/seed/seed_catalog.dart';
import '../../widgets/characters/creature_painter.dart';
import '../../widgets/common/parent_gate_dialog.dart';
import '../../widgets/common/session_reminder_banner.dart';
import '../characters/characters_screen.dart';
import '../games/games_hub_screen.dart';
import '../instruments/instruments_screen.dart';
import '../language/language_selection_screen.dart';
import '../library/rhyme_library_screen.dart';
import '../parent/parent_settings_screen.dart';
import '../rewards/rewards_screen.dart';
import '../settings/settings_screen.dart';

/// Attractive, joyful toddler Home Page featuring all 10 interactive animated
/// animals & birds, rainbow/tree/flower decorations, prominent Start button,
/// and direct large buttons to every app feature.
class HomeScreen extends StatelessWidget {
  final AppController controller;
  const HomeScreen({super.key, required this.controller});

  static const _homeFriendIds = [
    'elephant',
    'lion',
    'rabbit',
    'monkey',
    'duck',
    'parrot',
    'peacock',
    'sparrow',
    'penguin',
    'butterfly',
  ];

  Future<void> _openParentDashboard(BuildContext context) async {
    final passed = await showParentGateDialog(context, strings: controller.strings);
    if (!passed || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ParentSettingsScreen(controller: controller)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, controller.sessionReminder]),
      builder: (context, _) {
        final s = controller.strings;
        final prefs = controller.prefs;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final isWide = MediaQuery.of(context).size.width >= 680;
        final friends = _homeFriendIds.map(SeedCatalog.creatureById).toList();

        return Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF1A2229), Color(0xFF22303A)],
                    )
                  : const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFB3EBF9), Color(0xFFFFF8E8), Color(0xFFD8F5D0)],
                    ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Top bar: App Name + Star pill + Settings + Gated Parents
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 10, 4),
                    child: Row(
                      children: [
                        const RhymesLogoWidget(size: 40),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rhymes & Rhythms',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: isDark ? Colors.white : const Color(0xFF1B6966),
                                ),
                          ),
                        ),
                        // Stars chip
                        InkWell(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => RewardsScreen(controller: controller)),
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.amberSoft,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.amberAccent.withValues(alpha: 0.6)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.star_rounded, color: AppColors.amberAccent, size: 20),
                                const SizedBox(width: 4),
                                Text(
                                  '${controller.progress.stars}',
                                  style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.inkDark),
                                ),
                              ],
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: s.settingsTitle,
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          icon: const Icon(Icons.settings_rounded),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => SettingsScreen(controller: controller)),
                          ),
                        ),
                        IconButton(
                          tooltip: s.parents,
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          icon: const Icon(Icons.admin_panel_settings_rounded),
                          onPressed: () => _openParentDashboard(context),
                        ),
                      ],
                    ),
                  ),
                  if (controller.sessionReminder.shouldShowReminder)
                    SessionReminderBanner(
                      strings: s,
                      onDismiss: controller.sessionReminder.dismiss,
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Cheerful hero banner with rainbow, cloud, tree, flowers & START button
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF237A78), Color(0xFF3FA69D)],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.tealPrimary.withValues(alpha: 0.25),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                const Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Icon(Icons.cloud_rounded, color: Colors.white70, size: 30),
                                    Icon(Icons.looks_rounded, color: Color(0xFFFFE066), size: 34),
                                    Icon(Icons.park_rounded, color: Color(0xFFA5E8A8), size: 30),
                                    Icon(Icons.local_florist_rounded, color: Color(0xFFFFB5C2), size: 28),
                                    Icon(Icons.music_note_rounded, color: Color(0xFFFFE066), size: 30),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  s.appTitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  s.appSubtitle,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 15.5, color: Colors.white),
                                ),
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFFFF7A59),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(220, 60),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
                                  ),
                                  onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => LanguageSelectionScreen(controller: controller),
                                    ),
                                  ),
                                  icon: const Icon(Icons.play_arrow_rounded, size: 34),
                                  label: Text(
                                    s.startButton,
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Interactive Home Friends (all 10 animated animals/birds/butterfly!)
                          Row(
                            children: [
                              const Icon(Icons.touch_app_rounded, size: 20, color: AppColors.coralAccent),
                              const SizedBox(width: 6),
                              Text(s.tapFriendsHint, style: Theme.of(context).textTheme.titleMedium),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 122,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: friends.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 10),
                              itemBuilder: (context, idx) {
                                final friend = friends[idx];
                                return SizedBox(
                                  width: 104,
                                  child: InteractiveCreatureTile(
                                    creature: friend,
                                    label: friend.nameFor(prefs.language),
                                    reducedMotion: prefs.reducedMotion,
                                    artSize: 58,
                                    onTap: () => controller.playCreatureSound(friend),
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Main Navigation Grid (responsive phone 2-col, tablet 3-col)
                          GridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: isWide ? 3 : 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: isWide ? 1.4 : 1.18,
                            children: [
                              _HomeTile(
                                title: s.singAlong,
                                subtitle: '10 TA + 10 EN',
                                icon: Icons.queue_music_rounded,
                                color: AppColors.coralAccent,
                                bg: isDark ? AppColors.nightCard : AppColors.coralSoft,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => LanguageSelectionScreen(controller: controller),
                                  ),
                                ),
                              ),
                              _HomeTile(
                                title: s.animalsAndBirds,
                                subtitle: '10 + 6',
                                icon: Icons.pets_rounded,
                                color: const Color(0xFF3B9B54),
                                bg: isDark ? AppColors.nightCard : const Color(0xFFDEF5E4),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => CharactersScreen(controller: controller)),
                                ),
                              ),
                              _HomeTile(
                                title: s.instrumentsTitle,
                                subtitle: '7 + Band',
                                icon: Icons.piano_rounded,
                                color: AppColors.tealPrimary,
                                bg: isDark ? AppColors.nightCard : AppColors.tealSoft,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => InstrumentsScreen(controller: controller)),
                                ),
                              ),
                              _HomeTile(
                                title: s.gamesTitle,
                                subtitle: s.listeningTitle,
                                icon: Icons.sports_esports_rounded,
                                color: AppColors.lavenderAccent,
                                bg: isDark ? AppColors.nightCard : AppColors.lavenderSoft,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => GamesHubScreen(controller: controller)),
                                ),
                              ),
                              _HomeTile(
                                title: s.favoritesTitle,
                                subtitle: s.recentTitle,
                                icon: Icons.favorite_rounded,
                                color: const Color(0xFFD9718A),
                                bg: isDark ? AppColors.nightCard : const Color(0xFFFDE7ED),
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => RhymeLibraryScreen(
                                      controller: controller,
                                      initialFilter: LibraryFilter.favorites,
                                    ),
                                  ),
                                ),
                              ),
                              _HomeTile(
                                title: s.rewardsTitle,
                                subtitle: '${controller.progress.earnedBadgeIds.length} Badges',
                                icon: Icons.emoji_events_rounded,
                                color: AppColors.amberAccent,
                                bg: isDark ? AppColors.nightCard : AppColors.amberSoft,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(builder: (_) => RewardsScreen(controller: controller)),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          // Quick mute/sound toggle pill
                          Center(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(168, 48),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              onPressed: () => controller.setMuted(!prefs.isMuted),
                              icon: Icon(
                                prefs.isAudioSuppressed ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                              ),
                              label: Text(
                                prefs.isAudioSuppressed ? s.muteLabel : s.soundEnabledLabel,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _HomeTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final Color bg;
  final VoidCallback onTap;

  const _HomeTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.bg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withValues(alpha: 0.30), width: 2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(18)),
                child: Icon(icon, size: 30, color: Colors.white),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, height: 1.15),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
