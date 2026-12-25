import 'dart:async';
import 'package:flutter/foundation.dart';

/// Optional, calm, parent-controlled session reminder (no countdown anxiety or lockouts).
class SessionReminderService extends ChangeNotifier {
  Timer? _timer;
  int _reminderMinutes = 0;
  bool _shouldShowReminder = false;
  DateTime _sessionStart = DateTime.now();

  bool get shouldShowReminder => _shouldShowReminder;
  int get reminderMinutes => _reminderMinutes;

  void configure(int minutes) {
    _reminderMinutes = minutes;
    _timer?.cancel();
    _shouldShowReminder = false;

    if (minutes <= 0) {
      notifyListeners();
      return;
    }

    _sessionStart = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      final elapsed = DateTime.now().difference(_sessionStart).inMinutes;
      if (elapsed >= _reminderMinutes && !_shouldShowReminder) {
        _shouldShowReminder = true;
        notifyListeners();
      }
    });
    notifyListeners();
  }

  void dismiss() {
    _shouldShowReminder = false;
    _sessionStart = DateTime.now();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
