// Checks that the screens fit on a phone and on a desktop-size window
//(a layout overflow makes the test fail).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart'; // Needed for inMemoryDatabasePath
import 'package:sqflite_common_ffi/sqflite_ffi.dart'; // Needed for PC engine
import 'package:lab4_stylets/add_outfit_sheet.dart';
import 'package:lab4_stylets/aesthetic_screen.dart';
import 'package:lab4_stylets/auth_screen.dart';
import 'package:lab4_stylets/database.dart'; // <--- ADD THIS IMPORT
import 'package:lab4_stylets/models.dart';
import 'package:lab4_stylets/outfit_view_page.dart';
import 'package:lab4_stylets/theme.dart';
import 'package:lab4_stylets/wardrobe_screen.dart';

void main() {
  // --- SETUP DATABASE FOR TESTS ---
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUpAll(() async {
    // Initialize the global 'db' variable with an empty in-memory database
    db = await AppDatabase.open(inMemoryDatabasePath);
  });

  tearDownAll(() => db.close());
  // --------------------------------

  const sizes = {'phone': Size(412, 915), 'desktop': Size(1280, 800)};
  final user = User(1, 'demo@test.com', 'rock_punk');

  Future<void> show(WidgetTester tester, Size size, Widget screen) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: appTheme(AppColors.brand), home: screen),
    );
    await tester.pumpAndSettle();
  }

  // NEW HELPER: For screens with infinite animations (like GlowBackground)
  Future<void> showStatic(WidgetTester tester, Size size, Widget screen) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(theme: appTheme(AppColors.brand), home: screen),
    );
    // Pump once to build the tree, but DON'T settle (wait for animations)
    await tester.pump();
  }

  for (final entry in sizes.entries) {

    testWidgets('login screen fits on ${entry.key}', (tester) async {
      await show(
        tester,
        entry.value,
        AuthScreen(
          onLogin: (_) {},
          onToggleTheme: () {},
          isDarkMode: true,
        ),
      );
      expect(find.text('Log in'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('aesthetic picker fits on ${entry.key}', (tester) async {
      await show(
        tester,
        entry.value,
        AestheticPickerScreen(
          user: user,
          onSaved: (_) {},
          onLogout: () {},
          onCancel: () {},
        ),
      );
      expect(find.text('Save my aesthetic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    // WARDROBE TEST: Use showStatic to avoid timeout from GlowBackground
    testWidgets('wardrobe fits on ${entry.key}', (tester) async {
      await showStatic(
        tester,
        entry.value,
        WardrobeScreen(
          user: user,
          onChangeStyle: () {},
          onLogout: () {},
          onToggleTheme: () {},
          isDarkMode: true,
        ),
      );
      expect(find.text('My Wardrobe'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('new-fit sheet fits on ${entry.key}', (tester) async {
      await show(
        tester,
        entry.value,
        Scaffold(body: AddOutfitSheet(user: user, category: 'rock_punk')),
      );
      expect(find.text('Save outfit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('outfit viewer fits on ${entry.key}', (tester) async {
      final outfit = Outfit(
        id: 1,
        userId: 1,
        category: 'rock_punk',
        title: 'Friday gig fit',
        notes: 'Leather jacket, band tee, silver chains and Docs',
        image: _tinyPng,
        createdAt: '2026-11-27T15:39:00.000',
      );
      await show(tester, entry.value, OutfitViewPage(outfit: outfit));
      expect(find.text('Friday gig fit'), findsOneWidget);
      expect(find.text('ROCK PUNK · 27 NOV 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

/// A 1x1 pixel PNG, used as a fake outfit photo.
final _tinyPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);