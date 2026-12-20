import 'dart:convert';

import 'ingredient.dart';

class Recipe {
  final int? id;
  final String name;
  final int portions;
  final List<String> steps;
  final List<Ingredient> ingredients;
  final String? photoPath; // bonus: foto dari image_picker

  const Recipe({
    this.id,
    required this.name,
    required this.portions,
    this.steps = const [],
    this.ingredients = const [],
    this.photoPath,
  });

  Recipe copyWith({
    int? id,
    String? name,
    int? portions,
    List<String>? steps,
    List<Ingredient>? ingredients,
    String? photoPath,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      portions: portions ?? this.portions,
      steps: steps ?? this.steps,
      ingredients: ingredients ?? this.ingredients,
      photoPath: photoPath ?? this.photoPath,
    );
  }

  /// Bahan disimpan di tabel terpisah, jadi dikirim lewat parameter.
  factory Recipe.fromMap(
    Map<String, Object?> map, {
    List<Ingredient> ingredients = const [],
  }) {
    return Recipe(
      id: map['id'] as int?,
      name: map['name'] as String,
      portions: map['portions'] as int,
      steps: (jsonDecode(map['steps'] as String) as List).cast<String>(),
      ingredients: ingredients,
      photoPath: map['photo_path'] as String?,
    );
  }

  /// Hanya kolom tabel `recipes` (tanpa bahan).
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'portions': portions,
        'steps': jsonEncode(steps),
        'photo_path': photoPath,
      };
}
