import 'dart:convert';

import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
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
/// 장보기 목록은 [shoppingKey]에 따로 저장하고,
/// 냉장고 재료는 공통 [IngredientStore]로만 읽고 쓴다.
class ShoppingStore {
  ShoppingStore({this.fridge = const IngredientStore()});

  static const shoppingKey = 'shopping_items';

  /// 새로 산 재료의 기본 유통기한 (냉장고 탭에서 수정 가능)
  static const defaultShelfDays = 7;

  /// 냉장고 재료 저장소 (A의 공통 저장소)
  final IngredientStore fridge;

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

  /// 지금 냉장고에 있는 재료 이름 (정규화된 이름).
  /// 다 먹음·버림 처리한 재료는 빼고 센다.
  Future<Set<String>> fridgeNames() async {
    final items = await fridge.load();
    return items
        .where((e) => e.status == IngredientStatus.inFridge)
        .map((e) => normalize(e.name))
        .toSet();
  }

  /// 재료 등록 화면에서 입력을 마친 재료들을 냉장고에 추가한다.
  /// 기존 재료(다 먹음·버림 기록 포함)를 지우지 않도록 전체 목록을 저장한다.
  Future<void> addIngredients(List<Ingredient> items) async {
    if (items.isEmpty) return;
    final current = await fridge.load();
    await fridge.save([...current, ...items]);
  }

  /// 구매한 재료를 냉장고에 Ingredient로 추가한다.
  /// 이미 냉장고에 있는 이름은 다시 넣지 않는다.
  Future<void> addToFridge(Iterable<String> names) async {
    final current = await fridge.load();
    final existing = current
        .where((e) => e.status == IngredientStatus.inFridge)
        .map((e) => normalize(e.name))
        .toSet();

    final now = DateTime.now();
    final added = <Ingredient>[];
    var seq = 0;
    for (final raw in names) {
      final name = raw.trim();
      final key = normalize(name);
      if (key.isEmpty || !existing.add(key)) continue;
      added.add(
        Ingredient(
          id: '${now.microsecondsSinceEpoch}_${seq++}',
          name: name,
          category: IngredientCategory.etc,
          quantity: 1,
          expiry: now.add(const Duration(days: defaultShelfDays)),
        ),
      );
    }
    if (added.isEmpty) return;
    // 기존 재료(다 먹음·버림 기록 포함)를 지우지 않도록 전체 목록을 저장한다.
    await fridge.save([...current, ...added]);
  }
}
