import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/recipe_provider.dart';
import '../widgets/recipe_card.dart';
import '../widgets/state_views.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';
import 'shopping_list_screen.dart';
import 'shopping_select_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecipeProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Resep'),
        actions: [
          IconButton(
            tooltip: 'Buat daftar belanja',
            icon: const Icon(Icons.playlist_add_check),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShoppingSelectScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Daftar belanja',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShoppingListScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              onChanged: context.read<RecipeProvider>().setQuery,
              decoration: const InputDecoration(
                hintText: 'Cari nama resep atau bahan',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ),
          Expanded(child: _buildBody(context, provider)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RecipeFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah resep'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, RecipeProvider p) {
    switch (p.status) {
      case LoadStatus.loading:
        return const LoadingView();
      case LoadStatus.error:
        return ErrorView(
          message: p.errorMessage ?? 'Terjadi kesalahan',
          onRetry: p.load,
        );
      case LoadStatus.ready:
        if (p.isEmpty) {
          return const EmptyView(
            icon: Icons.menu_book_outlined,
            title: 'Belum ada resep',
            message: 'Tekan tombol "Tambah resep" untuk menyimpan resep pertamamu.',
          );
        }
        if (p.hasNoSearchResult) {
          return EmptyView(
            icon: Icons.search_off,
            title: 'Tidak ditemukan',
            message: 'Tidak ada resep atau bahan yang cocok dengan "${p.query}".',
          );
        }
        final recipes = p.visibleRecipes;
        return RefreshIndicator(
          onRefresh: p.load,
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return RecipeCard(
                recipe: recipe,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RecipeDetailScreen(recipeId: recipe.id!),
                  ),
                ),
              );
            },
          ),
        );
    }
  }
}
