import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medtime/main.dart';

void main() {
  testWidgets('shows splash then home', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MedTimeApp());
    expect(find.text('Your health, right on time.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming doses'), findsOneWidget);

    // Navigate to Profile and verify the Edit Profile screen opens cleanly.
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Personal information'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Save Profile'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('App settings'), findsOneWidget);
    expect(find.text('Save Settings'), findsOneWidget);
  });
}
