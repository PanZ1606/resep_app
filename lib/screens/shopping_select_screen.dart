import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../providers/shopping_provider.dart';
import '../widgets/state_views.dart';
import 'shopping_list_screen.dart';

/// Memilih beberapa resep (dan porsinya) untuk dibuatkan daftar belanja.
class ShoppingSelectScreen extends StatelessWidget {
  const ShoppingSelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final recipeProvider = context.watch<RecipeProvider>();
    final shopping = context.watch<ShoppingProvider>();
    final recipes = recipeProvider.recipes;
    final selectedCount = recipes.where(shopping.isSelected).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Resep'),
        actions: [
          TextButton(
            onPressed: selectedCount == 0 ? null : shopping.clearSelection,
            child: const Text('Reset'),
          ),
        ],
      ),
      body: _buildBody(recipeProvider, shopping),
      bottomNavigationBar: recipes.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed:
                      selectedCount == 0 ? null : () => _generate(context),
                  icon: const Icon(Icons.shopping_cart_checkout),
                  label: Text(selectedCount == 0
                      ? 'Pilih minimal satu resep'
                      : 'Buat daftar belanja ($selectedCount resep)'),
                ),
              ),
            ),
    );
  }

  Widget _buildBody(RecipeProvider recipeProvider, ShoppingProvider shopping) {
    switch (recipeProvider.status) {
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return ErrorView(
          message: recipeProvider.errorMessage ?? 'Terjadi kesalahan',
          onRetry: recipeProvider.load,
        );
      case LoadStatus.ready:
        final recipes = recipeProvider.recipes;
        if (recipes.isEmpty) {
          return const EmptyView(
            icon: Icons.menu_book_outlined,
            title: 'Belum ada resep',
            message: 'Tambahkan resep dulu sebelum membuat daftar belanja.',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: recipes.length,
          itemBuilder: (context, index) =>
              _buildTile(context, recipes[index], shopping),
        );
    }
  }

  Widget _buildTile(BuildContext context, Recipe recipe, ShoppingProvider shopping) {
    final selected = shopping.isSelected(recipe);
    final portions = shopping.portionFor(recipe);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          CheckboxListTile(
            value: selected,
            onChanged: (_) => shopping.toggleSelection(recipe),
            title: Text(recipe.name),
            subtitle: Text(
                '${recipe.ingredients.length} bahan • porsi asli ${recipe.portions}'),
          ),
          if (selected)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 8),
              child: Row(
                children: [
                  const Text('Porsi untuk belanja'),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Kurangi porsi',
                    onPressed: portions > 1
                        ? () => shopping.setPortions(recipe, portions - 1)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$portions',
                      style: Theme.of(context).textTheme.titleMedium),
                  IconButton(
                    tooltip: 'Tambah porsi',
                    onPressed: portions < 100
                        ? () => shopping.setPortions(recipe, portions + 1)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _generate(BuildContext context) async {
    final shopping = context.read<ShoppingProvider>();
    final recipes = context.read<RecipeProvider>().recipes;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // Daftar belanja lama (termasuk status centang) akan tertimpa.
    if (shopping.items.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Ganti daftar belanja?'),
          content: const Text(
              'Daftar belanja yang sekarang akan diganti dengan yang baru.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Ganti'),
            ),
          ],
        ),
      );
      if (replace != true) return;
    }

    final ok = await shopping.generateFrom(recipes);
    if (ok) {
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
        (route) => route.isFirst,
      );
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(shopping.errorMessage ?? 'Gagal membuat daftar belanja'),
        ),
      );
    }
  }
}
