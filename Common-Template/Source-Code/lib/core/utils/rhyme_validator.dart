import '../../data/models/app_models.dart';

class ValidationIssue {
  final String scope;
  final String message;
  const ValidationIssue(this.scope, this.message);

  @override
  String toString() => '[$scope] $message';
}

class AssetAndTimingValidator {
  AssetAndTimingValidator._();

  /// Validates rhymes, unique IDs, asset path conventions, and strictly monotonic timing data.
  static List<ValidationIssue> validateCatalog(List<Rhyme> rhymes) {
    final issues = <ValidationIssue>[];
    final seenIds = <String>{};

    for (final rhyme in rhymes) {
      if (rhyme.id.trim().isEmpty) {
        issues.add(const ValidationIssue('rhyme', 'Rhyme ID must not be empty.'));
      } else if (!seenIds.add(rhyme.id)) {
        issues.add(ValidationIssue(rhyme.id, 'Duplicate rhyme ID found.'));
      }

      if (rhyme.coverAsset.trim().isEmpty) {
        issues.add(ValidationIssue(rhyme.id, 'Missing coverAsset path.'));
      }

      if (rhyme.variants.isEmpty) {
        issues.add(ValidationIssue(rhyme.id, 'Rhyme must have at least one language variant.'));
      }

      for (final variant in rhyme.variants) {
        issues.addAll(validateVariant(rhyme.id, variant));
      }
    }
    return issues;
  }

  static List<ValidationIssue> validateVariant(String rhymeId, RhymeLanguageVariant variant) {
    final issues = <ValidationIssue>[];
    final scope = '$rhymeId:${variant.language.code}';

    if (variant.title.trim().isEmpty) {
      issues.add(ValidationIssue(scope, 'Variant title is empty.'));
    }

    if (variant.audioTrack.assetPath.trim().isEmpty) {
      issues.add(ValidationIssue(scope, 'Audio asset path is empty.'));
    }

    if (variant.audioTrack.durationMs <= 0) {
      issues.add(ValidationIssue(scope, 'Audio durationMs must be > 0.'));
    }

    if (variant.lyrics.isEmpty) {
      issues.add(ValidationIssue(scope, 'Variant must contain lyric segments.'));
      return issues;
    }

    var prevEnd = 0;
    for (var i = 0; i < variant.lyrics.length; i++) {
      final line = variant.lyrics[i];
      if (line.text.trim().isEmpty) {
        issues.add(ValidationIssue(scope, 'Line $i has empty text.'));
      }
      if (line.startMs < 0 || line.endMs <= line.startMs) {
        issues.add(ValidationIssue(scope, 'Line $i has invalid timing (${line.startMs}..${line.endMs}).'));
      }
      if (line.startMs < prevEnd) {
        issues.add(ValidationIssue(scope, 'Line $i overlaps previous line ($prevEnd > ${line.startMs}).'));
      }
      if (variant.audioTrack.durationMs > 0 && line.endMs > variant.audioTrack.durationMs + 100) {
        issues.add(ValidationIssue(
          scope,
          'Line $i ends past track duration (${line.endMs} > ${variant.audioTrack.durationMs}).',
        ));
      }
      prevEnd = line.endMs;

      var prevWordEnd = line.startMs;
      for (var w = 0; w < line.words.length; w++) {
        final word = line.words[w];
        if (word.endMs <= word.startMs) {
          issues.add(ValidationIssue(scope, 'Line $i word $w invalid timing.'));
        }
        if (word.startMs < prevWordEnd) {
          issues.add(ValidationIssue(scope, 'Line $i word $w overlaps previous word.'));
        }
        prevWordEnd = word.endMs;
      }
    }

    return issues;
  }
}
