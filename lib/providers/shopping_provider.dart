import 'package:flutter/foundation.dart';

import '../models/recipe.dart';
import '../models/shopping_item.dart';
import '../services/database_service.dart';
import '../services/shopping_merger.dart';
import 'recipe_provider.dart' show LoadStatus;

class ShoppingProvider extends ChangeNotifier {
  ShoppingProvider({DatabaseService? db})
      : _db = db ?? DatabaseService.instance;

  final DatabaseService _db;

  List<ShoppingItem> _items = [];
  final Set<int> _selectedIds = {};
  final Map<int, int> _portionsById = {};
  LoadStatus _status = LoadStatus.loading;
  String? _errorMessage;

  LoadStatus get status => _status;
  String? get errorMessage => _errorMessage;
  List<ShoppingItem> get items => List.unmodifiable(_items);
  Set<int> get selectedIds => Set.unmodifiable(_selectedIds);
  bool get isEmpty => _items.isEmpty;

  int get checkedCount => _items.where((i) => i.checked).length;

  bool isSelected(Recipe recipe) => _selectedIds.contains(recipe.id);

  /// Porsi yang dipakai untuk resep ini saat membuat daftar belanja.
  int portionFor(Recipe recipe) => _portionsById[recipe.id] ?? recipe.portions;

  Future<void> load() async {
    _status = LoadStatus.loading;
    _errorMessage = null;
    notifyListeners();
    try {
      _items = await _db.getShoppingItems();
      _status = LoadStatus.ready;
    } catch (e) {
      _status = LoadStatus.error;
      _errorMessage = 'Gagal memuat daftar belanja: $e';
    }
    notifyListeners();
  }

  void toggleSelection(Recipe recipe) {
    final id = recipe.id;
    if (id == null) return;
    if (!_selectedIds.remove(id)) _selectedIds.add(id);
    notifyListeners();
  }

  void setPortions(Recipe recipe, int portions) {
    final id = recipe.id;
    if (id == null || portions < 1) return;
    _portionsById[id] = portions;
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    _portionsById.clear();
    notifyListeners();
  }

  /// Membuat daftar belanja dari resep terpilih (dengan porsi yang diatur),
  /// menyimpannya, lalu memuat ulang agar tiap item punya id dari database.
  Future<bool> generateFrom(List<Recipe> allRecipes) async {
    final chosen =
        allRecipes.where((r) => _selectedIds.contains(r.id)).toList();
    if (chosen.isEmpty) {
      _errorMessage = 'Pilih minimal satu resep';
      notifyListeners();
      return false;
    }
    try {
      final built = buildShoppingList(chosen, portionsById: _portionsById);
      await _db.replaceShoppingItems(built);
      _items = await _db.getShoppingItems();
      _status = LoadStatus.ready;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Gagal membuat daftar belanja: $e';
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleChecked(ShoppingItem item) async {
    final id = item.id;
    if (id == null) return;
    final newValue = !item.checked;
    try {
      await _db.setItemChecked(id, newValue);
      _items = [
        for (final i in _items) i.id == id ? i.copyWith(checked: newValue) : i,
      ];
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Gagal memperbarui item: $e';
    }
    notifyListeners();
  }

  Future<void> clearList() async {
    try {
      await _db.clearShoppingItems();
      _items = [];
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Gagal menghapus daftar belanja: $e';
    }
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
