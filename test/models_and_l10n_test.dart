import 'package:adhkar_gaza/l10n/app_strings.dart';
import 'package:adhkar_gaza/models/daily_tracker.dart';
import 'package:adhkar_gaza/models/dhikr.dart';
import 'package:adhkar_gaza/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  _testDhikrModel();
  _testDayCompletion();
  _testUserProfile();
  _testAppStrings();
}

void _testDhikrModel() {
  group('Dhikr model', () {
    test('fromJson parses required fields and defaults optional ones', () {
      final dhikr = Dhikr.fromJson({
        'category': 'morning',
        'count': 3,
        'text': 'سبحان الله',
        'reference': 'صحيح مسلم',
      });
      expect(dhikr.category, 'morning');
      expect(dhikr.count, 3);
      expect(dhikr.text, 'سبحان الله');
      expect(dhikr.reference, 'صحيح مسلم');
      expect(dhikr.bienfaits, '');
      expect(dhikr.isPriority, isFalse);
      expect(dhikr.phonetic, '');
      expect(dhikr.translation, '');
      expect(dhikr.audioUrl, isNull);
    });

    test('fromJson parses all optional fields when supplied', () {
      final dhikr = Dhikr.fromJson({
        'category': 'evening',
        'count': 1,
        'text': 'الحمد لله',
        'reference': 'البخاري',
        'bienfaits': 'فضل عظيم',
        'isPriority': true,
        'phonetic': 'Alhamdulillah',
        'translation': 'Louange à Allah',
        'audioUrl': 'https://example.com/a.mp3',
      });
      expect(dhikr.isPriority, isTrue);
      expect(dhikr.phonetic, 'Alhamdulillah');
      expect(dhikr.translation, 'Louange à Allah');
      expect(dhikr.audioUrl, 'https://example.com/a.mp3');
    });
  });
}

void _testDayCompletion() {
  group('DayCompletion model', () {
    test('computes activity, ratios, and perfect day accurately', () {
      final empty = DayCompletion(dateKey: '2026-11-29');
      expect(empty.hasAnyActivity, isFalse);
      expect(empty.totalCompletedItems, 0);
      expect(empty.completionRatio, 0.0);
      expect(empty.isPerfectDay, isFalse);

      final perfect = DayCompletion(
        dateKey: '2026-11-29',
        morning: true,
        evening: true,
        prayers: ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'],
        totalDhikrCount: 42,
      );
      expect(perfect.hasAnyActivity, isTrue);
      expect(perfect.totalCompletedItems, 7);
      expect(perfect.completionRatio, 1.0);
      expect(perfect.isPerfectDay, isTrue);
    });

    test('toJson and fromJson roundtrip preserves values', () {
      final original = DayCompletion(
        dateKey: '2026-11-28',
        morning: true,
        evening: false,
        prayers: ['fajr', 'maghrib'],
        totalDhikrCount: 15,
      );
      final restored = DayCompletion.fromJson(original.toJson());
      expect(restored.dateKey, original.dateKey);
      expect(restored.morning, isTrue);
      expect(restored.evening, isFalse);
      expect(restored.prayers, ['fajr', 'maghrib']);
      expect(restored.totalDhikrCount, 15);
    });
  });
}

void _testUserProfile() {
  group('UserProfile model', () {
    test('toJson and fromJson roundtrip preserves profile data', () {
      final now = DateTime(2026, 11, 29, 10, 30);
      final user = UserProfile(
        id: 'uid_1',
        email: 'user@example.com',
        displayName: 'Wassim',
        photoUrl: 'avatar:crescent',
        createdAt: now,
      );
      final restored = UserProfile.fromJson(user.toJson());
      expect(restored.id, 'uid_1');
      expect(restored.email, 'user@example.com');
      expect(restored.displayName, 'Wassim');
      expect(restored.photoUrl, 'avatar:crescent');
      expect(restored.createdAt, now);
    });
  });
}

void _testAppStrings() {
  group('AppStrings localization', () {
    test('returns Arabic and French translations and interpolates params', () {
      expect(AppStrings.get('app_title', 'ar'), isNotEmpty);
      expect(AppStrings.get('app_title', 'fr'), isNotEmpty);
      expect(
        AppStrings.get('app_title', 'ar'),
        isNot(equals(AppStrings.get('app_title', 'fr'))),
      );
      final cityText = AppStrings.get('current_city', 'fr', {'city': 'Alger'});
      expect(cityText, contains('Alger'));
    });

    test('falls back safely when translation key is unknown', () {
      const unknown = 'nonexistent_translation_key_xyz';
      expect(AppStrings.get(unknown, 'fr'), unknown);
    });
  });
}
