import 'package:riverpod_annotation/riverpod_annotation.dart';
part 'items_provider.g.dart';

@riverpod
List<String> items(Ref ref) {
  return ['A', 'B', 'c', 'd', 'e', 'f', 'g', 'h', 'i', 'k'];
}
