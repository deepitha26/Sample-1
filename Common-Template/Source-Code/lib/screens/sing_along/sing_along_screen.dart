import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../../app_state.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/duration_formatter.dart';
import '../../data/models/app_models.dart';
import '../../data/seed/seed_catalog.dart';
import '../../services/audio/audio_service.dart';
import '../../widgets/characters/creature_painter.dart';
import '../../widgets/characters/instrument_painter.dart';
import '../../widgets/karaoke/karaoke_lyrics_view.dart';

/// Complete Interactive Music Player & Karaoke Sing-Along screen:
/// Play, Pause, Stop, Replay, Next, Previous, Seek, Volume, Background Music toggle,
/// synchronized animated mascot, word & line karaoke highlighting, tap-along instruments,
/// and star rewards on rhyme completion.
class SingAlongScreen extends StatefulWidget {
  final AppController controller;
  final List<Rhyme> playlist;
  final int initialIndex;

  const SingAlongScreen({
    super.key,
    required this.controller,
    required this.playlist,
    required this.initialIndex,
  });

  @override
  State<SingAlongScreen> createState() => _SingAlongScreenState();
}

class _SingAlongScreenState extends State<SingAlongScreen>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  late int _index;
  bool _showMixer = false;
  bool _awardedForCurrent = false;
  late final AnimationController _mascotDance;

  Rhyme get _rhyme => widget.playlist[_index];
  RhymeLanguageVariant get _variant => _rhyme.primaryVariant;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _index = widget.initialIndex.clamp(0, widget.playlist.length - 1);
    _mascotDance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _loadCurrent(autoPlay: false);
    widget.controller.audio.playbackState.addListener(_onPlaybackChanged);
  }

  void _onPlaybackChanged() {
    final snap = widget.controller.audio.playbackState.value;
    if (snap.isPlaying && !widget.controller.prefs.reducedMotion) {
      if (!_mascotDance.isAnimating) _mascotDance.repeat(reverse: true);
    } else {
      _mascotDance.stop();
    }
    if (snap.status == PlaybackStatus.completed && !_awardedForCurrent) {
      _awardedForCurrent = true;
      widget.controller.markRhymeCompleted(_rhyme.id);
      widget.controller.audio.playCueSound('audio/instruments/chime_yay.wav');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: AppColors.amberAccent,
            content: Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.white),
                const SizedBox(width: 8),
                Text(widget.controller.strings.starEarned,
                    style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
              ],
            ),
          ),
        );
      }
    }
  }

  Future<void> _loadCurrent({required bool autoPlay}) async {
    _awardedForCurrent = false;
    await widget.controller.recordRhymeOpened(_rhyme.id);
    await widget.controller.audio.loadRhyme(_variant.audioTrack);
    if (autoPlay && mounted) {
      await widget.controller.audio.playRhyme();
    }
  }

  void _goRelative(int delta) {
    final next = (_index + delta + widget.playlist.length) % widget.playlist.length;
    setState(() => _index = next);
    _loadCurrent(autoPlay: false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      widget.controller.audio.handleAppLifecyclePause();
    }
  }

  @override
  void dispose() {
    widget.controller.audio.playbackState.removeListener(_onPlaybackChanged);
    WidgetsBinding.instance.removeObserver(this);
    _mascotDance.dispose();
    widget.controller.audio.releaseRhyme();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final s = widget.controller.strings;
        final prefs = widget.controller.prefs;
        final isFav = widget.controller.progress.favoriteRhymeIds.contains(_rhyme.id);
        final mascot = SeedCatalog.creatureById(_rhyme.mascotId);

        return Scaffold(
          appBar: AppBar(
            leadingWidth: 92,
            leading: TextButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, size: 22),
              label: Text(s.exit, style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            title: Text(
              _variant.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? AppColors.coralAccent : null,
                ),
                onPressed: () => widget.controller.toggleFavorite(_rhyme.id),
              ),
              IconButton(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Icon(_showMixer ? Icons.tune_rounded : Icons.volume_up_rounded),
                onPressed: () => setState(() => _showMixer = !_showMixer),
              ),
            ],
          ),
          body: SafeArea(
            child: ValueListenableBuilder<AudioPlaybackSnapshot>(
              valueListenable: widget.controller.audio.playbackState,
              builder: (context, snap, _) {
                final durationMs = snap.duration.inMilliseconds > 0
                    ? snap.duration.inMilliseconds
                    : _variant.audioTrack.durationMs;
                final posMs = snap.position.inMilliseconds.clamp(0, durationMs);
                final isUnavailable = snap.status == PlaybackStatus.unavailable || !_variant.audioTrack.isAvailable;

                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Illustrated banner with animated dancing mascot!
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: AspectRatio(
                          aspectRatio: 16 / 8.5,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                _rhyme.coverAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(color: _rhyme.accentColor.withValues(alpha: 0.25)),
                              ),
                              Positioned(
                                right: 16,
                                bottom: 10,
                                child: AnimatedBuilder(
                                  animation: _mascotDance,
                                  builder: (_, child) {
                                    final bob = prefs.reducedMotion
                                        ? 0.0
                                        : math.sin(_mascotDance.value * math.pi) * -10.0;
                                    final tilt = prefs.reducedMotion
                                        ? 0.0
                                        : (math.sin(_mascotDance.value * math.pi * 2) * 0.07);
                                    return Transform.translate(
                                      offset: Offset(0, bob),
                                      child: Transform.rotate(angle: tilt, child: child),
                                    );
                                  },
                                  child: GestureDetector(
                                    onTap: () => widget.controller.playCreatureSound(mascot),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.90),
                                        shape: BoxShape.circle,
                                      ),
                                      child: CreatureArt(creatureId: mascot.id, primaryColor: mascot.color, size: 70),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (isUnavailable)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(color: AppColors.coralSoft, borderRadius: BorderRadius.circular(18)),
                          child: Text(s.missingAudioBody, style: const TextStyle(color: AppColors.inkDark)),
                        ),
                      if (_showMixer)
                        Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: [
                                _volRow(Icons.music_note_rounded, s.musicVolume, prefs.musicVolume, widget.controller.setMusicVolume),
                                _volRow(Icons.piano_rounded, s.instrumentVolume, prefs.instrumentVolume, widget.controller.setInstrumentVolume),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(s.bgMusicLabel),
                                  value: prefs.backgroundMusicEnabled,
                                  onChanged: widget.controller.setBackgroundMusicEnabled,
                                ),
                              ],
                            ),
                          ),
                        ),
                      // Karaoke lyrics view
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                          child: KaraokeLyricsView(
                            segments: _variant.lyrics,
                            positionMs: posMs,
                            accentColor: _rhyme.accentColor,
                            reducedMotion: prefs.reducedMotion,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Seek bar
                      Row(
                        children: [
                          Text(formatMmSs(posMs), style: Theme.of(context).textTheme.bodyMedium),
                          Expanded(
                            child: Slider(
                              value: posMs.toDouble(),
                              min: 0,
                              max: durationMs > 0 ? durationMs.toDouble() : 1,
                              onChanged: isUnavailable
                                  ? null
                                  : (v) => widget.controller.audio.seekRhyme(Duration(milliseconds: v.round())),
                            ),
                          ),
                          Text(formatMmSs(durationMs), style: Theme.of(context).textTheme.bodyMedium),
                        ],
                      ),
                      // Complete Music Player Transport Bar (Prev, Stop, Play/Pause, Replay, Next)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          IconButton.filledTonal(
                            tooltip: s.previous,
                            constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
                            onPressed: widget.playlist.length > 1 ? () => _goRelative(-1) : null,
                            icon: const Icon(Icons.skip_previous_rounded, size: 28),
                          ),
                          IconButton.filledTonal(
                            tooltip: s.stop,
                            constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
                            onPressed: isUnavailable ? null : widget.controller.audio.stopRhyme,
                            icon: const Icon(Icons.stop_rounded, size: 28),
                          ),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(138, 60),
                              backgroundColor: _rhyme.accentColor,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            ),
                            onPressed: isUnavailable
                                ? null
                                : () => snap.isPlaying
                                    ? widget.controller.audio.pauseRhyme()
                                    : widget.controller.audio.playRhyme(),
                            icon: Icon(snap.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 34),
                            label: Text(snap.isPlaying ? s.pause : s.play,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                          ),
                          IconButton.filledTonal(
                            tooltip: s.replay,
                            constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
                            onPressed: isUnavailable ? null : widget.controller.audio.replayRhyme,
                            icon: const Icon(Icons.replay_rounded, size: 26),
                          ),
                          IconButton.filledTonal(
                            tooltip: s.next,
                            constraints: const BoxConstraints(minWidth: 50, minHeight: 50),
                            onPressed: widget.playlist.length > 1 ? () => _goRelative(1) : null,
                            icon: const Icon(Icons.skip_next_rounded, size: 28),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Tap-along instruments accompanying rhyme without restarting main track!
                      Text(s.tapFriendsHint, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 124,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: SeedCatalog.instruments.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final inst = SeedCatalog.instruments[idx];
                            return SizedBox(
                              width: 98,
                              child: InteractiveInstrumentTile(
                                instrument: inst,
                                label: inst.nameFor(prefs.language),
                                reducedMotion: prefs.reducedMotion,
                                artSize: 52,
                                onTap: () => widget.controller.recordInstrumentTap(inst.id),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _volRow(IconData icon, String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        Icon(icon, size: 22),
        const SizedBox(width: 8),
        SizedBox(width: 120, child: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600))),
        Expanded(
          child: Slider(
            value: value.clamp(0.0, AppConstants.maxSafeVolumeCap),
            min: 0.0,
            max: AppConstants.maxSafeVolumeCap,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}
