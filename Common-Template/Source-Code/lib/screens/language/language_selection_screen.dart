import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../data/models/app_models.dart';
import '../../widgets/characters/creature_painter.dart';
import '../library/rhyme_library_screen.dart';

/// Triggered by the Home Start button — displays two large colourful cards for
/// Tamil (தமிழில் பாடல்கள்) and English (English Rhymes).
class LanguageSelectionScreen extends StatelessWidget {
  final AppController controller;
  const LanguageSelectionScreen({super.key, required this.controller});

  Future<void> _select(BuildContext context, AppLanguage lang) async {
    await controller.setLanguage(lang);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RhymeLibraryScreen(
          controller: controller,
          languageLock: lang,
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
        final isWide = MediaQuery.of(context).size.width >= 680;

        final tamilCard = _LangCard(
          title: 'TAMIL',
          subtitle: 'தமிழில் பாடல்கள்',
          countLabel: '10 பாடல்கள்',
          colors: const [Color(0xFFFF7A59), Color(0xFFFFB347)],
          mascotId: 'peacock',
          mascotColor: const Color(0xFF1F7FA3),
          onTap: () => _select(context, AppLanguage.ta),
        );

        final englishCard = _LangCard(
          title: 'ENGLISH',
          subtitle: 'English Rhymes',
          countLabel: '10 Rhymes',
          colors: const [Color(0xFF237A78), Color(0xFF4ECDC4)],
          mascotId: 'elephant',
          mascotColor: const Color(0xFF5C7C99),
          onTap: () => _select(context, AppLanguage.en),
        );

        return Scaffold(
          appBar: AppBar(title: Text(s.chooseLanguage)),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: isWide
                  ? Row(
                      children: [
                        Expanded(child: tamilCard),
                        const SizedBox(width: 20),
                        Expanded(child: englishCard),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(child: tamilCard),
                        const SizedBox(height: 18),
                        Expanded(child: englishCard),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _LangCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String countLabel;
  final List<Color> colors;
  final String mascotId;
  final Color mascotColor;
  final VoidCallback onTap;

  const _LangCard({
    required this.title,
    required this.subtitle,
    required this.countLabel,
    required this.colors,
    required this.mascotId,
    required this.mascotColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      borderRadius: BorderRadius.circular(32),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors),
            boxShadow: [
              BoxShadow(
                color: colors.first.withValues(alpha: 0.30),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.90),
                  shape: BoxShape.circle,
                ),
                child: CreatureArt(creatureId: mascotId, primaryColor: mascotColor, size: 84),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.music_note_rounded, color: Colors.white, size: 18),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              countLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
