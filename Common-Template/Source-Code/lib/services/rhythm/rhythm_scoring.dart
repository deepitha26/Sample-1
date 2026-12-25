import '../../core/constants/app_constants.dart';
import '../../data/models/app_models.dart';

class RepeatAttemptResult {
  final int matchedCount;
  final int totalSteps;
  final bool isExactMatch;

  const RepeatAttemptResult({
    required this.matchedCount,
    required this.totalSteps,
    required this.isExactMatch,
  });

  double get ratio => totalSteps == 0 ? 0.0 : matchedCount / totalSteps;
}

enum BeatMatchResult { onBeat, close, gentleTry }

class RhythmScoring {
  RhythmScoring._();

  static RepeatAttemptResult evaluateRepeatAttempt(
    List<String> expected,
    List<String> actual,
  ) {
    var matched = 0;
    final len = expected.length < actual.length ? expected.length : actual.length;
    for (var i = 0; i < len; i++) {
      if (expected[i] == actual[i]) matched++;
    }
    return RepeatAttemptResult(
      matchedCount: matched,
      totalSteps: expected.length,
      isExactMatch: expected.length == actual.length && matched == expected.length,
    );
  }

  static BeatMatchResult evaluateBeatTap({
    required int elapsedMs,
    required int beatIntervalMs,
    int forgivingWindowMs = AppConstants.forgivingBeatWindowMs,
    int closeWindowMs = AppConstants.closeBeatWindowMs,
  }) {
    if (beatIntervalMs <= 0) return BeatMatchResult.gentleTry;
    final remainder = elapsedMs.abs() % beatIntervalMs;
    final distToNearestBeat =
        remainder < (beatIntervalMs - remainder) ? remainder : (beatIntervalMs - remainder);

    if (distToNearestBeat <= forgivingWindowMs) return BeatMatchResult.onBeat;
    if (distToNearestBeat <= closeWindowMs) return BeatMatchResult.close;
    return BeatMatchResult.gentleTry;
  }

  static DifficultyLevel nextUnlockedLevel({
    required DifficultyLevel currentUnlocked,
    required int completedInCurrentLevel,
  }) {
    if (completedInCurrentLevel < 2) return currentUnlocked;
    return switch (currentUnlocked) {
      DifficultyLevel.gentle => DifficultyLevel.steady,
      DifficultyLevel.steady => DifficultyLevel.playful,
      DifficultyLevel.playful => DifficultyLevel.playful,
    };
  }
}
