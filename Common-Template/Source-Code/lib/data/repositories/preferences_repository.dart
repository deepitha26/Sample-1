import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import '../models/app_models.dart';

class PreferencesRepository {
  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<ParentPreferences> loadPreferences() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(AppConstants.prefsStorageKey);
      if (raw == null || raw.isEmpty) return const ParentPreferences();
      return ParentPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ParentPreferences();
    }
  }

  Future<void> savePreferences(ParentPreferences preferences) async {
    final prefs = await _instance();
    await prefs.setString(AppConstants.prefsStorageKey, jsonEncode(preferences.toJson()));
  }

  Future<AppProgress> loadProgress() async {
    try {
      final prefs = await _instance();
      final raw = prefs.getString(AppConstants.progressStorageKey);
      if (raw == null || raw.isEmpty) return const AppProgress();
      return AppProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppProgress();
    }
  }

  Future<void> saveProgress(AppProgress progress) async {
    final prefs = await _instance();
    await prefs.setString(AppConstants.progressStorageKey, jsonEncode(progress.toJson()));
  }

  Future<void> clearProgress() async {
    final prefs = await _instance();
    await prefs.remove(AppConstants.progressStorageKey);
  }
}
