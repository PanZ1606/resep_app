import 'package:flutter/material.dart';

import '../models/recipe.dart';

class RecipeCard extends StatelessWidget {
  const RecipeCard({super.key, required this.recipe, required this.onTap});

  final Recipe recipe;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial =
        recipe.name.isEmpty
            ? '?'
            : String.fromCharCode(recipe.name.runes.first).toUpperCase();
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(child: Text(initial)),
        title: Text(recipe.name),
        subtitle: Text(
            '${recipe.portions} porsi • ${recipe.ingredients.length} bahan'),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
