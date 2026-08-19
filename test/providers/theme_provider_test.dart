import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/task/presentation/providers/theme_provider.dart';

void main() {
  late ThemeProvider provider;

  setUp(() {
    provider = ThemeProvider();
  });

  group('ThemeProvider', () {
    test('initial themeMode is system', () {
      expect(provider.themeMode, ThemeMode.system);
    });

    test('toggleTheme(true) sets dark mode', () {
      provider.toggleTheme(true);
      expect(provider.themeMode, ThemeMode.dark);
    });

    test('toggleTheme(false) sets light mode', () {
      provider.toggleTheme(true);
      provider.toggleTheme(false);
      expect(provider.themeMode, ThemeMode.light);
    });

    test('setThemeMode updates themeMode', () {
      provider.setThemeMode(ThemeMode.dark);
      expect(provider.themeMode, ThemeMode.dark);

      provider.setThemeMode(ThemeMode.light);
      expect(provider.themeMode, ThemeMode.light);

      provider.setThemeMode(ThemeMode.system);
      expect(provider.themeMode, ThemeMode.system);
    });

    test('notifies listeners on toggleTheme', () {
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.toggleTheme(true);
      provider.toggleTheme(false);

      expect(notifyCount, 2);
    });

    test('notifies listeners on setThemeMode', () {
      int notifyCount = 0;
      provider.addListener(() => notifyCount++);

      provider.setThemeMode(ThemeMode.dark);
      expect(notifyCount, 1);
    });

    testWidgets('isDarkMode(context) returns true when system is dark', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: Builder(
            builder: (context) {
              expect(provider.isDarkMode(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isDarkMode(context) returns false when system is light', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.light),
          child: Builder(
            builder: (context) {
              expect(provider.isDarkMode(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isDarkMode(context) returns true when ThemeMode.dark (ignores system)', (tester) async {
      provider.toggleTheme(true);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.light),
          child: Builder(
            builder: (context) {
              // Explicit dark mode overrides system light
              expect(provider.isDarkMode(context), isTrue);
              return const SizedBox();
            },
          ),
        ),
      );
    });

    testWidgets('isDarkMode(context) returns false when ThemeMode.light (ignores system)', (tester) async {
      provider.toggleTheme(false);
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: Builder(
            builder: (context) {
              // Explicit light mode overrides system dark
              expect(provider.isDarkMode(context), isFalse);
              return const SizedBox();
            },
          ),
        ),
      );
    });
  });
}
