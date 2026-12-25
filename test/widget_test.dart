import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:almari/main.dart';

void main() {
  testWidgets('Take one reduces the quantity', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Home()));

    expect(find.text('Quantity: 10'), findsOneWidget);

    await tester.tap(find.text('Take one'));
    await tester.pump();

    expect(find.text('Quantity: 9'), findsOneWidget);
  });
}