String formatMmSs(int durationMs) {
  final safeMs = durationMs < 0 ? 0 : durationMs;
  final totalSeconds = (safeMs / 1000).round();
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  final paddedSec = seconds.toString().padLeft(2, '0');
  return '$minutes:$paddedSec';
}
