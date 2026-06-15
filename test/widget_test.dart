import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_open_lib/main.dart';
import 'package:flutter_open_lib/shared/services/preferences_service.dart';

void main() {
  testWidgets('App builds without error', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesServiceProvider.overrideWithValue(PreferencesService(prefs)),
        ],
        child: const MyApp(),
      ),
    );

    expect(find.text('Openlib'), findsOneWidget);
  });
}
