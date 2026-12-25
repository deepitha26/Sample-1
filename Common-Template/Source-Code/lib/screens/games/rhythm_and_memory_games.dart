import 'dart:async';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../data/seed/seed_catalog.dart';
import '../../services/rhythm/rhythm_scoring.dart';
import '../../widgets/characters/instrument_painter.dart';

/// Game 3: Rhythm Tap Game using Drums, Bells, and Claps with progressive patterns.
class RhythmTapGameScreen extends StatefulWidget {
  final AppController controller;
  const RhythmTapGameScreen({super.key, required this.controller});

  @override
  State<RhythmTapGameScreen> createState() => _RhythmTapGameScreenState();
}

class _RhythmTapGameScreenState extends State<RhythmTapGameScreen> {
  DifficultyLevel _level = DifficultyLevel.gentle;
  int _patternIdx = 0;
  bool _demonstrating = false;
  String? _highlightedCue;
  final List<String> _taps = [];
  String? _feedback;
  bool _completed = false;
  int _runId = 0;

  List<RhythmPattern> get _patterns =>
      SeedCatalog.rhythmPatterns.where((p) => p.level == _level).toList();

  RhythmPattern get _pattern => _patterns[_patternIdx % _patterns.length];

  @override
  void initState() {
    super.initState();
    _level = widget.controller.progress.unlockedLevel;
  }

  @override
  void dispose() {
    _runId++;
    super.dispose();
  }

  Future<void> _demo() async {
    final id = ++_runId;
    setState(() {
      _demonstrating = true;
      _taps.clear();
      _completed = false;
      _feedback = widget.controller.strings.watchPattern;
      _highlightedCue = null;
    });

    for (final step in _pattern.steps) {
      if (!mounted || id != _runId) return;
      setState(() => _highlightedCue = step.cueId);
      await widget.controller.audio.playCueSound(step.audioAsset);
      await Future<void>.delayed(Duration(milliseconds: (step.delayMs * 0.65).round()));
      if (!mounted || id != _runId) return;
      setState(() => _highlightedCue = null);
      await Future<void>.delayed(Duration(milliseconds: (step.delayMs * 0.35).round()));
    }
    if (!mounted || id != _runId) return;
    setState(() {
      _demonstrating = false;
      _feedback = widget.controller.strings.yourTurn;
    });
  }

