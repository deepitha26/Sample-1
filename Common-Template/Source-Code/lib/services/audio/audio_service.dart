import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/app_models.dart';

/// Deterministic karaoke lookup used by both Sing-Along UI and unit tests.
class KaraokeTimingHelper {
  KaraokeTimingHelper._();

  static int activeLineIndex(List<LyricSegment> segments, int positionMs) {
    if (segments.isEmpty || positionMs < 0) return -1;
    if (positionMs < segments.first.startMs) return -1;
    for (var i = 0; i < segments.length; i++) {
      final seg = segments[i];
      if (positionMs >= seg.startMs && positionMs < seg.endMs) return i;
      if (i + 1 < segments.length &&
          positionMs >= seg.endMs &&
          positionMs < segments[i + 1].startMs) {
        return i;
      }
    }
    return segments.length - 1;
  }

  static int activeWordIndex(LyricSegment segment, int positionMs) {
    if (segment.words.isEmpty) return -1;
    for (var i = 0; i < segment.words.length; i++) {
      final word = segment.words[i];
      if (positionMs >= word.startMs && positionMs < word.endMs) return i;
    }
    if (positionMs >= segment.endMs) return segment.words.length - 1;
    return -1;
  }
}

enum PlaybackStatus { idle, loading, playing, paused, completed, unavailable }

class AudioPlaybackSnapshot {
  final PlaybackStatus status;
  final Duration position;
  final Duration duration;
  final String? errorMessage;

  const AudioPlaybackSnapshot({
    this.status = PlaybackStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.errorMessage,
  });

  bool get isPlaying => status == PlaybackStatus.playing;
}

abstract class AudioEngine {
  ValueListenable<AudioPlaybackSnapshot> get playbackState;

  Future<void> initialize();
  Future<void> preloadInstruments();
  Future<bool> loadRhyme(AudioTrackMetadata track);
  Future<void> playRhyme();
  Future<void> pauseRhyme();
  Future<void> stopRhyme();
  Future<void> seekRhyme(Duration position);
  Future<void> replayRhyme();
  Future<void> releaseRhyme();
  Future<void> playInstrument(InstrumentId id);
  Future<void> playCueSound(String assetRelativePath);
  Future<void> setMix({
    required double musicVolume,
    required double instrumentVolume,
    required bool isMuted,
    required bool backgroundMusicEnabled,
  });
  Future<void> handleAppLifecyclePause();
  Future<void> dispose();
}

/// Offline-first audio engine with dedicated rhyme player + 4-voice polyphony SFX pool.
class RealAudioService implements AudioEngine {
  final ValueNotifier<AudioPlaybackSnapshot> _snapshot =
      ValueNotifier(const AudioPlaybackSnapshot());

  AudioPlayer? _musicPlayer;
  final List<AudioPlayer> _sfxPool = [];
  int _nextPoolIndex = 0;
  int _activeVoices = 0;
  DateTime _lastTapAt = DateTime.fromMillisecondsSinceEpoch(0);
  bool _preloaded = false;
  bool _disposed = false;

  double _musicVolume = AppConstants.defaultMusicVolume;
  double _instrumentVolume = AppConstants.defaultInstrumentVolume;
  bool _isMuted = false;
  bool _bgMusicEnabled = true;

  StreamSubscription<Duration>? _posSub;
  StreamSubscription<Duration>? _durSub;
  StreamSubscription<PlayerState>? _stateSub;
  StreamSubscription<void>? _completeSub;
  AudioTrackMetadata? _loadedTrack;

  @override
  ValueListenable<AudioPlaybackSnapshot> get playbackState => _snapshot;

