import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../services/database_service.dart';
import '../services/recipe_search.dart';

enum LoadStatus { loading, ready, error }

class RecipeProvider extends ChangeNotifier {
  RecipeProvider({DatabaseService? db}) : _db = db ?? DatabaseService.instance;

  final DatabaseService _db;

  List<Recipe> _recipes = [];
  String _query = '';
  LoadStatus _status = LoadStatus.loading;
  String? _errorMessage;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  String get query => _query;

  /// Semua resep (tanpa filter pencarian), dipakai untuk membuat daftar belanja.
  List<Recipe> get recipes => List.unmodifiable(_recipes);

  /// Resep yang sudah difilter oleh pencarian nama/bahan.
  List<Recipe> get visibleRecipes => searchRecipes(_recipes, _query);

  /// Belum ada resep sama sekali -> tampilkan "data kosong".
  bool get isEmpty => _recipes.isEmpty;

  /// Ada resep, tetapi pencarian tidak menemukan apa pun.
  bool get hasNoSearchResult => _recipes.isNotEmpty && visibleRecipes.isEmpty;

  Recipe? recipeById(int id) {
    for (final r in _recipes) {
      if (r.id == id) return r;
    }
    return null;
  }

  Future<void> load() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _recipes = await _db.getRecipes();
      _status = LoadStatus.ready;
    } catch (e) {
      _status = LoadStatus.error;
      _errorMessage = 'Gagal memuat resep: $e';
    }
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Future<bool> addRecipe(Recipe recipe) => _run(
        () async {
          await _db.insertRecipe(recipe);
        },
        'Gagal menyimpan resep',
      );

  Future<bool> updateRecipe(Recipe recipe) => _run(
        () => _db.updateRecipe(recipe),
        'Gagal mengubah resep',
      );

  Future<bool> deleteRecipe(int id) => _run(
        () => _db.deleteRecipe(id),
        'Gagal menghapus resep',
      );

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Menjalankan aksi database, lalu memuat ulang daftar agar selalu sinkron.
  /// Mengembalikan true jika berhasil (berguna untuk menutup form / snackbar).
  Future<bool> _run(Future<void> Function() action, String failMessage) async {
    try {
      await action();
      _recipes = await _db.getRecipes();
      _status = LoadStatus.ready;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = '$failMessage: $e';
      notifyListeners();
      return false;
    }
  }
}
