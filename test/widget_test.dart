import 'package:flutter_test/flutter_test.dart';
import 'package:medtime/main.dart';

void main() {
  testWidgets('shows splash then home', (tester) async {
    await tester.pumpWidget(const MedTimeApp());
    expect(find.text('Your health, right on time.'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming doses'), findsOneWidget);
  });
}
