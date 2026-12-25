import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_constants.dart';

enum AppLanguage {
  en('en', 'English', 'English'),
  ta('ta', 'Tamil', 'தமிழ்');

  final String code;
  final String englishName;
  final String nativeName;
  const AppLanguage(this.code, this.englishName, this.nativeName);

  static AppLanguage fromCode(String? code) =>
      code == 'ta' ? AppLanguage.ta : AppLanguage.en;
}

/// All 7 requested musical instruments.
enum InstrumentId {
  piano('piano', 'audio/instruments/piano.wav'),
  drums('drums', 'audio/instruments/drums.wav'),
  guitar('guitar', 'audio/instruments/guitar.wav'),
  flute('flute', 'audio/instruments/flute.wav'),
  xylophone('xylophone', 'audio/instruments/xylophone.wav'),
  bells('bells', 'audio/instruments/bells.wav'),
  tambourine('tambourine', 'audio/instruments/tambourine.wav');

  final String id;
  final String audioAsset;
  const InstrumentId(this.id, this.audioAsset);
}

enum CreatureCategory { animal, bird }

class CreatureItem {
  final String id;
  final String nameEn;
  final String nameTa;
  final String soundLabelEn;
  final String soundLabelTa;
  final CreatureCategory category;
  final String audioAsset;
  final Color color;
  final Color softColor;
  final InstrumentId? pairedInstrument;

  const CreatureItem({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.soundLabelEn,
    required this.soundLabelTa,
    required this.category,
    required this.audioAsset,
    required this.color,
    required this.softColor,
    this.pairedInstrument,
  });

  String nameFor(AppLanguage lang) => lang == AppLanguage.ta ? nameTa : nameEn;
  String soundFor(AppLanguage lang) => lang == AppLanguage.ta ? soundLabelTa : soundLabelEn;
}

enum DifficultyLevel {
  gentle(2, 66),
  steady(3, 76),
  playful(4, 88);

  final int patternLength;
  final int defaultBpm;
  const DifficultyLevel(this.patternLength, this.defaultBpm);
}

class WordTiming {
  final String text;
  final int startMs;
  final int endMs;

  const WordTiming({required this.text, required this.startMs, required this.endMs});

  factory WordTiming.fromJson(Map<String, dynamic> json) => WordTiming(
        text: json['text'] as String,
        startMs: json['startMs'] as int,
        endMs: json['endMs'] as int,
      );
}

class LyricSegment {
  final String text;
  final int startMs;
  final int endMs;
  final List<WordTiming> words;

  const LyricSegment({
    required this.text,
    required this.startMs,
    required this.endMs,
    this.words = const [],
  });

