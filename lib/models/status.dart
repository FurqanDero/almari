import 'medicine.dart';

List<String> statusOf(Medicine m, DateTime now) {
  final e = DateTime.parse(m.expiry);
  final days = DateTime.utc(e.year, e.month, e.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
  return [
    if (days < 0) 'Expired' else if (days <= 30) 'Expiring soon',
    if (m.quantity <= m.lowStockAt) 'Low stock',
  ];
}