import 'dart:math';
import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/app_models.dart';
import '../../data/seed/seed_catalog.dart';
import '../../widgets/characters/creature_painter.dart';
import '../../widgets/characters/instrument_painter.dart';

/// Shared playable engine for Game 1 (Instrument Sound Matching) and
/// Game 4 (Musical Instrument Quiz with Easy/Medium/Fun+ levels).
class InstrumentMatchGameScreen extends StatefulWidget {
  final AppController controller;
  final String gameId;
  final String badgeId;
  final String title;
  final bool showQuizHeader;

  const InstrumentMatchGameScreen({
    super.key,
    required this.controller,
    required this.gameId,
    required this.badgeId,
    required this.title,
    this.showQuizHeader = false,
  });

  @override
  State<InstrumentMatchGameScreen> createState() => _InstrumentMatchGameScreenState();
}

class _InstrumentMatchGameScreenState extends State<InstrumentMatchGameScreen> {
  final _rng = Random();
  DifficultyLevel _level = DifficultyLevel.gentle;
  int _round = 1;
  int _score = 0;
  late InstrumentItem _target;
  late List<InstrumentItem> _options;
  String? _feedback;
  bool _answeredRight = false;

  int get _maxRounds => 4;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final pool = switch (_level) {
      DifficultyLevel.gentle => SeedCatalog.instruments.take(4).toList(),
      DifficultyLevel.steady => SeedCatalog.instruments.take(6).toList(),
      DifficultyLevel.playful => List<InstrumentItem>.from(SeedCatalog.instruments),
    };
    pool.shuffle(_rng);
    _options = pool.take(4).toList();
    _target = _options[_rng.nextInt(_options.length)];
    _feedback = null;
    _answeredRight = false;
  }

  void _playTarget() {
    widget.controller.audio.playInstrument(_target.id);
  }

  Future<void> _pick(InstrumentItem choice) async {
    if (_answeredRight) return;
    final s = widget.controller.strings;
    if (choice.id == _target.id) {
      await widget.controller.audio.playCueSound('audio/instruments/chime_yay.wav');
      setState(() {
        _answeredRight = true;
        _score++;
        _feedback = '${s.greatJob} (${choice.nameFor(widget.controller.prefs.language)})';
      });
      if (_round >= _maxRounds) {
        await widget.controller.recordGameCompleted(widget.gameId, badgeId: widget.badgeId, starsAwarded: 3);
      }
    } else {
      await widget.controller.audio.playCueSound('audio/instruments/soft_try.wav');
      setState(() => _feedback = s.tryAgainGentle);
    }
  }

  void _nextRound() {
    setState(() {
      if (_round >= _maxRounds) {
        _round = 1;
        _score = 0;
      } else {
        _round++;
      }
      _newRound();
    });
    _playTarget();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final prefs = widget.controller.prefs;

        return Scaffold(
          appBar: AppBar(title: Text(widget.title)),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      ChoiceChip(
                        selected: _level == DifficultyLevel.gentle,
                        label: Text(s.levelGentle),
                        onSelected: (_) => setState(() {
                          _level = DifficultyLevel.gentle;
                          _round = 1;
                          _score = 0;
                          _newRound();
                        }),
                      ),
                      ChoiceChip(
                        selected: _level == DifficultyLevel.steady,
                        label: Text(s.levelSteady),
                        onSelected: (_) => setState(() {
                          _level = DifficultyLevel.steady;
                          _round = 1;
                          _score = 0;
                          _newRound();
                        }),
                      ),
                      ChoiceChip(
                        selected: _level == DifficultyLevel.playful,
                        label: Text(s.levelPlayful),
                        onSelected: (_) => setState(() {
                          _level = DifficultyLevel.playful;
                          _round = 1;
                          _score = 0;
                          _newRound();
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            widget.showQuizHeader
                                ? '${s.roundLabel} $_round/$_maxRounds  •  ★ $_score'
                                : '${s.roundLabel} $_round/$_maxRounds',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(190, 56),
                              backgroundColor: AppColors.tealPrimary,
                            ),
                            onPressed: _playTarget,
                            icon: const Icon(Icons.volume_up_rounded, size: 28),
                            label: Text(s.listenSound, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          ),
                          if (_feedback != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _feedback!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: _answeredRight ? AppColors.tealPrimary : AppColors.coralAccent,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                      children: _options.map((inst) {
                        return InteractiveInstrumentTile(
                          instrument: inst,
                          label: inst.nameFor(prefs.language),
                          isHighlighted: _answeredRight && inst.id == _target.id,
                          reducedMotion: prefs.reducedMotion,
                          artSize: 78,
                          onTap: () => _pick(inst),
                        );
                      }).toList(),
                    ),
                  ),
                  if (_answeredRight)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        backgroundColor: AppColors.amberAccent,
                      ),
                      onPressed: _nextRound,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(_round >= _maxRounds ? s.restart : s.next),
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

/// Game 2: Animal & Bird Sound Identification Game with multiple rounds.
class AnimalBirdGameScreen extends StatefulWidget {
  final AppController controller;
  const AnimalBirdGameScreen({super.key, required this.controller});

  @override
  State<AnimalBirdGameScreen> createState() => _AnimalBirdGameScreenState();
}

class _AnimalBirdGameScreenState extends State<AnimalBirdGameScreen> {
  final _rng = Random();
  int _round = 1;
  final int _maxRounds = 4;
  late CreatureItem _target;
  late List<CreatureItem> _options;
  String? _feedback;
  bool _matched = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final pool = List<CreatureItem>.from(SeedCatalog.allCreatures)..shuffle(_rng);
    _options = pool.take(4).toList();
    _target = _options[_rng.nextInt(_options.length)];
    _feedback = null;
    _matched = false;
  }

  void _playSound() => widget.controller.audio.playCueSound(_target.audioAsset);

  Future<void> _pick(CreatureItem choice) async {
    if (_matched) return;
    final s = widget.controller.strings;
    if (choice.id == _target.id) {
      await widget.controller.audio.playCueSound('audio/instruments/chime_yay.wav');
      setState(() {
        _matched = true;
        _feedback = '${s.greatJob} (${choice.nameFor(widget.controller.prefs.language)})';
      });
      if (_round >= _maxRounds) {
        await widget.controller.recordGameCompleted('animal_bird', badgeId: 'badge_animal_friend', starsAwarded: 3);
      }
    } else {
      await widget.controller.audio.playCueSound('audio/instruments/soft_try.wav');
      setState(() => _feedback = s.tryAgainGentle);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final prefs = widget.controller.prefs;

        return Scaffold(
          appBar: AppBar(title: Text(s.game2Title)),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text('${s.roundLabel} $_round/$_maxRounds', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 10),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(190, 56),
                              backgroundColor: const Color(0xFF3B9B54),
                            ),
                            onPressed: _playSound,
                            icon: const Icon(Icons.volume_up_rounded, size: 28),
                            label: Text(s.listenSound, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          ),
                          if (_feedback != null) ...[
                            const SizedBox(height: 10),
                            Text(_feedback!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: _matched ? const Color(0xFF3B9B54) : AppColors.coralAccent,
                                )),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.0,
                      children: _options.map((c) {
                        return InteractiveCreatureTile(
                          creature: c,
                          label: c.nameFor(prefs.language),
                          isHighlighted: _matched && c.id == _target.id,
                          reducedMotion: prefs.reducedMotion,
                          artSize: 78,
                          onTap: () => _pick(c),
                        );
                      }).toList(),
                    ),
                  ),
                  if (_matched)
                    FilledButton.icon(
                      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56), backgroundColor: AppColors.amberAccent),
                      onPressed: () {
                        setState(() {
                          _round = _round >= _maxRounds ? 1 : _round + 1;
                          _newRound();
                        });
                        _playSound();
                      },
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: Text(_round >= _maxRounds ? s.restart : s.next),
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

/// Listening & Musical Learning Activities:
/// Helps toddlers recognize repeated/same vs different sounds and distinguish
/// animals, birds, and musical instruments.
class ListeningLabScreen extends StatefulWidget {
  final AppController controller;
  const ListeningLabScreen({super.key, required this.controller});

  @override
  State<ListeningLabScreen> createState() => _ListeningLabScreenState();
}

class _ListeningLabScreenState extends State<ListeningLabScreen> {
  final _rng = Random();
  late String _soundA;
  late String _soundB;
  late bool _isSame;
  String? _feedback;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _newPair();
  }

  void _newPair() {
    final pool = [
      ...SeedCatalog.instruments.map((e) => e.audioAsset),
      'audio/animals/elephant.wav',
      'audio/animals/cat.wav',
      'audio/birds/sparrow.wav',
    ];
    _soundA = pool[_rng.nextInt(pool.length)];
    _isSame = _rng.nextBool();
    if (_isSame) {
      _soundB = _soundA;
    } else {
      final others = pool.where((e) => e != _soundA).toList();
      _soundB = others[_rng.nextInt(others.length)];
    }
    _feedback = null;
    _completed = false;
  }

  Future<void> _answer(bool guessSame) async {
    final s = widget.controller.strings;
    if (guessSame == _isSame) {
      await widget.controller.audio.playCueSound('audio/instruments/chime_yay.wav');
      await widget.controller.recordListeningActivityCompleted();
      setState(() {
        _completed = true;
        _feedback = s.greatJob;
      });
    } else {
      await widget.controller.audio.playCueSound('audio/instruments/soft_try.wav');
      setState(() => _feedback = s.tryAgainGentle);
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
          appBar: AppBar(title: Text(s.listeningTitle)),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          isTa ? 'இரண்டு ஒலிகளும் ஒரே மாதிரியா?' : 'Are these two sounds the SAME or DIFFERENT?',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 21),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: AppColors.tealPrimary, minimumSize: const Size(128, 60)),
                              onPressed: () => widget.controller.audio.playCueSound(_soundA),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: Text(isTa ? 'ஒலி 1' : 'Sound 1'),
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(backgroundColor: AppColors.lavenderAccent, minimumSize: const Size(128, 60)),
                              onPressed: () => widget.controller.audio.playCueSound(_soundB),
                              icon: const Icon(Icons.volume_up_rounded),
                              label: Text(isTa ? 'ஒலி 2' : 'Sound 2'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                                onPressed: () => _answer(true),
                                icon: const Icon(Icons.check_circle_outline_rounded, color: AppColors.tealPrimary),
                                label: Text(isTa ? 'ஒரே மாதிரி' : 'SAME', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(60)),
                                onPressed: () => _answer(false),
                                icon: const Icon(Icons.compare_arrows_rounded, color: AppColors.coralAccent),
                                label: Text(isTa ? 'வேறு வேறு' : 'DIFFERENT', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                              ),
                            ),
                          ],
                        ),
                        if (_feedback != null) ...[
                          const SizedBox(height: 16),
                          Text(
                            _feedback!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: _completed ? AppColors.tealPrimary : AppColors.coralAccent,
                            ),
                          ),
                        ],
                        if (_completed) ...[
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(backgroundColor: AppColors.amberAccent),
                            onPressed: () => setState(_newPair),
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(s.next),
                          ),
                        ],
                      ],
                    ),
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
