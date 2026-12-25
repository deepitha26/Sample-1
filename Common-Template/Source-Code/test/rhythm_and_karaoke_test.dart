import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:rhymes_and_rhythms/core/l10n/app_strings.dart';
import 'package:rhymes_and_rhythms/core/utils/duration_formatter.dart';
import 'package:rhymes_and_rhythms/core/utils/rhyme_validator.dart';
import 'package:rhymes_and_rhythms/data/models/app_models.dart';
import 'package:rhymes_and_rhythms/data/repositories/preferences_repository.dart';
import 'package:rhymes_and_rhythms/data/repositories/rhyme_catalog_repository.dart';
import 'package:rhymes_and_rhythms/data/seed/seed_catalog.dart';
import 'package:rhymes_and_rhythms/services/audio/audio_service.dart';
import 'package:rhymes_and_rhythms/services/rhythm/rhythm_scoring.dart';

class _MissingAudioBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => throw FlutterError('Missing: $key');

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    if (key.endsWith('rhyme_timings.json')) return jsonEncode({'rhymes': {}});
    if (key.endsWith('attributions.json')) return jsonEncode({'items': []});
    throw FlutterError('Missing string: $key');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Complete 20-rhyme catalogue & bundled SFX verification', () {
    test('loads all 10 English and 10 Tamil rhymes with zero validation issues', () async {
      final repo = RhymeCatalogRepository(bundle: rootBundle);
      final loaded = await repo.loadCatalog();
      expect(loaded.rhymes.length, 20);
      expect(loaded.rhymes.where((r) => r.hasLanguage(AppLanguage.en)).length, 10);
      expect(loaded.rhymes.where((r) => r.hasLanguage(AppLanguage.ta)).length, 10);
      expect(loaded.validationIssues, isEmpty);
      for (final rhyme in loaded.rhymes) {
        expect(rhyme.primaryVariant.audioTrack.isAvailable, isTrue, reason: rhyme.id);
        expect(rhyme.primaryVariant.lyrics, isNotEmpty, reason: rhyme.id);
      }
    });

    test('all 7 instruments, 10 animals, and 6 birds reference real bundled WAV files', () async {
      expect(SeedCatalog.instruments.length, 7);
      expect(SeedCatalog.animals.length, 10);
      expect(SeedCatalog.birds.length, 6);

      for (final inst in SeedCatalog.instruments) {
        final data = await rootBundle.load('assets/${inst.audioAsset}');
        expect(data.lengthInBytes, greaterThan(44), reason: inst.audioAsset);
      }
      for (final c in SeedCatalog.allCreatures) {
        final data = await rootBundle.load('assets/${c.audioAsset}');
        expect(data.lengthInBytes, greaterThan(44), reason: c.audioAsset);
      }
    });

    test('marks tracks unavailable gracefully if audio is missing', () async {
      final repo = RhymeCatalogRepository(bundle: _MissingAudioBundle());
      final loaded = await repo.loadCatalog();
      expect(loaded.rhymes.length, 20);
      for (final rhyme in loaded.rhymes) {
        expect(rhyme.primaryVariant.audioTrack.isAvailable, isFalse);
      }
    });
  });

  group('KaraokeTimingHelper & validator', () {
    const segments = [
      LyricSegment(
        text: 'Line one',
        startMs: 400,
        endMs: 2400,
        words: [
          WordTiming(text: 'Line', startMs: 400, endMs: 1200),
          WordTiming(text: 'one', startMs: 1200, endMs: 2400),
        ],
      ),
      LyricSegment(
        text: 'Line two',
        startMs: 3000,
        endMs: 5000,
        words: [
          WordTiming(text: 'Line', startMs: 3000, endMs: 4000),
          WordTiming(text: 'two', startMs: 4000, endMs: 5000),
        ],
      ),
    ];

    test('selects accurate line and word across intro, seek, pause, and end', () {
      expect(KaraokeTimingHelper.activeLineIndex(segments, 100), -1);
      expect(KaraokeTimingHelper.activeLineIndex(segments, 400), 0);
      expect(KaraokeTimingHelper.activeWordIndex(segments[0], 1500), 1);
      expect(KaraokeTimingHelper.activeLineIndex(segments, 2700), 0);
      expect(KaraokeTimingHelper.activeLineIndex(segments, 4200), 1);
      expect(KaraokeTimingHelper.activeWordIndex(segments[1], 4200), 1);
      expect(KaraokeTimingHelper.activeLineIndex(segments, 9000), 1);
    });

    test('detects overlapping timing issues', () {
      const bad = RhymeLanguageVariant(
        language: AppLanguage.en,
        title: 'Bad',
        transliteration: 'Bad',
        parentSummary: '',
        audioTrack: AudioTrackMetadata(assetPath: 'audio/x.wav', durationMs: 2000),
        lyrics: [
          LyricSegment(text: 'A', startMs: 0, endMs: 1500),
          LyricSegment(text: 'B', startMs: 1000, endMs: 2500),
        ],
        licenseNote: '',
      );
      expect(AssetAndTimingValidator.validateVariant('bad', bad).length, greaterThanOrEqualTo(2));
    });
  });

  group('RhythmScoring & progression', () {
    test('evaluates drum/bell/clap repeat attempts accurately', () {
      final ok = RhythmScoring.evaluateRepeatAttempt(['drums', 'clap'], ['drums', 'clap']);
      expect(ok.isExactMatch, isTrue);
      final part = RhythmScoring.evaluateRepeatAttempt(['drums', 'bells'], ['drums', 'clap']);
      expect(part.isExactMatch, isFalse);
      expect(part.matchedCount, 1);
    });

    test('uses forgiving beat windows and smooth difficulty progression', () {
      expect(RhythmScoring.evaluateBeatTap(elapsedMs: 1150, beatIntervalMs: 1000), BeatMatchResult.onBeat);
      expect(
        RhythmScoring.nextUnlockedLevel(currentUnlocked: DifficultyLevel.gentle, completedInCurrentLevel: 2),
        DifficultyLevel.steady,
      );
    });
  });

  group('Preferences & Progress persistence', () {
    test('persists sound, mute, silent, bg music, notifications, stars & badges', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = PreferencesRepository();

      const prefs = ParentPreferences(
        language: AppLanguage.ta,
        soundEnabled: false,
        isMuted: true,
        silentMode: true,
        backgroundMusicEnabled: false,
        notificationsEnabled: true,
        sessionReminderMinutes: 15,
      );
      await repo.savePreferences(prefs);
      final loaded = await repo.loadPreferences();
      expect(loaded.language, AppLanguage.ta);
      expect(loaded.soundEnabled, isFalse);
      expect(loaded.isMuted, isTrue);
      expect(loaded.silentMode, isTrue);
      expect(loaded.backgroundMusicEnabled, isFalse);
      expect(loaded.notificationsEnabled, isTrue);
      expect(loaded.isAudioSuppressed, isTrue);

      const prog = AppProgress(
        favoriteRhymeIds: {'ta_nila_nila'},
        recentlyPlayedIds: ['en_twinkle', 'ta_nila_nila'],
        completedRhymeIds: {'en_twinkle'},
        earnedBadgeIds: {'badge_first_rhyme'},
        gameCompletions: {'rhythm_tap': 2},
        stars: 5,
      );
      await repo.saveProgress(prog);
      final loadedProg = await repo.loadProgress();
      expect(loadedProg.stars, 5);
      expect(loadedProg.totalGamesCompleted, 2);
      expect(loadedProg.recentlyPlayedIds.first, 'en_twinkle');
      expect(formatMmSs(65000), '1:05');
      expect(const AppStrings(AppLanguage.ta).tamilCardTitle, 'TAMIL');
    });
  });
}
