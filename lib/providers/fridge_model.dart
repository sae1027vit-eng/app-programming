// 냉장고 재료 상태를 화면끼리 공유하는 Provider 모델

import 'package:flutter/foundation.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';

class FridgeModel with ChangeNotifier {
  FridgeModel([this.store = const IngredientStore()]);

  final IngredientStore store;

  List<Ingredient> _items = const [];
  bool _loading = true;
  bool _loadFailed = false;

  List<Ingredient> get items => _items;
  bool get loading => _loading;
  bool get loadFailed => _loadFailed;

  Future<void> load() async {
    try {
      _items = await store.load();
      _loadFailed = false;
    } on Exception {
      _loadFailed = true;
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> upsert(Ingredient item) => upsertAll([item]);

  Future<void> upsertAll(List<Ingredient> changes) async {
    if (changes.isEmpty) return;
    final current = await store.load();
    final byId = {for (final e in current) e.id: e};
    for (final change in changes) {
      byId[change.id] = change;
    }
    final next = byId.values.toList();
    await store.save(next);
    _items = List.unmodifiable(next);
    _loading = false;
    _loadFailed = false;
    notifyListeners();
  }
}
