class Ingredient {
  final String name;
  final double amount;
  final String unit;

  const Ingredient({
    required this.name,
    required this.amount,
    required this.unit,
  });

  Ingredient copyWith({String? name, double? amount, String? unit}) {
    return Ingredient(
      name: name ?? this.name,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
    );
  }

  factory Ingredient.fromMap(Map<String, Object?> map) {
    return Ingredient(
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      unit: map['unit'] as String,
    );
  }

  Map<String, Object?> toMap() => {
        'name': name,
        'amount': amount,
        'unit': unit,
      };
}
