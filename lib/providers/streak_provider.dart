import 'package:flutter/material.dart';
import '../models/daily_tracker.dart';
import '../services/streak_service.dart';

class StreakProvider extends ChangeNotifier {
  Map<String, DayCompletion> _data = {};
  int _currentStreak = 0;
  int _bestStreak = 0;
  int _totalSessions = 0;
  bool _isLoading = true;

  Map<String, DayCompletion> get data => _data;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  int get totalSessions => _totalSessions;
  bool get isLoading => _isLoading;

  DayCompletion get todayData {
    final todayKey = StreakService.formatDateKey(DateTime.now());
    return _data[todayKey] ?? DayCompletion(dateKey: todayKey);
  }

  StreakProvider() {
    init();
  }

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _data = await StreakService.loadAllData();
    final savedBest = await StreakService.getSavedBestStreak();
    _currentStreak = StreakService.calculateCurrentStreak(_data, DateTime.now());
    _bestStreak = StreakService.calculateBestStreak(_data, savedBest);
    _totalSessions = StreakService.calculateTotalCompletedSessions(_data);

    if (_currentStreak > _bestStreak) {
      _bestStreak = _currentStreak;
      await StreakService.saveBestStreak(_bestStreak);
    }

    _isLoading = false;
    notifyListeners();
  }

  DayCompletion? getDataForDate(DateTime date) {
    return _data[StreakService.formatDateKey(date)];
  }

  /// Records a completed session for a specific category.
  Future<void> recordCompletion(String category, {int dhikrsCount = 0}) async {
    final now = DateTime.now();
    final todayKey = StreakService.formatDateKey(now);
    final day = _data[todayKey] ?? DayCompletion(dateKey: todayKey);

    if (category == 'morning') {
      day.morning = true;
    } else if (category == 'evening') {
      day.evening = true;
    } else if (category.startsWith('after_')) {
      final prayerId = category.replaceFirst('after_', '');
      if (!day.prayers.contains(prayerId)) day.prayers.add(prayerId);
    }

    if (dhikrsCount > 0) day.totalDhikrCount += dhikrsCount;
    _data[todayKey] = day;

    await _recalculateAndSave(now);
  }

  Future<void> _recalculateAndSave(DateTime now) async {
    _currentStreak = StreakService.calculateCurrentStreak(_data, now);
    _bestStreak = StreakService.calculateBestStreak(_data, _bestStreak);
    if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;
    await StreakService.saveBestStreak(_bestStreak);
    _totalSessions = StreakService.calculateTotalCompletedSessions(_data);

    notifyListeners();
    await StreakService.saveAllData(_data);
  }

  Map<String, dynamic> toJson() {
    return {
      'data': _data.map((key, val) => MapEntry(key, val.toJson())),
      'bestStreak': _bestStreak,
    };
  }

  bool _mergeDayEntry(String key, DayCompletion cloudDay) {
    final localDay = _data[key];
    if (localDay == null) {
      _data[key] = cloudDay;
      return true;
    }
    final mergedPrayers = {...localDay.prayers, ...cloudDay.prayers}.toList();
    final mergedMorning = localDay.morning || cloudDay.morning;
    final mergedEvening = localDay.evening || cloudDay.evening;
    final mergedCount = cloudDay.totalDhikrCount > localDay.totalDhikrCount
        ? cloudDay.totalDhikrCount
        : localDay.totalDhikrCount;

    final hasDiff = mergedMorning != localDay.morning ||
        mergedEvening != localDay.evening ||
        mergedPrayers.length != localDay.prayers.length ||
        mergedCount != localDay.totalDhikrCount;
    if (!hasDiff) return false;

    localDay.morning = mergedMorning;
    localDay.evening = mergedEvening;
    localDay.prayers = mergedPrayers;
    localDay.totalDhikrCount = mergedCount;
    return true;
  }

  /// Merges cloud streak data with local data (union of completed sessions, max counts).
  Future<void> mergeFromJson(Map<String, dynamic> json) async {
    bool changed = false;
    final rawData = json['data'];
    if (rawData is Map) {
      rawData.forEach((k, v) {
        if (v is! Map) return;
        final cloudDay = DayCompletion.fromJson(Map<String, dynamic>.from(v));
        if (_mergeDayEntry(k.toString(), cloudDay)) changed = true;
      });
    }

    final cloudBest = json['bestStreak'] as int? ?? 0;
    if (cloudBest > _bestStreak) {
      _bestStreak = cloudBest;
      changed = true;
    }

    if (changed) await StreakService.saveAllData(_data);
    await _recalculateAndSave(DateTime.now());
  }

  Future<void> loadFromJson(Map<String, dynamic> json) async {
    final rawData = json['data'];
    if (rawData is Map) {
      final imported = <String, DayCompletion>{};
      rawData.forEach((k, v) {
        if (v is Map) {
          imported[k.toString()] = DayCompletion.fromJson(Map<String, dynamic>.from(v));
        }
      });
      _data = imported;
      await StreakService.saveAllData(_data);
    }
    if (json['bestStreak'] != null) {
      _bestStreak = json['bestStreak'] as int? ?? _bestStreak;
      await StreakService.saveBestStreak(_bestStreak);
    }
    _currentStreak = StreakService.calculateCurrentStreak(_data, DateTime.now());
    _totalSessions = StreakService.calculateTotalCompletedSessions(_data);
    notifyListeners();
  }
}
