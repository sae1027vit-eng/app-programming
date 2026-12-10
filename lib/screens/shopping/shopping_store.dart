// 장보기 항목 모델과 저장소

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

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

class ShoppingStore {
  static const shoppingKey = 'shopping_items';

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
}
