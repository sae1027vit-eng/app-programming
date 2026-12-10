// 재료 목록 저장·불러오기 (shared_preferences)

import 'dart:convert';

import 'package:namgimeopsi/models/ingredient.dart';
import 'package:shared_preferences/shared_preferences.dart';

class IngredientStore {
  const IngredientStore();

  static const _key = 'ingredients';

  Future<List<Ingredient>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return const [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return List.unmodifiable(
        list.map((e) => Ingredient.fromJson(e as Map<String, dynamic>)),
      );
    } on FormatException {
      return const [];
    }
  }

  Future<void> save(List<Ingredient> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
