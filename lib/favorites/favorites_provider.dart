import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'favorites_provider.g.dart';

const _key = 'favorites';

@riverpod
class Favorites extends _$Favorites {
  @override
  Future<Set<String>> build() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_key) ?? <String>[];
    return list.toSet();
  }

  Future<void> addItem(String item) async {
    final current = state.value ?? <String>{};
    final updated = {...current, item};

    await _saveSet(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> removeItem(String item) async {
    final current = state.value ?? <String>{};
    final updated = {...current}..remove(item);

    await _saveSet(updated);
    state = AsyncValue.data(updated);
  }

  Future<void> _saveSet(Set<String> set) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, set.toList(growable: false));
  }
}
