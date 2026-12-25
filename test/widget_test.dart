import 'package:flutter_test/flutter_test.dart';

import 'package:almari/models/medicine.dart';
import 'package:almari/models/status.dart';

Medicine med(String expiry, double qty) => Medicine(
    name: 'Test', expiry: expiry, quantity: qty, unit: 'tablets', lowStockAt: 2);

void main() {
  final now = DateTime(2026, 12, 25);

  test('status labels', () {
    expect(statusOf(med('2026-12-24', 10), now), ['Expired']);
    expect(statusOf(med('2026-12-25', 10), now), ['Expiring soon']);
    expect(statusOf(med('2028-01-01', 2), now), ['Low stock']);
    expect(statusOf(med('2028-01-01', 10), now), isEmpty);
  });
}