  @override
  Future<void> initialize() async {
    if (_disposed) return;
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: false,
            stayAwake: false,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
        ),
      );
    } catch (_) {}
    _ensureMusicPlayer();
    await preloadInstruments();
  }

  AudioPlayer _ensureMusicPlayer() {
    if (_musicPlayer != null) return _musicPlayer!;
    final player = AudioPlayer(playerId: 'rnr_music_main');
    _posSub = player.onPositionChanged.listen((pos) {
      if (_disposed) return;
      _snapshot.value = AudioPlaybackSnapshot(
        status: _snapshot.value.status,
        position: pos,
        duration: _snapshot.value.duration,
      );
    });
    _durSub = player.onDurationChanged.listen((dur) {
      if (_disposed) return;
      _snapshot.value = AudioPlaybackSnapshot(
        status: _snapshot.value.status,
        position: _snapshot.value.position,
        duration: dur,
      );
    });
    _stateSub = player.onPlayerStateChanged.listen((state) {
      if (_disposed || _snapshot.value.status == PlaybackStatus.unavailable) return;
      final mapped = switch (state) {
        PlayerState.playing => PlaybackStatus.playing,
        PlayerState.paused => PlaybackStatus.paused,
        PlayerState.completed => PlaybackStatus.completed,
        _ => _snapshot.value.status,
      };
      _snapshot.value = AudioPlaybackSnapshot(
        status: mapped,
        position: _snapshot.value.position,
        duration: _snapshot.value.duration,
      );
    });
    _completeSub = player.onPlayerComplete.listen((_) {
      if (_disposed) return;
      _snapshot.value = AudioPlaybackSnapshot(
        status: PlaybackStatus.completed,
        position: _snapshot.value.duration,
        duration: _snapshot.value.duration,
      );
    });
    _musicPlayer = player;
    return player;
  }

  @override
  Future<void> preloadInstruments() async {
    if (_preloaded || _disposed) return;
    _preloaded = true;
    try {
      for (var i = 0; i < AppConstants.maxSimultaneousInstrumentVoices; i++) {
        final sfx = AudioPlayer(playerId: 'rnr_sfx_$i');
        await sfx.setPlayerMode(PlayerMode.lowLatency);
        await sfx.setReleaseMode(ReleaseMode.stop);
        _sfxPool.add(sfx);
      }
      for (final inst in InstrumentId.values) {
        await AudioCache.instance.load(inst.audioAsset);
      }
    } catch (_) {}
  }

  double get _effectiveMusicVolume =>
      (_isMuted || !_bgMusicEnabled) ? 0.0 : _musicVolume.clamp(0.0, AppConstants.maxSafeVolumeCap);

  double get _effectiveInstrumentVolume {
    if (_isMuted) return 0.0;
    final scale = _activeVoices >= 2 ? AppConstants.polyphonyHeadroomScale : 1.0;
    return (_instrumentVolume * scale).clamp(0.0, AppConstants.maxSafeVolumeCap);
  }

  @override
  Future<bool> loadRhyme(AudioTrackMetadata track) async {
    if (_disposed) return false;
    _loadedTrack = track;
    if (!track.isAvailable) {
      _snapshot.value = AudioPlaybackSnapshot(
        status: PlaybackStatus.unavailable,
        duration: Duration(milliseconds: track.durationMs),
        errorMessage: 'Asset unavailable',
      );
      return false;
    }
    _snapshot.value = AudioPlaybackSnapshot(
      status: PlaybackStatus.loading,
      duration: Duration(milliseconds: track.durationMs),
    );
    try {
      final player = _ensureMusicPlayer();
      await player.stop();
      await player.setVolume(_effectiveMusicVolume);
      await player.setSource(AssetSource(track.assetPath));
      _snapshot.value = AudioPlaybackSnapshot(
        status: PlaybackStatus.paused,
        position: Duration.zero,
        duration: Duration(milliseconds: track.durationMs),
      );
      return true;
    } catch (e) {
      _snapshot.value = AudioPlaybackSnapshot(
        status: PlaybackStatus.unavailable,
        duration: Duration(milliseconds: track.durationMs),
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  @override
  Future<void> playRhyme() async {
    if (_disposed || _musicPlayer == null) return;
    if (_snapshot.value.status == PlaybackStatus.unavailable) return;
    try {
      if (_snapshot.value.status == PlaybackStatus.completed) {
        await _musicPlayer!.seek(Duration.zero);
      }
      await _musicPlayer!.setVolume(_effectiveMusicVolume);
      await _musicPlayer!.resume();
      _snapshot.value = AudioPlaybackSnapshot(
        status: PlaybackStatus.playing,
        position: _snapshot.value.position,
        duration: _snapshot.value.duration,
      );
    } catch (_) {
      _snapshot.value = AudioPlaybackSnapshot(
        status: PlaybackStatus.unavailable,
        duration: _snapshot.value.duration,
      );
    }
  }

  @override
  Future<void> pauseRhyme() async {
    if (_disposed || _musicPlayer == null) return;
    try {
      await _musicPlayer!.pause();
      if (_snapshot.value.status != PlaybackStatus.unavailable) {
        _snapshot.value = AudioPlaybackSnapshot(
          status: PlaybackStatus.paused,
          position: _snapshot.value.position,
          duration: _snapshot.value.duration,
        );
      }
    } catch (_) {}
  }

  @override
  Future<void> stopRhyme() async {
    if (_disposed || _musicPlayer == null) return;
    try {
      await _musicPlayer!.pause();
      await _musicPlayer!.seek(Duration.zero);
      if (_snapshot.value.status != PlaybackStatus.unavailable) {
        _snapshot.value = AudioPlaybackSnapshot(
          status: PlaybackStatus.paused,
          position: Duration.zero,
          duration: _snapshot.value.duration,
        );
      }
    } catch (_) {}
  }

  @override
  Future<void> seekRhyme(Duration position) async {
    if (_disposed || _musicPlayer == null) return;
    final dur = _snapshot.value.duration;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (dur > Duration.zero && position > dur ? dur : position);
    try {
      await _musicPlayer!.seek(clamped);
      _snapshot.value = AudioPlaybackSnapshot(
        status: _snapshot.value.status,
        position: clamped,
        duration: dur,
      );
    } catch (_) {}
  }

  @override
  Future<void> replayRhyme() async {
    if (_disposed || _musicPlayer == null) return;
    if (_loadedTrack == null || !_loadedTrack!.isAvailable) return;
    await seekRhyme(Duration.zero);
    await playRhyme();
  }

  @override
  Future<void> releaseRhyme() async {
    if (_disposed) return;
    try {
      await _musicPlayer?.stop();
    } catch (_) {}
    _loadedTrack = null;
    _snapshot.value = const AudioPlaybackSnapshot(status: PlaybackStatus.idle);
  }

  @override
  Future<void> playInstrument(InstrumentId id) => playCueSound(id.audioAsset);

  @override
  Future<void> playCueSound(String assetRelativePath) async {
    if (_disposed || _isMuted || _instrumentVolume <= 0.01) return;
    final now = DateTime.now();
    if (now.difference(_lastTapAt).inMilliseconds < AppConstants.minTapGapMs) return;
    _lastTapAt = now;

    if (_sfxPool.isEmpty) {
      await preloadInstruments();
      if (_sfxPool.isEmpty) return;
    }

    final player = _sfxPool[_nextPoolIndex];
    _nextPoolIndex = (_nextPoolIndex + 1) % _sfxPool.length;
    _activeVoices = (_activeVoices + 1).clamp(1, AppConstants.maxSimultaneousInstrumentVoices);

    try {
      await player.stop();
      await player.setVolume(_effectiveInstrumentVolume);
      await player.play(AssetSource(assetRelativePath));
    } catch (_) {
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 450), () {
        if (!_disposed && _activeVoices > 0) _activeVoices--;
      });
    }
  }

  @override
  Future<void> setMix({
    required double musicVolume,
    required double instrumentVolume,
    required bool isMuted,
    required bool backgroundMusicEnabled,
  }) async {
    _musicVolume = musicVolume.clamp(0.0, AppConstants.maxSafeVolumeCap);
    _instrumentVolume = instrumentVolume.clamp(0.0, AppConstants.maxSafeVolumeCap);
    _isMuted = isMuted;
    _bgMusicEnabled = backgroundMusicEnabled;
    try {
      await _musicPlayer?.setVolume(_effectiveMusicVolume);
    } catch (_) {}
  }

  @override
  Future<void> handleAppLifecyclePause() async {
    if (_snapshot.value.isPlaying) await pauseRhyme();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _posSub?.cancel();
    await _durSub?.cancel();
    await _stateSub?.cancel();
    await _completeSub?.cancel();
    await _musicPlayer?.dispose();
    for (final sfx in _sfxPool) {
      await sfx.dispose();
    }
    _sfxPool.clear();
    _snapshot.dispose();
  }
}

