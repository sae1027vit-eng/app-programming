import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// 장보기 목록의 한 항목.
class ShoppingItem {
  ShoppingItem({required this.name, this.checked = false, DateTime? addedAt})
    : addedAt = addedAt ?? DateTime.now();

  final String name;
  bool checked;
  final DateTime addedAt;

  Map<String, dynamic> toJson() => {
    'name': name,
    'checked': checked,
    'addedAt': addedAt.toIso8601String(),
  };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    name: json['name'] as String,
    checked: json['checked'] as bool? ?? false,
    addedAt: DateTime.tryParse(json['addedAt'] as String? ?? ''),
  );
}

/// 장보기 목록 저장소.
///
/// 장보기 목록은 [shoppingKey]에 따로 저장하고, 냉장고 자재는 공통
/// [ingredientsKey]를 읽기/추가만 한다(기존 항목은 건드리지 않음).
class ShoppingStore {
  static const shoppingKey = 'shopping_items';
  static const ingredientsKey = 'ingredients';

  static String normalize(String name) =>
      name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');

  Future<List<ShoppingItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(shoppingKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(ShoppingItem.fromJson)
          .toList();
    } on FormatException {
      return [];
    }
  }

  Future<void> save(List<ShoppingItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      shoppingKey,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  /// 냉장고에 있는 자재 이름 목록 (정규화된 이름).
  ///
  /// 'ingredients' 값은 문자열 목록 또는 `{'name': ...}` 맵 목록 모두 허용한다.
  Future<Set<String>> fridgeNames() async {
    final list = await _readIngredients();
    return list.map(_nameOf).whereType<String>().map(normalize).toSet();
  }

  /// 구매한 자재를 냉장고('ingredients')에 추가한다.
  /// 이미 있는 이름은 다시 넣지 않는다. 기존 항목의 형태(문자열/맵)를 따른다.
  Future<void> addToFridge(Iterable<String> names) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await _readIngredients();
    final existing = list
        .map(_nameOf)
        .whereType<String>()
        .map(normalize)
        .toSet();
    final useStrings = list.isNotEmpty && list.every((e) => e is String);
    final now = DateTime.now().toIso8601String();
    for (final name in names) {
      final key = normalize(name);
      if (key.isEmpty || !existing.add(key)) continue;
      list.add(
        useStrings ? name.trim() : {'name': name.trim(), 'addedAt': now},
      );
    }
    await prefs.setString(ingredientsKey, jsonEncode(list));
  }

  Future<List<dynamic>> _readIngredients() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ingredientsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      return decoded is List ? List<dynamic>.from(decoded) : [];
    } on FormatException {
      return [];
    }
  }

  static String? _nameOf(dynamic e) {
    if (e is String) return e;
    if (e is Map && e['name'] is String) return e['name'] as String;
    return null;
  }
}
