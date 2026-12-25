import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common/big_toddler_button.dart';
import 'rhythm_and_memory_games.dart';
import 'sound_games.dart';

/// Hub hosting ALL 5 playable music/rhythm games plus the Listening Learning Lab.
class GamesHubScreen extends StatelessWidget {
  final AppController controller;
  const GamesHubScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final reduced = controller.prefs.reducedMotion;

        return Scaffold(
          appBar: AppBar(title: Text(s.gamesTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                BigToddlerCardButton(
                  title: s.game1Title,
                  subtitle: s.game1Desc,
                  icon: Icons.hearing_rounded,
                  color: AppColors.tealPrimary,
                  backgroundColor: isDark ? AppColors.nightCard : AppColors.tealSoft,
                  reducedMotion: reduced,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InstrumentMatchGameScreen(
                        controller: controller,
                        gameId: 'instrument_match',
                        badgeId: 'badge_match_master',
                        title: s.game1Title,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                BigToddlerCardButton(
                  title: s.game2Title,
                  subtitle: s.game2Desc,
                  icon: Icons.pets_rounded,
                  color: const Color(0xFF3B9B54),
                  backgroundColor: isDark ? AppColors.nightCard : const Color(0xFFDEF5E4),
                  reducedMotion: reduced,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => AnimalBirdGameScreen(controller: controller)),
                  ),
                ),
                const SizedBox(height: 12),
                BigToddlerCardButton(
                  title: s.game3Title,
                  subtitle: s.game3Desc,
                  icon: Icons.graphic_eq_rounded,
                  color: AppColors.lavenderAccent,
                  backgroundColor: isDark ? AppColors.nightCard : AppColors.lavenderSoft,
                  reducedMotion: reduced,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => RhythmTapGameScreen(controller: controller)),
                  ),
                ),
                const SizedBox(height: 12),
                BigToddlerCardButton(
                  title: s.game4Title,
                  subtitle: s.game4Desc,
                  icon: Icons.quiz_rounded,
                  color: AppColors.amberAccent,
                  backgroundColor: isDark ? AppColors.nightCard : AppColors.amberSoft,
                  reducedMotion: reduced,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => InstrumentMatchGameScreen(
                        controller: controller,
                        gameId: 'instrument_quiz',
                        badgeId: 'badge_quiz_champ',
                        title: s.game4Title,
                        showQuizHeader: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                BigToddlerCardButton(
                  title: s.game5Title,
                  subtitle: s.game5Desc,
                  icon: Icons.extension_rounded,
                  color: const Color(0xFFD9718A),
                  backgroundColor: isDark ? AppColors.nightCard : const Color(0xFFFDE7ED),
                  reducedMotion: reduced,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SoundMemoryGameScreen(controller: controller)),
                  ),
                ),
                const SizedBox(height: 12),
                BigToddlerCardButton(
                  title: s.listeningTitle,
                  subtitle: s.isTamil
                      ? 'ஒரே மாதிரி / வேறு ஒலிகள் & வகைப்படுத்துதல்'
                      : 'Same-or-different sounds & gentle listening practice',
                  icon: Icons.auto_awesome_rounded,
                  color: const Color(0xFF3282A8),
                  backgroundColor: isDark ? AppColors.nightCard : AppColors.skySoft,
                  reducedMotion: reduced,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ListeningLabScreen(controller: controller)),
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
