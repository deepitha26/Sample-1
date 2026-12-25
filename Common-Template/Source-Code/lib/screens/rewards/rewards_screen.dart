import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/seed/seed_catalog.dart';

/// Colourful Star Rewards & Achievement Badges collection page.
class RewardsScreen extends StatelessWidget {
  final AppController controller;
  const RewardsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final s = controller.strings;
        final prog = controller.progress;
        final lang = controller.prefs.language;

        return Scaffold(
          appBar: AppBar(title: Text(s.rewardsTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Cheerful Star Banner
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFFFD54F)]),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, size: 68, color: Colors.white),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${prog.stars} ${s.isTamil ? 'நட்சத்திரங்கள்' : 'Stars Earned'}',
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.inkDark),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.isTamil
                                  ? 'ஒவ்வொரு பாடலும் விளையாட்டும் உங்களைச் சிறப்பாக்குகிறது!'
                                  : 'Every rhyme and gentle tap helps you grow!',
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.inkDark),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _miniStat(context, '${prog.completedRhymeIds.length}/20', s.completedRhymes, AppColors.coralAccent)),
                    const SizedBox(width: 10),
                    Expanded(child: _miniStat(context, '${prog.totalGamesCompleted}', s.completedGames, AppColors.tealPrimary)),
                    const SizedBox(width: 10),
                    Expanded(child: _miniStat(context, '${prog.listeningActivitiesCompleted}', s.listeningProgress, AppColors.lavenderAccent)),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  s.isTamil ? 'பரிசுச் சின்னங்கள்' : 'Achievement Badges',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
                ),
                const SizedBox(height: 10),
                ...SeedCatalog.badges.map((badge) {
                  final earned = prog.earnedBadgeIds.contains(badge.id);
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        radius: 26,
                        backgroundColor: earned ? badge.color : Colors.grey.withValues(alpha: 0.2),
                        child: Icon(badge.icon, color: earned ? Colors.white : Colors.grey, size: 28),
                      ),
                      title: Text(badge.titleFor(lang), style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      subtitle: Text(badge.descFor(lang)),
                      trailing: Icon(
                        earned ? Icons.verified_rounded : Icons.lock_open_rounded,
                        color: earned ? badge.color : Colors.grey,
                        size: 28,
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _miniStat(BuildContext context, String value, String label, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(18)),
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 2),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
