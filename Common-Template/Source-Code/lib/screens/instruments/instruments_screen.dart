import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/app_models.dart';
import '../../data/seed/seed_catalog.dart';
import '../../widgets/characters/creature_painter.dart';
import '../../widgets/characters/instrument_painter.dart';

/// Combines:
/// 1) All 7 Musical Instruments (Piano, Drums, Guitar, Flute, Xylophone, Bells, Tambourine)
/// 2) Virtual Musical Playground (multi-instrument free play)
/// 3) Character & Instrument Band (Elephant=Piano, Rabbit=Drums, Monkey=Guitar, Bird=Flute, ...)
class InstrumentsScreen extends StatefulWidget {
  final AppController controller;
  const InstrumentsScreen({super.key, required this.controller});

  @override
  State<InstrumentsScreen> createState() => _InstrumentsScreenState();
}

class _InstrumentsScreenState extends State<InstrumentsScreen> {
  String? _lastPlayed;
  Color? _lastColor;
  InstrumentId? _activeBandInst;

  void _play(InstrumentItem item, {CreatureItem? companion}) {
    widget.controller.recordInstrumentTap(item.id);
    final lang = widget.controller.prefs.language;
    setState(() {
      _activeBandInst = item.id;
      _lastPlayed = companion != null
          ? '${companion.nameFor(lang)} → ${item.nameFor(lang)} (${item.hintFor(lang)})'
          : '${item.nameFor(lang)} • ${item.hintFor(lang)}';
      _lastColor = item.color;
    });
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      if (mounted && _activeBandInst == item.id) {
        setState(() => _activeBandInst = null);
      }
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
              title: Text(s.instrumentsTitle),
              actions: [
                IconButton(
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  icon: Icon(prefs.isAudioSuppressed ? Icons.volume_off_rounded : Icons.volume_up_rounded),
                  onPressed: () => widget.controller.setMuted(!prefs.isMuted),
                ),
              ],
              bottom: TabBar(
                tabs: [
                  Tab(icon: const Icon(Icons.piano_rounded), text: '${s.playgroundTitle} (7)'),
                  Tab(icon: const Icon(Icons.celebration_rounded), text: s.bandTitle),
                ],
              ),
            ),
            body: SafeArea(
              child: Column(
                children: [
                  Container(
                    margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: (_lastColor ?? Theme.of(context).colorScheme.primary).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          prefs.isAudioSuppressed ? Icons.volume_off_rounded : Icons.music_note_rounded,
                          color: _lastColor ?? Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _lastPlayed ?? s.tapFriendsHint,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Tab 1: All 7 instruments free-play playground
                        GridView.builder(
                          padding: const EdgeInsets.all(16),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: cols,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.94,
                          ),
                          itemCount: SeedCatalog.instruments.length,
                          itemBuilder: (_, idx) {
                            final item = SeedCatalog.instruments[idx];
                            final label = prefs.showBilingualLabels
                                ? '${item.nameEn} • ${item.nameTa}'
                                : item.nameFor(prefs.language);
                            return InteractiveInstrumentTile(
                              instrument: item,
                              label: label,
                              soundHint: item.hintFor(prefs.language),
                              reducedMotion: prefs.reducedMotion,
                              artSize: 82,
                              onTap: () => _play(item),
                            );
                          },
                        ),
                        // Tab 2: Synchronized Character & Instrument Band!
                        ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: SeedCatalog.instruments.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 12),
                          itemBuilder: (_, idx) {
                            final inst = SeedCatalog.instruments[idx];
                            final companion = SeedCatalog.creatureById(inst.companionId);
                            final active = _activeBandInst == inst.id;
                            return Card(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(24),
                                onTap: () => _play(inst, companion: companion),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 84,
                                        height: 84,
                                        child: AnimatedScale(
                                          scale: (active && !prefs.reducedMotion) ? 1.12 : 1.0,
                                          duration: const Duration(milliseconds: 180),
                                          child: CreatureArt(
                                            creatureId: companion.id,
                                            primaryColor: companion.color,
                                            size: 76,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              companion.nameFor(prefs.language),
                                              style: Theme.of(context).textTheme.titleLarge,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              inst.nameFor(prefs.language),
                                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: inst.color),
                                            ),
                                            Text(
                                              inst.hintFor(prefs.language),
                                              style: Theme.of(context).textTheme.bodyMedium,
                                            ),
                                          ],
                                        ),
                                      ),
                                      AnimatedScale(
                                        scale: (active && !prefs.reducedMotion) ? 1.12 : 1.0,
                                        duration: const Duration(milliseconds: 180),
                                        child: InstrumentArt(
                                          instrumentId: inst.id,
                                          color: inst.color,
                                          size: 68,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  // Instant volume control bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.volume_up_rounded),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Slider(
                                value: prefs.instrumentVolume.clamp(0.0, AppConstants.maxSafeVolumeCap),
                                min: 0,
                                max: AppConstants.maxSafeVolumeCap,
                                onChanged: prefs.isAudioSuppressed ? null : widget.controller.setInstrumentVolume,
                              ),
                            ),
                            FilterChip(
                              selected: prefs.reducedMotion,
                              label: Text(s.reducedMotion),
                              onSelected: widget.controller.setReducedMotion,
                            ),
                          ],
                        ),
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
