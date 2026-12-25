class Medicine {
  const Medicine({
    this.id,
    required this.name,
    required this.expiry,
    required this.quantity,
    required this.unit,
    required this.lowStockAt,
    this.person = '',
    this.notes = '',
  });

  final int? id;
  final String name, expiry, unit, person, notes;
  final double quantity, lowStockAt;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'expiry_date': expiry,
        'quantity': quantity,
        'unit': unit,
        'low_stock_at': lowStockAt,
        'person': person,
        'notes': notes,
      };

  factory Medicine.fromMap(Map<String, Object?> m) => Medicine(
        id: m['id'] as int,
        name: m['name'] as String,
        expiry: m['expiry_date'] as String,
        quantity: (m['quantity'] as num).toDouble(),
        unit: m['unit'] as String,
        lowStockAt: (m['low_stock_at'] as num).toDouble(),
        person: m['person'] as String,
        notes: m['notes'] as String,
      );
}