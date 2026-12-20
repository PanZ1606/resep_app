import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shopping_item.dart';
import '../providers/recipe_provider.dart' show LoadStatus;
import '../providers/shopping_provider.dart';
import '../services/format_utils.dart';
import '../widgets/state_views.dart';
import 'shopping_select_screen.dart';

/// Daftar belanja yang bisa dicentang satu per satu.
class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Belanja'),
        actions: [
          if (provider.items.isNotEmpty)
            IconButton(
              tooltip: 'Kosongkan daftar',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmClear(context, provider),
            ),
        ],
      ),
      body: _buildBody(context, provider),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ShoppingSelectScreen()),
        ),
        icon: const Icon(Icons.playlist_add_check),
        label: const Text('Pilih resep'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ShoppingProvider p) {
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
            icon: Icons.shopping_cart_outlined,
            title: 'Daftar belanja kosong',
            message:
                'Tekan "Pilih resep" untuk membuat daftar belanja dari beberapa resep sekaligus.',
          );
        }
        final total = p.items.length;
        final done = p.checkedCount;
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$done dari $total item sudah dibeli'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: done / total),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 88),
                itemCount: total,
                itemBuilder: (context, index) =>
                    _buildItem(context, p, p.items[index]),
              ),
            ),
          ],
        );
    }
  }

  Widget _buildItem(BuildContext context, ShoppingProvider p, ShoppingItem item) {
    final theme = Theme.of(context);
    final style = item.checked
        ? TextStyle(
            decoration: TextDecoration.lineThrough,
            color: theme.colorScheme.outline,
          )
        : null;
    return CheckboxListTile(
      value: item.checked,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        '${formatAmount(item.amount)} ${item.unit} ${item.name}',
        style: style,
      ),
      onChanged: (_) async {
        final messenger = ScaffoldMessenger.of(context);
        await p.toggleChecked(item);
        final error = p.errorMessage;
        if (error != null) {
          messenger.showSnackBar(SnackBar(content: Text(error)));
        }
      },
    );
  }

  Future<void> _confirmClear(BuildContext context, ShoppingProvider p) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kosongkan daftar belanja?'),
        content: const Text('Semua item akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) await p.clearList();
  }
}
