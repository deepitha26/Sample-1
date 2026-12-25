import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'core/l10n/app_strings.dart';
import 'core/utils/rhyme_validator.dart';
import 'data/models/app_models.dart';
import 'data/repositories/preferences_repository.dart';
import 'data/repositories/rhyme_catalog_repository.dart';
import 'data/seed/seed_catalog.dart';
import 'services/audio/audio_service.dart';
import 'services/rhythm/rhythm_scoring.dart';
import 'services/session/session_reminder_service.dart';

class AppController extends ChangeNotifier {
  final PreferencesRepository prefsRepo;
  final RhymeCatalogRepository catalogRepo;
  final AudioEngine audio;
  final SessionReminderService sessionReminder;

  ParentPreferences _prefs = const ParentPreferences();
  AppProgress _progress = const AppProgress();
  List<Rhyme> _rhymes = SeedCatalog.baseRhymes();
  List<AttributionRecord> _attributions = const [];
  List<ValidationIssue> _validationIssues = const [];
  bool _initialized = false;
  int _completedThisLevel = 0;

  AppController({
    PreferencesRepository? prefsRepo,
    RhymeCatalogRepository? catalogRepo,
    AudioEngine? audio,
    SessionReminderService? sessionReminder,
  })  : prefsRepo = prefsRepo ?? PreferencesRepository(),
        catalogRepo = catalogRepo ?? RhymeCatalogRepository(bundle: rootBundle),
        audio = audio ?? RealAudioService(),
        sessionReminder = sessionReminder ?? SessionReminderService();

  ParentPreferences get prefs => _prefs;
  AppProgress get progress => _progress;
  AppStrings get strings => AppStrings(_prefs.language);
  List<Rhyme> get rhymes => _rhymes;
  List<Rhyme> rhymesForLanguage(AppLanguage lang) =>
      _rhymes.where((r) => r.hasLanguage(lang)).toList();
  List<AttributionRecord> get attributions => _attributions;
  List<ValidationIssue> get validationIssues => _validationIssues;
  bool get initialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    _prefs = await prefsRepo.loadPreferences();
    _progress = await prefsRepo.loadProgress();

    final catalog = await catalogRepo.loadCatalog();
    _rhymes = catalog.rhymes;
    _attributions = catalog.attributions;
    _validationIssues = catalog.validationIssues;

    await audio.initialize();
    await _syncAudioMix();
    _syncReminders();