  Future<void> _tapCue(RhythmStep cue) async {
    if (_demonstrating) return;
    await widget.controller.audio.playCueSound(cue.audioAsset);
    setState(() => _taps.add(cue.cueId));

    final expected = _pattern.sequence;
    if (_taps.length >= expected.length) {
      final result = RhythmScoring.evaluateRepeatAttempt(expected, _taps);
      if (result.isExactMatch) {
        await widget.controller.audio.playCueSound('audio/instruments/chime_yay.wav');
        await widget.controller.recordGameCompleted('rhythm_tap', badgeId: 'badge_rhythm_star', starsAwarded: 2);
      } else {
        await widget.controller.audio.playCueSound('audio/instruments/soft_try.wav');
      }
      if (!mounted) return;
      setState(() {
        _completed = result.isExactMatch;
        _feedback = result.isExactMatch
            ? widget.controller.strings.greatJob
            : widget.controller.strings.tryAgainGentle;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final lang = widget.controller.prefs.language;

        return Scaffold(
          appBar: AppBar(title: Text(s.game3Title)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Wrap(
                  spacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final lvl in DifficultyLevel.values)
                      ChoiceChip(
                        selected: _level == lvl,
                        label: Text(
                          lvl == DifficultyLevel.gentle
                              ? '${s.levelGentle} (2)'
                              : (lvl == DifficultyLevel.steady ? '${s.levelSteady} (3)' : '${s.levelPlayful} (4)'),
                        ),
                        onSelected: (_) {
                          _runId++;
                          setState(() {
                            _level = lvl;
                            _patternIdx = 0;
                            _taps.clear();
                            _completed = false;
                            _demonstrating = false;
                            _highlightedCue = null;
                            _feedback = null;
                          });
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(_pattern.nameFor(lang), style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          alignment: WrapAlignment.center,
                          children: List.generate(_pattern.steps.length, (i) {
                            final step = _pattern.steps[i];
                            final tapped = i < _taps.length;
                            final ok = tapped && _taps[i] == step.cueId;
                            return Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: tapped ? (ok ? step.color : AppColors.coralSoft) : step.color.withValues(alpha: 0.2),
                                shape: BoxShape.circle,
                                border: Border.all(color: step.color, width: 2.5),
                              ),
                              child: Icon(
                                tapped ? (ok ? Icons.check_rounded : Icons.refresh_rounded) : Icons.music_note_rounded,
                                color: tapped && ok ? Colors.white : step.color,
                              ),
                            );
                          }),
                        ),
                        if (_feedback != null) ...[
                          const SizedBox(height: 12),
                          Text(_feedback!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.tealPrimary)),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: _demo,
                      icon: const Icon(Icons.replay_circle_filled_rounded, size: 28),
                      label: Text(s.replayPattern),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        _runId++;
                        setState(() {
                          _taps.clear();
                          _completed = false;
                          _demonstrating = false;
                          _feedback = null;
                        });
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(s.restart),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: SeedCatalog.rhythmCues.map((cue) {
                    final active = _highlightedCue == cue.cueId;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Material(
                          color: active ? cue.color : cue.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(24),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () => _tapCue(cue),
                            child: Container(
                              height: 132,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(color: cue.color, width: active ? 4 : 2),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    cue.cueId == 'drums'
                                        ? Icons.album_rounded
                                        : (cue.cueId == 'bells' ? Icons.notifications_active_rounded : Icons.front_hand_rounded),
                                    size: 46,
                                    color: active ? Colors.white : cue.color,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    lang == AppLanguage.ta ? cue.labelTa : cue.labelEn,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                      color: active ? Colors.white : cue.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: () {
                      _runId++;
                      setState(() {
                        _patternIdx++;
                        _taps.clear();
                        _completed = false;
                        _demonstrating = false;
                        _highlightedCue = null;
                        _feedback = null;
                      });
                    },
                    icon: const Icon(Icons.skip_next_rounded),
                    label: Text(_completed ? '${s.next} →' : s.skip, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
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

/// Game 5: Sound Memory Matching — flip colourful cards, listen to identical
/// instrument sounds, and pair them up with cheerful stars & badges!
class SoundMemoryGameScreen extends StatefulWidget {
  final AppController controller;
  const SoundMemoryGameScreen({super.key, required this.controller});

  @override
  State<SoundMemoryGameScreen> createState() => _SoundMemoryGameScreenState();
}

class _MemoryCard {
  final int slot;
  final InstrumentId instrumentId;
  bool revealed = false;
  bool matched = false;
  _MemoryCard(this.slot, this.instrumentId);
}

class _SoundMemoryGameScreenState extends State<SoundMemoryGameScreen> {
  final _rng = Random();
  late List<_MemoryCard> _cards;
  _MemoryCard? _firstOpen;
  bool _checking = false;
  bool _won = false;

  @override
  void initState() {
    super.initState();
    _setupRound();
  }

  void _setupRound() {
    final chosen = (List<InstrumentItem>.from(SeedCatalog.instruments)..shuffle(_rng)).take(3).toList();
    final pairs = <InstrumentId>[
      for (final c in chosen) ...[c.id, c.id],
    ]..shuffle(_rng);
    _cards = List.generate(pairs.length, (i) => _MemoryCard(i, pairs[i]));
    _firstOpen = null;
    _checking = false;
    _won = false;
  }

  Future<void> _tapCard(_MemoryCard card) async {
    if (_checking || card.matched || card.revealed) return;
    await widget.controller.audio.playInstrument(card.instrumentId);

    setState(() => card.revealed = true);
    if (_firstOpen == null) {
      _firstOpen = card;
      return;
    }

    final first = _firstOpen!;
    _firstOpen = null;
    if (first.instrumentId == card.instrumentId) {
      await widget.controller.audio.playCueSound('audio/instruments/chime_yay.wav');
      setState(() {
        first.matched = true;
        card.matched = true;
      });
      if (_cards.every((c) => c.matched)) {
        await widget.controller.recordGameCompleted('sound_memory', badgeId: 'badge_memory_pair', starsAwarded: 3);
        if (mounted) setState(() => _won = true);
      }
    } else {
      _checking = true;
      await Future<void>.delayed(const Duration(milliseconds: 650));
      if (!mounted) return;
      setState(() {
        first.revealed = false;
        card.revealed = false;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final isTa = widget.controller.prefs.language == AppLanguage.ta;

        return Scaffold(
          appBar: AppBar(title: Text(s.game5Title)),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _won
                        ? s.greatJob
                        : (isTa ? 'அட்டைகளைத் தட்டி ஒரே ஒலியை இணையுங்கள்!' : 'Tap cards, listen, and match the pairs!'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 14,
                      crossAxisSpacing: 14,
                      childAspectRatio: 1.05,
                      children: _cards.map((card) {
                        final inst = SeedCatalog.instrumentById(card.instrumentId);
                        final showFace = card.revealed || card.matched;
                        return InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: () => _tapCard(card),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            decoration: BoxDecoration(
                              color: showFace
                                  ? (card.matched ? inst.color.withValues(alpha: 0.25) : inst.softColor)
                                  : AppColors.lavenderSoft,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: showFace ? inst.color : AppColors.lavenderAccent.withValues(alpha: 0.45),
                                width: card.matched ? 3.5 : 2,
                              ),
                            ),
                            child: Center(
                              child: showFace
                                  ? Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        InstrumentArt(instrumentId: inst.id, color: inst.color, size: 70),
                                        const SizedBox(height: 4),
                                        Text(inst.nameFor(widget.controller.prefs.language),
                                            style: const TextStyle(fontWeight: FontWeight.w800)),
                                      ],
                                    )
                                  : const Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.music_note_rounded, size: 46, color: AppColors.lavenderAccent),
                                        SizedBox(height: 4),
                                        Text('?', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.lavenderAccent)),
                                      ],
                                    ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      backgroundColor: _won ? AppColors.amberAccent : AppColors.tealPrimary,
                    ),
                    onPressed: () => setState(_setupRound),
                    icon: const Icon(Icons.refresh_rounded),
                    label: Text(_won ? s.next : s.restart),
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
