import 'package:adhkar_gaza/providers/adhkar_provider.dart';
import 'package:adhkar_gaza/providers/theme_provider.dart';
import 'package:adhkar_gaza/widgets/auth/google_logo_widget.dart';
import 'package:adhkar_gaza/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  _testThemeProvider();
  _testAdhkarProvider();
  _testAuthWidgets();
}

void _testThemeProvider() {
  group('ThemeProvider', () {
    test('setThemeMode updates mode and dark/system getters', () {
      final provider = ThemeProvider();
      expect(provider.themeMode, ThemeMode.system);
      expect(provider.isSystemMode, isTrue);

      provider.setThemeMode(ThemeMode.dark);
      expect(provider.themeMode, ThemeMode.dark);
      expect(provider.isDarkMode, isTrue);
      expect(provider.isSystemMode, isFalse);
    });

    test('toggleTheme cycles system -> light -> dark -> system', () {
      final provider = ThemeProvider();
      provider.toggleTheme();
      expect(provider.themeMode, ThemeMode.light);
      provider.toggleTheme();
      expect(provider.themeMode, ThemeMode.dark);
      provider.toggleTheme();
      expect(provider.themeMode, ThemeMode.system);
    });
  });
}

void _testAdhkarProvider() {
  group('AdhkarProvider', () {
    test('setQuickMode updates preference and reset clears active flags', () async {
      final provider = AdhkarProvider();
      expect(provider.quickMode, isFalse);
      expect(provider.currentDhikr, isNull);
      expect(provider.canUndo, isFalse);

      await provider.setQuickMode(true);
      expect(provider.quickMode, isTrue);

      provider.reset();
      expect(provider.currentIndex, 0);
      expect(provider.isCompleted, isFalse);
      expect(provider.decrementCounter(), isFalse);
    });
  });
}

void _testAuthWidgets() {
  group('Auth and avatar widgets', () {
    testWidgets('GoogleLogoWidget renders at requested size', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: GoogleLogoWidget(size: 24))),
      );
      final sized = tester.widget<SizedBox>(find.byType(SizedBox).first);
      expect(sized.width, 24);
      expect(sized.height, 24);
    });

    testWidgets('UserAvatar renders user initial when logged in without photo', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: UserAvatar(displayName: 'Wassim', isLoggedIn: true),
          ),
        ),
      );
      expect(find.text('W'), findsOneWidget);
    });
  });
}
