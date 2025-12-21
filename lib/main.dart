import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learn_12_20/pages/item_detail_page.dart';
import './items/items_provider.dart';
import 'favorites/favorites_provider.dart';

void main() {
  // runApp(const MyApp());
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends ConsumerWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(itemsProvider);
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text("Favorite list")),
      body: ListView.builder(
        itemBuilder: (context, index) {
          final item = items[index];
          final isFavorite = favorites.maybeWhen(
            data: (favorites) => favorites.contains(item),
            orElse: () => false,
          );
          return ListTile(
            leading: IconButton(
              onPressed: () {
                if (isFavorite) {
                  ref.read(favoritesProvider.notifier).removeItem(item);
                } else {
                  ref.read(favoritesProvider.notifier).addItem(item);
                }
              },
              icon: isFavorite
                  ? const Icon(Icons.favorite, color: Colors.pink)
                  : Icon(Icons.favorite_outline),
            ),
            title: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return ItemDetailPage(itemName: item);
                    },
                  ),
                );
              },
              child: Text(item),
            ),
          );
        },
        itemCount: items.length,
      ),
    );
  }
}
