import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../services/format_utils.dart';
import '../services/recipe_scaler.dart';
import '../widgets/state_views.dart';
import 'recipe_form_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final int recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  /// Porsi yang sedang dilihat; null = pakai porsi asli resep.
  int? _portions;

  Future<void> _confirmDelete(Recipe recipe) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus resep?'),
        content: Text('Resep "${recipe.name}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final provider = context.read<RecipeProvider>();
    final ok = await provider.deleteRecipe(recipe.id!);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.errorMessage ?? 'Gagal menghapus resep')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipe = context.watch<RecipeProvider>().recipeById(widget.recipeId);
    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyView(
          icon: Icons.search_off,
          title: 'Resep tidak ditemukan',
          message: 'Resep ini mungkin sudah dihapus.',
        ),
      );
    }

    final theme = Theme.of(context);
    final portions = _portions ?? recipe.portions;
    final ingredients =
        scaleIngredients(recipe.ingredients, recipe.portions, portions);

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RecipeFormScreen(recipe: recipe),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(recipe),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Text('Porsi', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Kurangi porsi',
                    onPressed:
                        portions > 1 ? () => setState(() => _portions = portions - 1) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$portions', style: theme.textTheme.titleLarge),
                  IconButton(
                    tooltip: 'Tambah porsi',
                    onPressed:
                        portions < 100 ? () => setState(() => _portions = portions + 1) : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
          ),
          if (portions != recipe.portions)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() => _portions = null),
                child: Text('Kembali ke ${recipe.portions} porsi asli'),
              ),
            ),
          const SizedBox(height: 16),
          Text('Bahan', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          for (final i in ingredients)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.circle, size: 8),
              title: Text('${formatAmount(i.amount)} ${i.unit} ${i.name}'),
            ),
          const SizedBox(height: 16),
          Text('Langkah memasak', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          for (var n = 0; n < recipe.steps.length; n++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(radius: 12, child: Text('${n + 1}')),
                  const SizedBox(width: 12),
                  Expanded(child: Text(recipe.steps[n])),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
