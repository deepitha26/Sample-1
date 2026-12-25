class AppConstants {
  AppConstants._();

  static const String appName = 'Rhymes & Rhythms';
  static const String appVersion = '2.0.0';

  // Audio safety & mixer limits
  static const int maxSimultaneousInstrumentVoices = 4;
  static const double maxSafeVolumeCap = 0.85;
  static const double defaultMusicVolume = 0.72;
  static const double defaultInstrumentVolume = 0.78;
  static const double polyphonyHeadroomScale = 0.70;
  static const int minTapGapMs = 50;

  // Rhythm game timing constants
  static const int minBpm = 60;
  static const int maxBpm = 96;
  static const int defaultBpm = 72;
  static const int forgivingBeatWindowMs = 380;
  static const int closeBeatWindowMs = 560;

  // Parent-controlled gentle reminder intervals (0 = off)
  static const List<int> sessionReminderMinutesOptions = [0, 10, 15, 20];

  // Local persistence keys (offline-only)
  static const String prefsStorageKey = 'rnr_parent_prefs_v2';
  static const String progressStorageKey = 'rnr_local_progress_v2';

  // Asset paths
  static const String timingsAssetPath = 'assets/data/rhyme_timings.json';
  static const String attributionsAssetPath = 'assets/data/attributions.json';
}
