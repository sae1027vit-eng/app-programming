import 'dart:convert';

import 'package:namgimeopsi/models/ingredient.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 재료 목록을 기기에 저장하고 불러온다 (shared_preferences 사용).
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
      // 저장된 값이 깨져 있으면 빈 냉장고로 시작한다.
      return const [];
    }
  }

  Future<void> save(List<Ingredient> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