  factory LyricSegment.fromJson(Map<String, dynamic> json) => LyricSegment(
        text: json['text'] as String,
        startMs: json['startMs'] as int,
        endMs: json['endMs'] as int,
        words: (json['words'] as List<dynamic>? ?? const [])
            .map((e) => WordTiming.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}

class AudioTrackMetadata {
  final String assetPath;
  final int durationMs;
  final bool isAvailable;
  final String format;
  final bool isInstrumentalOnly;

  const AudioTrackMetadata({
    required this.assetPath,
    required this.durationMs,
    this.isAvailable = true,
    this.format = 'wav',
    this.isInstrumentalOnly = true,
  });

  AudioTrackMetadata copyWith({int? durationMs, bool? isAvailable}) =>
      AudioTrackMetadata(
        assetPath: assetPath,
        durationMs: durationMs ?? this.durationMs,
        isAvailable: isAvailable ?? this.isAvailable,
        format: format,
        isInstrumentalOnly: isInstrumentalOnly,
      );
}

class RhymeLanguageVariant {
  final AppLanguage language;
  final String title;
  final String transliteration;
  final String parentSummary;
  final AudioTrackMetadata audioTrack;
  final List<LyricSegment> lyrics;
  final String licenseNote;

  const RhymeLanguageVariant({
    required this.language,
    required this.title,
    required this.transliteration,
    required this.parentSummary,
    required this.audioTrack,
    required this.lyrics,
    required this.licenseNote,
  });

  RhymeLanguageVariant copyWith({
    AudioTrackMetadata? audioTrack,
    List<LyricSegment>? lyrics,
  }) =>
      RhymeLanguageVariant(
        language: language,
        title: title,
        transliteration: transliteration,
        parentSummary: parentSummary,
        audioTrack: audioTrack ?? this.audioTrack,
        lyrics: lyrics ?? this.lyrics,
        licenseNote: licenseNote,
      );
}

class Rhyme {
  final String id;
  final String coverAsset;
  final String mascotId;
  final Color accentColor;
  final bool isOriginal;
  final List<RhymeLanguageVariant> variants;

  const Rhyme({
    required this.id,
    required this.coverAsset,
    this.mascotId = 'rabbit',
    required this.accentColor,
    this.isOriginal = false,
    required this.variants,
  });

  RhymeLanguageVariant get primaryVariant => variants.first;
  AppLanguage get primaryLanguage => variants.first.language;
  bool hasLanguage(AppLanguage lang) => variants.any((v) => v.language == lang);

  RhymeLanguageVariant variantFor(AppLanguage preferred) {
    return variants.firstWhere(
      (v) => v.language == preferred,
      orElse: () => variants.first,
    );
  }
}

class InstrumentItem {
  final InstrumentId id;
  final String nameEn;
  final String nameTa;
  final String audioAsset;
  final Color color;
  final Color softColor;
  final String soundHintEn;
  final String soundHintTa;
  final String companionId;

  const InstrumentItem({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.audioAsset,
    required this.color,
    required this.softColor,
    required this.soundHintEn,
    required this.soundHintTa,
    required this.companionId,
  });

  String nameFor(AppLanguage lang) => lang == AppLanguage.ta ? nameTa : nameEn;
  String hintFor(AppLanguage lang) => lang == AppLanguage.ta ? soundHintTa : soundHintEn;
}

class RhythmStep {
  final String cueId; // 'drums', 'bells', or 'clap'
  final String audioAsset;
  final String labelEn;
  final String labelTa;
  final Color color;
  final int delayMs;

  const RhythmStep({
    required this.cueId,
    required this.audioAsset,
    required this.labelEn,
    required this.labelTa,
    required this.color,
    required this.delayMs,
  });
}

class RhythmPattern {
  final String id;
  final String nameEn;
  final String nameTa;
  final DifficultyLevel level;
  final List<RhythmStep> steps;

  const RhythmPattern({
    required this.id,
    required this.nameEn,
    required this.nameTa,
    required this.level,
    required this.steps,
  });

  String nameFor(AppLanguage lang) => lang == AppLanguage.ta ? nameTa : nameEn;
  List<String> get sequence => steps.map((s) => s.cueId).toList();
}

class BadgeItem {
  final String id;
  final String titleEn;
  final String titleTa;
  final String descEn;
  final String descTa;
  final IconData icon;
  final Color color;

  const BadgeItem({
    required this.id,
    required this.titleEn,
    required this.titleTa,
    required this.descEn,
    required this.descTa,
    required this.icon,
    required this.color,
  });

  String titleFor(AppLanguage lang) => lang == AppLanguage.ta ? titleTa : titleEn;
  String descFor(AppLanguage lang) => lang == AppLanguage.ta ? descTa : descEn;
}

/// Complete offline-first settings immediately applied across the entire app.
class ParentPreferences {
  final AppLanguage language;
  final double musicVolume;
  final double instrumentVolume;
  final bool soundEnabled;
  final bool isMuted;
  final bool silentMode;
  final bool backgroundMusicEnabled;
  final bool notificationsEnabled;
  final bool reducedMotion;
  final bool showBilingualLabels;
  final bool darkMode;
  final int sessionReminderMinutes; // 0 = off

  const ParentPreferences({
    this.language = AppLanguage.en,
    this.musicVolume = AppConstants.defaultMusicVolume,
    this.instrumentVolume = AppConstants.defaultInstrumentVolume,
    this.soundEnabled = true,
    this.isMuted = false,
    this.silentMode = false,
    this.backgroundMusicEnabled = true,
    this.notificationsEnabled = false,
    this.reducedMotion = false,
    this.showBilingualLabels = true,
    this.darkMode = false,
    this.sessionReminderMinutes = 0,
  });

  bool get isAudioSuppressed => !soundEnabled || isMuted || silentMode;

  ParentPreferences copyWith({
    AppLanguage? language,
    double? musicVolume,
    double? instrumentVolume,
    bool? soundEnabled,
    bool? isMuted,
    bool? silentMode,
    bool? backgroundMusicEnabled,
    bool? notificationsEnabled,
    bool? reducedMotion,
    bool? showBilingualLabels,
    bool? darkMode,
    int? sessionReminderMinutes,
  }) =>
      ParentPreferences(
        language: language ?? this.language,
        musicVolume: (musicVolume ?? this.musicVolume).clamp(0.0, AppConstants.maxSafeVolumeCap),
        instrumentVolume: (instrumentVolume ?? this.instrumentVolume).clamp(0.0, AppConstants.maxSafeVolumeCap),
        soundEnabled: soundEnabled ?? this.soundEnabled,
        isMuted: isMuted ?? this.isMuted,
        silentMode: silentMode ?? this.silentMode,
        backgroundMusicEnabled: backgroundMusicEnabled ?? this.backgroundMusicEnabled,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        reducedMotion: reducedMotion ?? this.reducedMotion,
        showBilingualLabels: showBilingualLabels ?? this.showBilingualLabels,
        darkMode: darkMode ?? this.darkMode,
        sessionReminderMinutes: sessionReminderMinutes ?? this.sessionReminderMinutes,
      );

  Map<String, dynamic> toJson() => {
        'language': language.code,
        'musicVolume': musicVolume,
        'instrumentVolume': instrumentVolume,
        'soundEnabled': soundEnabled,
        'isMuted': isMuted,
        'silentMode': silentMode,
        'backgroundMusicEnabled': backgroundMusicEnabled,
        'notificationsEnabled': notificationsEnabled,
        'reducedMotion': reducedMotion,
        'showBilingualLabels': showBilingualLabels,
        'darkMode': darkMode,
        'sessionReminderMinutes': sessionReminderMinutes,
      };

  factory ParentPreferences.fromJson(Map<String, dynamic> json) => ParentPreferences(
        language: AppLanguage.fromCode(json['language'] as String?),
        musicVolume: ((json['musicVolume'] as num?)?.toDouble() ?? AppConstants.defaultMusicVolume)
            .clamp(0.0, AppConstants.maxSafeVolumeCap),
        instrumentVolume: ((json['instrumentVolume'] as num?)?.toDouble() ?? AppConstants.defaultInstrumentVolume)
            .clamp(0.0, AppConstants.maxSafeVolumeCap),
        soundEnabled: json['soundEnabled'] as bool? ?? true,
        isMuted: json['isMuted'] as bool? ?? false,
        silentMode: json['silentMode'] as bool? ?? false,
        backgroundMusicEnabled: json['backgroundMusicEnabled'] as bool? ?? true,
        notificationsEnabled: json['notificationsEnabled'] as bool? ?? false,
        reducedMotion: json['reducedMotion'] as bool? ?? false,
        showBilingualLabels: json['showBilingualLabels'] as bool? ?? true,
        darkMode: json['darkMode'] as bool? ?? false,
        sessionReminderMinutes: json['sessionReminderMinutes'] as int? ?? 0,
      );
}

class AppProgress {
  final Set<String> favoriteRhymeIds;
  final List<String> recentlyPlayedIds;
  final Set<String> exploredRhymeIds;
  final Set<String> completedRhymeIds;
  final Set<String> earnedBadgeIds;
  final Map<String, int> gameCompletions; // gameId -> count
  final int listeningActivitiesCompleted;
  final int rhythmPatternsAttempted;
  final int instrumentTaps;
  final int animalBirdTaps;
  final int stars;
  final DifficultyLevel unlockedLevel;

  const AppProgress({
    this.favoriteRhymeIds = const {},
    this.recentlyPlayedIds = const [],
    this.exploredRhymeIds = const {},
    this.completedRhymeIds = const {},
    this.earnedBadgeIds = const {},
    this.gameCompletions = const {},
    this.listeningActivitiesCompleted = 0,
    this.rhythmPatternsAttempted = 0,
    this.instrumentTaps = 0,
    this.animalBirdTaps = 0,
    this.stars = 0,
    this.unlockedLevel = DifficultyLevel.gentle,
  });

  int get totalGamesCompleted =>
      gameCompletions.values.fold<int>(0, (sum, v) => sum + v);

  AppProgress copyWith({
    Set<String>? favoriteRhymeIds,
    List<String>? recentlyPlayedIds,
    Set<String>? exploredRhymeIds,
    Set<String>? completedRhymeIds,
    Set<String>? earnedBadgeIds,
    Map<String, int>? gameCompletions,
    int? listeningActivitiesCompleted,
    int? rhythmPatternsAttempted,
    int? instrumentTaps,
    int? animalBirdTaps,
    int? stars,
    DifficultyLevel? unlockedLevel,
  }) =>
      AppProgress(
        favoriteRhymeIds: favoriteRhymeIds ?? this.favoriteRhymeIds,
        recentlyPlayedIds: recentlyPlayedIds ?? this.recentlyPlayedIds,
        exploredRhymeIds: exploredRhymeIds ?? this.exploredRhymeIds,
        completedRhymeIds: completedRhymeIds ?? this.completedRhymeIds,
        earnedBadgeIds: earnedBadgeIds ?? this.earnedBadgeIds,
        gameCompletions: gameCompletions ?? this.gameCompletions,
        listeningActivitiesCompleted: listeningActivitiesCompleted ?? this.listeningActivitiesCompleted,
        rhythmPatternsAttempted: rhythmPatternsAttempted ?? this.rhythmPatternsAttempted,
        instrumentTaps: instrumentTaps ?? this.instrumentTaps,
        animalBirdTaps: animalBirdTaps ?? this.animalBirdTaps,
        stars: stars ?? this.stars,
        unlockedLevel: unlockedLevel ?? this.unlockedLevel,
      );

  Map<String, dynamic> toJson() => {
        'favoriteRhymeIds': favoriteRhymeIds.toList(),
        'recentlyPlayedIds': recentlyPlayedIds,
        'exploredRhymeIds': exploredRhymeIds.toList(),
        'completedRhymeIds': completedRhymeIds.toList(),
        'earnedBadgeIds': earnedBadgeIds.toList(),
        'gameCompletions': gameCompletions,
        'listeningActivitiesCompleted': listeningActivitiesCompleted,
        'rhythmPatternsAttempted': rhythmPatternsAttempted,
        'instrumentTaps': instrumentTaps,
        'animalBirdTaps': animalBirdTaps,
        'stars': stars,
        'unlockedLevel': unlockedLevel.name,
      };

  factory AppProgress.fromJson(Map<String, dynamic> json) => AppProgress(
        favoriteRhymeIds: Set<String>.from(json['favoriteRhymeIds'] as List<dynamic>? ?? const []),
        recentlyPlayedIds: List<String>.from(json['recentlyPlayedIds'] as List<dynamic>? ?? const []),
        exploredRhymeIds: Set<String>.from(json['exploredRhymeIds'] as List<dynamic>? ?? const []),
        completedRhymeIds: Set<String>.from(json['completedRhymeIds'] as List<dynamic>? ?? const []),
        earnedBadgeIds: Set<String>.from(json['earnedBadgeIds'] as List<dynamic>? ?? const []),
        gameCompletions: (json['gameCompletions'] as Map<String, dynamic>? ?? const {})
            .map((k, v) => MapEntry(k, (v as num).toInt())),
        listeningActivitiesCompleted: json['listeningActivitiesCompleted'] as int? ?? 0,
        rhythmPatternsAttempted: json['rhythmPatternsAttempted'] as int? ?? 0,
        instrumentTaps: json['instrumentTaps'] as int? ?? 0,
        animalBirdTaps: json['animalBirdTaps'] as int? ?? 0,
        stars: json['stars'] as int? ?? 0,
        unlockedLevel: DifficultyLevel.values.firstWhere(
          (l) => l.name == json['unlockedLevel'],
          orElse: () => DifficultyLevel.gentle,
        ),
      );
}

class AttributionRecord {
  final String id;
  final String title;
  final String category;
  final String lyricSource;
  final String audioSource;
  final String illustrationSource;
  final String reviewStatus;

  const AttributionRecord({
    required this.id,
    required this.title,
    required this.category,
    required this.lyricSource,
    required this.audioSource,
    required this.illustrationSource,
    required this.reviewStatus,
  });

  factory AttributionRecord.fromJson(Map<String, dynamic> json) => AttributionRecord(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        category: json['category'] as String? ?? '',
        lyricSource: json['lyricSource'] as String? ?? '',
        audioSource: json['audioSource'] as String? ?? '',
        illustrationSource: json['illustrationSource'] as String? ?? '',
        reviewStatus: json['reviewStatus'] as String? ?? '',
      );
}