    _initialized = true;
    notifyListeners();
  }

  void seedForTest({
    ParentPreferences? prefs,
    AppProgress? progress,
    List<Rhyme>? rhymes,
  }) {
    if (prefs != null) _prefs = prefs;
    if (progress != null) _progress = progress;
    if (rhymes != null) _rhymes = rhymes;
    _initialized = true;
    notifyListeners();
  }

  Future<void> _syncAudioMix() {
    return audio.setMix(
      musicVolume: _prefs.musicVolume,
      instrumentVolume: _prefs.instrumentVolume,
      isMuted: _prefs.isAudioSuppressed,
      backgroundMusicEnabled: _prefs.backgroundMusicEnabled,
    );
  }

  void _syncReminders() {
    final mins = _prefs.notificationsEnabled
        ? (_prefs.sessionReminderMinutes > 0 ? _prefs.sessionReminderMinutes : 15)
        : 0;
    sessionReminder.configure(mins);
  }

  Future<void> setLanguage(AppLanguage lang) async {
    if (_prefs.language == lang) return;
    _prefs = _prefs.copyWith(language: lang);
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setMusicVolume(double value) async {
    _prefs = _prefs.copyWith(musicVolume: value);
    await _syncAudioMix();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setInstrumentVolume(double value) async {
    _prefs = _prefs.copyWith(instrumentVolume: value);
    await _syncAudioMix();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setSoundEnabled(bool value) async {
    _prefs = _prefs.copyWith(soundEnabled: value);
    await _syncAudioMix();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setMuted(bool muted) async {
    _prefs = _prefs.copyWith(isMuted: muted);
    await _syncAudioMix();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setSilentMode(bool silent) async {
    _prefs = _prefs.copyWith(silentMode: silent);
    await _syncAudioMix();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setBackgroundMusicEnabled(bool value) async {
    _prefs = _prefs.copyWith(backgroundMusicEnabled: value);
    await _syncAudioMix();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _prefs = _prefs.copyWith(
      notificationsEnabled: enabled,
      sessionReminderMinutes: enabled && _prefs.sessionReminderMinutes == 0
          ? 15
          : _prefs.sessionReminderMinutes,
    );
    _syncReminders();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setSessionReminderMinutes(int minutes) async {
    _prefs = _prefs.copyWith(
      sessionReminderMinutes: minutes,
      notificationsEnabled: minutes > 0,
    );
    _syncReminders();
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setReducedMotion(bool value) async {
    _prefs = _prefs.copyWith(reducedMotion: value);
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setShowBilingualLabels(bool value) async {
    _prefs = _prefs.copyWith(showBilingualLabels: value);
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> setDarkMode(bool value) async {
    _prefs = _prefs.copyWith(darkMode: value);
    notifyListeners();
    await prefsRepo.savePreferences(_prefs);
  }

  Future<void> toggleFavorite(String rhymeId) async {
    final next = Set<String>.from(_progress.favoriteRhymeIds);
    if (!next.add(rhymeId)) next.remove(rhymeId);
    _progress = _progress.copyWith(favoriteRhymeIds: next);
    notifyListeners();
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> recordRhymeOpened(String rhymeId) async {
    final explored = Set<String>.from(_progress.exploredRhymeIds)..add(rhymeId);
    final recent = [rhymeId, ..._progress.recentlyPlayedIds.where((id) => id != rhymeId)];
    if (recent.length > 10) recent.removeRange(10, recent.length);
    _progress = _progress.copyWith(exploredRhymeIds: explored, recentlyPlayedIds: recent);
    notifyListeners();
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> markRhymeCompleted(String rhymeId) async {
    final completed = Set<String>.from(_progress.completedRhymeIds)..add(rhymeId);
    final badges = Set<String>.from(_progress.earnedBadgeIds)..add('badge_first_rhyme');
    final isNewCompletion = !_progress.completedRhymeIds.contains(rhymeId);
    _progress = _progress.copyWith(
      completedRhymeIds: completed,
      earnedBadgeIds: badges,
      stars: _progress.stars + (isNewCompletion ? 2 : 1),
    );
    notifyListeners();
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> playCreatureSound(CreatureItem creature) async {
    await audio.playCueSound(creature.audioAsset);
    _progress = _progress.copyWith(animalBirdTaps: _progress.animalBirdTaps + 1);
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> recordInstrumentTap(InstrumentId id) async {
    await audio.playInstrument(id);
    _progress = _progress.copyWith(instrumentTaps: _progress.instrumentTaps + 1);
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> recordGameCompleted(String gameId, {String? badgeId, int starsAwarded = 2}) async {
    final counts = Map<String, int>.from(_progress.gameCompletions);
    counts[gameId] = (counts[gameId] ?? 0) + 1;
    final badges = Set<String>.from(_progress.earnedBadgeIds);
    if (badgeId != null) badges.add(badgeId);

    var unlocked = _progress.unlockedLevel;
    if (gameId == 'rhythm_tap') {
      _completedThisLevel++;
      unlocked = RhythmScoring.nextUnlockedLevel(
        currentUnlocked: unlocked,
        completedInCurrentLevel: _completedThisLevel,
      );
      if (unlocked != _progress.unlockedLevel) _completedThisLevel = 0;
    }

    _progress = _progress.copyWith(
      gameCompletions: counts,
      earnedBadgeIds: badges,
      stars: _progress.stars + starsAwarded,
      rhythmPatternsAttempted: gameId == 'rhythm_tap'
          ? _progress.rhythmPatternsAttempted + 1
          : _progress.rhythmPatternsAttempted,
      unlockedLevel: unlocked,
    );
    notifyListeners();
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> recordListeningActivityCompleted() async {
    final badges = Set<String>.from(_progress.earnedBadgeIds)..add('badge_super_listener');
    _progress = _progress.copyWith(
      listeningActivitiesCompleted: _progress.listeningActivitiesCompleted + 1,
      earnedBadgeIds: badges,
      stars: _progress.stars + 2,
    );
    notifyListeners();
    await prefsRepo.saveProgress(_progress);
  }

  Future<void> resetLocalProgress() async {
    _completedThisLevel = 0;
    _progress = const AppProgress();
    notifyListeners();
    await prefsRepo.clearProgress();
  }

  @override
  void dispose() {
    audio.dispose();
    sessionReminder.dispose();
    super.dispose();
  }
}
