import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:restart_tagxi/app/app.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Mock SharedPreferences to prevent MissingPluginException
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Wait for the delay in LoaderPage (2 seconds) to complete.
    await tester.pump(const Duration(seconds: 3));
    
    // Wait for navigation and animations to settle.
    await tester.pumpAndSettle();

    // Verify that the app builds the MaterialApp.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
