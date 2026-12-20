import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../providers/recipe_provider.dart';
import '../services/format_utils.dart';
import '../services/validators.dart';

/// Satu baris input bahan (nama, jumlah, satuan).
class _IngredientFields {
  _IngredientFields({
    String initialName = '',
    String initialAmount = '',
    String initialUnit = '',
  })  : name = TextEditingController(text: initialName),
        amount = TextEditingController(text: initialAmount),
        unit = TextEditingController(text: initialUnit);

  final TextEditingController name;
  final TextEditingController amount;
  final TextEditingController unit;

  void dispose() {
    name.dispose();
    amount.dispose();
    unit.dispose();
  }
}

/// Form tambah resep (recipe == null) atau ubah resep.
class RecipeFormScreen extends StatefulWidget {
  const RecipeFormScreen({super.key, this.recipe});

  final Recipe? recipe;

  @override
  State<RecipeFormScreen> createState() => _RecipeFormScreenState();
}

class _RecipeFormScreenState extends State<RecipeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _portionsCtrl;
  late final TextEditingController _stepsCtrl;
  final List<_IngredientFields> _ingredients = [];
  bool _saving = false;

  bool get _isEdit => widget.recipe != null;

  @override
  void initState() {
    super.initState();
    final r = widget.recipe;
    _nameCtrl = TextEditingController(text: r?.name ?? '');
    _portionsCtrl = TextEditingController(text: r?.portions.toString() ?? '2');
    _stepsCtrl = TextEditingController(text: r?.steps.join('\n') ?? '');
    if (r != null && r.ingredients.isNotEmpty) {
      for (final i in r.ingredients) {
        _ingredients.add(_IngredientFields(
          initialName: i.name,
          initialAmount: formatAmount(i.amount),
          initialUnit: i.unit,
        ));
      }
    } else {
      _ingredients.add(_IngredientFields());
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _portionsCtrl.dispose();
    _stepsCtrl.dispose();
    for (final f in _ingredients) {
      f.dispose();
    }
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _addIngredient() => setState(() => _ingredients.add(_IngredientFields()));

  void _removeIngredient(_IngredientFields fields) {
    setState(() => _ingredients.remove(fields));
    fields.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final ingredients = [
      for (final f in _ingredients)
        Ingredient(
          name: f.name.text.trim(),
          amount: parseAmount(f.amount.text)!,
          unit: f.unit.text.trim(),
        ),
    ];
    if (ingredients.isEmpty) {
      _showSnack('Tambahkan minimal satu bahan');
      return;
    }

    final steps = _stepsCtrl.text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final base = widget.recipe;
    final recipe = Recipe(
      id: base?.id,
      name: _nameCtrl.text.trim(),
      portions: int.parse(_portionsCtrl.text.trim()),
      steps: steps,
      ingredients: ingredients,
      photoPath: base?.photoPath,
    );

    final provider = context.read<RecipeProvider>();
    setState(() => _saving = true);
    final ok = base == null
        ? await provider.addRecipe(recipe)
        : await provider.updateRecipe(recipe);
    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      _showSnack(provider.errorMessage ?? 'Gagal menyimpan resep');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Resep' : 'Tambah Resep')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama resep',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: validateRecipeName,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _portionsCtrl,
              decoration: const InputDecoration(
                labelText: 'Jumlah porsi',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: validatePortions,
            ),
            const SizedBox(height: 24),
            Text('Bahan', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final f in _ingredients)
              Padding(
                key: ObjectKey(f),
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 5,
                      child: TextFormField(
                        controller: f.name,
                        decoration: const InputDecoration(
                          labelText: 'Nama bahan',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => validateRequired(v, 'Nama bahan'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: f.amount,
                        decoration: const InputDecoration(
                          labelText: 'Jumlah',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        validator: validateAmount,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        controller: f.unit,
                        decoration: const InputDecoration(
                          labelText: 'Satuan',
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) => validateRequired(v, 'Satuan'),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Hapus bahan',
                      onPressed: _ingredients.length > 1
                          ? () => _removeIngredient(f)
                          : null,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addIngredient,
                icon: const Icon(Icons.add),
                label: const Text('Tambah bahan'),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _stepsCtrl,
              decoration: const InputDecoration(
                labelText: 'Langkah memasak',
                helperText: 'Tulis satu langkah per baris',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
              minLines: 4,
              maxLines: 10,
              keyboardType: TextInputType.multiline,
              validator: (v) => validateRequired(v, 'Langkah memasak'),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