class FakeAudioService implements AudioEngine {
  final ValueNotifier<AudioPlaybackSnapshot> _snapshot =
      ValueNotifier(const AudioPlaybackSnapshot());
  final List<InstrumentId> playedInstruments = [];
  final List<String> playedCues = [];
  int playCalls = 0;
  int pauseCalls = 0;
  int stopCalls = 0;
  int replayCalls = 0;
  int releaseCalls = 0;
  bool lastMuted = false;

  @override
  ValueListenable<AudioPlaybackSnapshot> get playbackState => _snapshot;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> preloadInstruments() async {}

  @override
  Future<bool> loadRhyme(AudioTrackMetadata track) async {
    _snapshot.value = AudioPlaybackSnapshot(
      status: track.isAvailable ? PlaybackStatus.paused : PlaybackStatus.unavailable,
      duration: Duration(milliseconds: track.durationMs),
    );
    return track.isAvailable;
  }

  @override
  Future<void> playRhyme() async {
    playCalls++;
    if (_snapshot.value.status == PlaybackStatus.unavailable) return;
    _snapshot.value = AudioPlaybackSnapshot(
      status: PlaybackStatus.playing,
      position: _snapshot.value.position,
      duration: _snapshot.value.duration,
    );
  }

  @override
  Future<void> pauseRhyme() async {
    pauseCalls++;
    if (_snapshot.value.status == PlaybackStatus.unavailable) return;
    _snapshot.value = AudioPlaybackSnapshot(
      status: PlaybackStatus.paused,
      position: _snapshot.value.position,
      duration: _snapshot.value.duration,
    );
  }

