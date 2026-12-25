import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:almari/main.dart';

void main() {
    testWidgets('Tapping a medicine opens details', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Home()));
    await tester.tap(find.text('Panadol'));
    await tester.pumpAndSettle();
    expect(find.text('Edit'), findsOneWidget);
  });
}