import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:almari/main.dart';

void main() {
      testWidgets('Empty form shows errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FormScreen()));
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a name'), findsOneWidget);
  });
}