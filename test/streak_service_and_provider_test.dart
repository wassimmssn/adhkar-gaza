import 'package:adhkar_gaza/models/daily_tracker.dart';
import 'package:adhkar_gaza/providers/streak_provider.dart';
import 'package:adhkar_gaza/services/streak_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  _testDateHelpers();
  _testStreakCalculations();
  _testPersistenceRoundtrip();
  _testStreakProvider();
}

void _testDateHelpers() {
  group('StreakService date key helpers', () {
    test('formatDateKey and parseDateKey are symmetric', () {
      final date = DateTime(2026, 3, 7);
      final key = StreakService.formatDateKey(date);
      expect(key, '2026-03-07');
      final parsed = StreakService.parseDateKey(key);
      expect(parsed.year, 2026);
      expect(parsed.month, 3);
      expect(parsed.day, 7);
    });
  });
}

void _testStreakCalculations() {
  group('StreakService calculations', () {
    test('calculateCurrentStreak counts consecutive active days up to today', () {
      final now = DateTime(2026, 11, 29);
      final data = {
        '2026-11-29': DayCompletion(dateKey: '2026-11-29', morning: true),
        '2026-11-28': DayCompletion(dateKey: '2026-11-28', evening: true),
        '2026-11-27': DayCompletion(dateKey: '2026-11-27', prayers: ['fajr']),
        '2026-11-25': DayCompletion(dateKey: '2026-11-25', morning: true),
      };
      expect(StreakService.calculateCurrentStreak(data, now), 3);
    });

    test('calculateBestStreak and total sessions evaluate history', () {
      final data = {
        '2026-11-10': DayCompletion(dateKey: '2026-11-10', morning: true),
        '2026-11-11': DayCompletion(dateKey: '2026-11-11', morning: true, evening: true),
        '2026-11-12': DayCompletion(dateKey: '2026-11-12', prayers: ['asr', 'isha']),
        '2026-11-20': DayCompletion(dateKey: '2026-11-20', morning: true),
      };
      expect(StreakService.calculateBestStreak(data, 1), 3);
      expect(StreakService.calculateTotalCompletedSessions(data), 6);
    });
  });
}

void _testPersistenceRoundtrip() {
  group('StreakService persistence', () {
    test('saveAllData and loadAllData preserve entries via local crypto', () async {
      final input = {
        '2026-11-29': DayCompletion(
          dateKey: '2026-11-29',
          morning: true,
          prayers: ['fajr'],
          totalDhikrCount: 12,
        ),
      };
      await StreakService.saveAllData(input);
      final loaded = await StreakService.loadAllData();
      expect(loaded.containsKey('2026-11-29'), isTrue);
      expect(loaded['2026-11-29']!.morning, isTrue);
      expect(loaded['2026-11-29']!.totalDhikrCount, 12);
    });
  });
}

Map<String, dynamic> _sampleCloudPayload(String todayKey) {
  return {
    'bestStreak': 4,
    'data': {
      todayKey: {
        'dateKey': todayKey,
        'morning': false,
        'evening': true,
        'prayers': ['fajr'],
        'totalDhikrCount': 8,
      },
    },
  };
}

void _testStreakProvider() {
  group('StreakProvider state and cloud merge', () {
    test('recordCompletion updates todayData, streak, and totalSessions', () async {
      final provider = StreakProvider();
      await provider.init();
      await provider.recordCompletion('morning', dhikrsCount: 10);

      expect(provider.todayData.morning, isTrue);
      expect(provider.todayData.totalDhikrCount, 10);
      expect(provider.currentStreak, 1);
      expect(provider.totalSessions, 1);
    });

    test('mergeFromJson unites local and cloud completions without loss', () async {
      final provider = StreakProvider();
      await provider.init();
      await provider.recordCompletion('morning', dhikrsCount: 5);

      final todayKey = StreakService.formatDateKey(DateTime.now());
      await provider.mergeFromJson(_sampleCloudPayload(todayKey));

      expect(provider.todayData.morning, isTrue);
      expect(provider.todayData.evening, isTrue);
      expect(provider.todayData.prayers, contains('fajr'));
      expect(provider.todayData.totalDhikrCount, 8);
      expect(provider.bestStreak, 4);
      expect(provider.toJson()['bestStreak'], 4);
    });
  });
}
