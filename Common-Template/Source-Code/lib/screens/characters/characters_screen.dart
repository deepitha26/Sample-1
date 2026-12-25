import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../data/models/app_models.dart';
import '../../data/seed/seed_catalog.dart';
import '../../widgets/characters/creature_painter.dart';

/// Interactive Animals (10) & Birds (6) explorer with real sounds,
/// bounce/flap animations, bilingual names, and repeated tapping support.
class CharactersScreen extends StatefulWidget {
  final AppController controller;
  const CharactersScreen({super.key, required this.controller});

  @override
  State<CharactersScreen> createState() => _CharactersScreenState();
}

class _CharactersScreenState extends State<CharactersScreen> {
  String? _lastBanner;
  Color? _lastColor;

  void _tapCreature(CreatureItem item) {
    widget.controller.playCreatureSound(item);
    final lang = widget.controller.prefs.language;
    setState(() {
      _lastBanner = '${item.nameFor(lang)} — ${item.soundFor(lang)}';
      _lastColor = item.color;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final prefs = widget.controller.prefs;
        final isWide = MediaQuery.of(context).size.width >= 680;
        final cols = isWide ? 4 : 2;

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: Text(s.animalsAndBirds),
              bottom: TabBar(
                tabs: [
                  Tab(icon: const Icon(Icons.pets_rounded), text: '${s.animalsTitle} (10)'),
                  Tab(icon: const Icon(Icons.flutter_dash_rounded), text: '${s.birdsTitle} (6)'),
                ],
              ),
            ),
            body: SafeArea(
              child: Column(
                children: [
                  if (_lastBanner != null)
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: (_lastColor ?? Colors.teal).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.volume_up_rounded, color: _lastColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _lastBanner!,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ),
                    ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _grid(SeedCatalog.animals, cols, prefs),
                        _grid(SeedCatalog.birds, cols, prefs),
                      ],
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

  Widget _grid(List<CreatureItem> items, int cols, ParentPreferences prefs) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.94,
      ),
      itemCount: items.length,
      itemBuilder: (context, idx) {
        final item = items[idx];
        final label = prefs.showBilingualLabels
            ? '${item.nameEn} • ${item.nameTa}'
            : item.nameFor(prefs.language);
        return InteractiveCreatureTile(
          creature: item,
          label: label,
          subtitle: item.soundFor(prefs.language),
          reducedMotion: prefs.reducedMotion,
          artSize: 80,
          onTap: () => _tapCreature(item),
        );
      },
    );
  }
}
