import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/recipe_provider.dart';
import 'providers/shopping_provider.dart';
import 'screens/recipe_list_screen.dart';
import 'services/db_factory.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initDatabaseFactory();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => RecipeProvider()..load()),
        ChangeNotifierProvider(create: (_) => ShoppingProvider()..load()),
      ],
      child: const ResepApp(),
    ),
  );
}

class ResepApp extends StatelessWidget {
  const ResepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Buku Resep',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.orange, useMaterial3: true),
      home: const RecipeListScreen(),
    );
  }
}
