import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../models/shopping_item.dart';

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'resep.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE recipes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            portions INTEGER NOT NULL,
            steps TEXT NOT NULL,
            photo_path TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE ingredients (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            recipe_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            amount REAL NOT NULL,
            unit TEXT NOT NULL,
            FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
          )
        ''');
        await db.execute('''
          CREATE TABLE shopping_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            amount REAL NOT NULL,
            unit TEXT NOT NULL,
            checked INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
  }

  // ---------- Resep ----------

  Future<int> insertRecipe(Recipe recipe) async {
    final db = await _database;
    return db.transaction((txn) async {
      final id = await txn.insert('recipes', recipe.toMap());
      await _insertIngredients(txn, id, recipe.ingredients);
      return id;
    });
  }

  Future<List<Recipe>> getRecipes() async {
    final db = await _database;
    final recipeRows = await db.query('recipes', orderBy: 'name COLLATE NOCASE');
    final ingredientRows = await db.query('ingredients', orderBy: 'id');

    final byRecipe = <int, List<Ingredient>>{};
    for (final row in ingredientRows) {
      byRecipe
          .putIfAbsent(row['recipe_id'] as int, () => [])
          .add(Ingredient.fromMap(row));
    }

    return recipeRows
        .map((row) => Recipe.fromMap(
              row,
              ingredients: byRecipe[row['id'] as int] ?? const [],
            ))
        .toList();
  }

  Future<void> updateRecipe(Recipe recipe) async {
    final id = recipe.id;
    if (id == null) {
      throw ArgumentError('Resep yang diubah harus punya id');
    }
    final db = await _database;
    await db.transaction((txn) async {
      await txn.update('recipes', recipe.toMap(), where: 'id = ?', whereArgs: [id]);
      await txn.delete('ingredients', where: 'recipe_id = ?', whereArgs: [id]);
      await _insertIngredients(txn, id, recipe.ingredients);
    });
  }

  Future<void> deleteRecipe(int id) async {
    final db = await _database;
    await db.delete('recipes', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> _insertIngredients(
    DatabaseExecutor txn,
    int recipeId,
    List<Ingredient> ingredients,
  ) async {
    for (final ingredient in ingredients) {
      await txn.insert('ingredients', {
        ...ingredient.toMap(),
        'recipe_id': recipeId,
      });
    }
  }

  // ---------- Daftar belanja ----------

  /// Mengganti seluruh daftar belanja dengan hasil gabungan resep terbaru.
  Future<void> replaceShoppingItems(List<ShoppingItem> items) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete('shopping_items');
      for (final item in items) {
        await txn.insert('shopping_items', item.toMap()..remove('id'));
      }
    });
  }

  Future<List<ShoppingItem>> getShoppingItems() async {
    final db = await _database;
    final rows = await db.query('shopping_items', orderBy: 'id');
    return rows.map(ShoppingItem.fromMap).toList();
  }

  Future<void> setItemChecked(int id, bool checked) async {
    final db = await _database;
    await db.update(
      'shopping_items',
      {'checked': checked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearShoppingItems() async {
    final db = await _database;
    await db.delete('shopping_items');
  }
}
