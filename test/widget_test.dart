// Basic Flutter widget test for Sicod app

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sicod/main.dart';

void main() {
  testWidgets('Sicod app smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: SicodApp(),
      ),
    );

    // Wait for the app to load
    await tester.pumpAndSettle();

    // Verify the app starts successfully
    expect(find.text('Sicod'), findsWidgets);
  });
}
