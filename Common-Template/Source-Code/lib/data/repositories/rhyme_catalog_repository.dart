import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/rhyme_validator.dart';
import '../models/app_models.dart';
import '../seed/seed_catalog.dart';

class CatalogLoadResult {
  final List<Rhyme> rhymes;
  final List<AttributionRecord> attributions;
  final List<ValidationIssue> validationIssues;

  const CatalogLoadResult({
    required this.rhymes,
    required this.attributions,
    required this.validationIssues,
  });
}

class RhymeCatalogRepository {
  final AssetBundle bundle;
  const RhymeCatalogRepository({required this.bundle});

  Future<CatalogLoadResult> loadCatalog() async {
    Map<String, dynamic> timingsMap = const {};
    try {
      final raw = await bundle.loadString(AppConstants.timingsAssetPath);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      timingsMap = (decoded['rhymes'] as Map<String, dynamic>?) ?? const {};
    } catch (_) {
      timingsMap = const {};
    }

    var attributions = <AttributionRecord>[];
    try {
      final rawAttr = await bundle.loadString(AppConstants.attributionsAssetPath);
      final decodedAttr = jsonDecode(rawAttr) as Map<String, dynamic>;
      attributions = (decodedAttr['items'] as List<dynamic>? ?? const [])
          .map((e) => AttributionRecord.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      attributions = const [];
    }

    final rhymes = <Rhyme>[];
    for (final base in SeedCatalog.baseRhymes()) {
      final timingEntry = timingsMap[base.id] as Map<String, dynamic>?;
      final updatedVariants = <RhymeLanguageVariant>[];

      for (final variant in base.variants) {
        final fullAssetPath = 'assets/${variant.audioTrack.assetPath}';
        final audioExists = await _assetExists(fullAssetPath);
        final durationMs = (timingEntry?['durationMs'] as int?) ?? variant.audioTrack.durationMs;
        final lines = ((timingEntry?['lines'] as List<dynamic>?) ?? const [])
            .map((e) => LyricSegment.fromJson(e as Map<String, dynamic>))
            .toList();

        updatedVariants.add(variant.copyWith(
          audioTrack: variant.audioTrack.copyWith(
            durationMs: durationMs,
            isAvailable: audioExists,
          ),
          lyrics: lines,
        ));
      }

      rhymes.add(Rhyme(
        id: base.id,
        coverAsset: base.coverAsset,
        accentColor: base.accentColor,
        isOriginal: base.isOriginal,
        variants: updatedVariants,
      ));
    }

    final issues = AssetAndTimingValidator.validateCatalog(rhymes);
    return CatalogLoadResult(
      rhymes: rhymes,
      attributions: attributions,
      validationIssues: issues,
    );
  }

  Future<bool> _assetExists(String fullAssetPath) async {
    try {
      final data = await bundle.load(fullAssetPath);
      return data.lengthInBytes > 44; // must exceed WAV header size
    } catch (_) {
      return false;
    }
  }
}
