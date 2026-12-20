class ShoppingItem {
  final int? id;
  final String name;
  final double amount;
  final String unit;
  final bool checked;

  const ShoppingItem({
    this.id,
    required this.name,
    required this.amount,
    required this.unit,
    this.checked = false,
  });

  ShoppingItem copyWith({
    int? id,
    String? name,
    double? amount,
    String? unit,
    bool? checked,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      checked: checked ?? this.checked,
    );
  }

  factory ShoppingItem.fromMap(Map<String, Object?> map) {
    return ShoppingItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      unit: map['unit'] as String,
      checked: (map['checked'] as int) == 1,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'amount': amount,
        'unit': unit,
        'checked': checked ? 1 : 0,
      };
}
