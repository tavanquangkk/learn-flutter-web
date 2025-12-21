import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../favorites/favorites_provider.dart';

class ItemDetailPage extends ConsumerStatefulWidget {
  final String itemName;
  ItemDetailPage({required this.itemName, super.key});
  @override
  ConsumerState<ItemDetailPage> createState() {
    // TODO: implement createState
    return _ItemDetailPageState();
  }
}

class _ItemDetailPageState extends ConsumerState<ItemDetailPage> {
  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final favoriteName = widget.itemName;
    final favorites = ref.watch(favoritesProvider);
    final isFavorite = favorites.maybeWhen(
      data: (data) => data.contains(favoriteName),
      orElse: () => false,
    );
    return Scaffold(
      appBar: AppBar(title: Text("$favoriteName")),
      body: Center(
        child: Column(
          children: [
            Text("$favoriteName"),
            IconButton(
              onPressed: () {
                if (!isFavorite) {
                  ref.read(favoritesProvider.notifier).addItem(favoriteName);
                } else {
                  ref.read(favoritesProvider.notifier).removeItem(favoriteName);
                }
              },
              icon: isFavorite
                  ? Icon(Icons.favorite, color: Colors.pink)
                  : Icon(Icons.favorite_outline),
            ),
          ],
        ),
      ),
    );
  }
}