  @override
  Future<void> stopRhyme() async {
    stopCalls++;
    _snapshot.value = AudioPlaybackSnapshot(
      status: PlaybackStatus.paused,
      position: Duration.zero,
      duration: _snapshot.value.duration,
    );
  }

  @override
  Future<void> seekRhyme(Duration position) async {
    _snapshot.value = AudioPlaybackSnapshot(
      status: _snapshot.value.status,
      position: position,
      duration: _snapshot.value.duration,
    );
  }

  @override
  Future<void> replayRhyme() async {
    replayCalls++;
    await seekRhyme(Duration.zero);
    await playRhyme();
  }

  @override
  Future<void> releaseRhyme() async {
    releaseCalls++;
    _snapshot.value = const AudioPlaybackSnapshot(status: PlaybackStatus.idle);
  }

  @override
  Future<void> playInstrument(InstrumentId id) async {
    playedInstruments.add(id);
    playedCues.add(id.audioAsset);
  }

  @override
  Future<void> playCueSound(String assetRelativePath) async {
    playedCues.add(assetRelativePath);
  }

  @override
  Future<void> setMix({
    required double musicVolume,
    required double instrumentVolume,
    required bool isMuted,
    required bool backgroundMusicEnabled,
  }) async {
    lastMuted = isMuted;
  }

  @override
  Future<void> handleAppLifecyclePause() => pauseRhyme();

  void emitPosition(Duration pos) {
    _snapshot.value = AudioPlaybackSnapshot(
      status: _snapshot.value.status,
      position: pos,
      duration: _snapshot.value.duration,
    );
  }

  void emitCompleted() {
    _snapshot.value = AudioPlaybackSnapshot(
      status: PlaybackStatus.completed,
      position: _snapshot.value.duration,
      duration: _snapshot.value.duration,
    );
  }

  @override
  Future<void> dispose() async => _snapshot.dispose();
}
