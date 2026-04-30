import 'package:flutter_test/flutter_test.dart';

import 'package:eventify/src/app.dart';

void main() {
  testWidgets('renders splash then navigation shell', (WidgetTester tester) async {
    await tester.pumpWidget(const EventifyApp());

    expect(find.text('EVENTIFY+'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Events'), findsOneWidget);
    expect(find.text('Attendance'), findsOneWidget);
  });
}
