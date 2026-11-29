import 'package:flutter/foundation.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';

/// 냉장고 재료를 한 곳에서 관리하고, 바뀌면 구독 중인 화면에 알린다. (L16)
///
/// 화면에서는 `Provider.of<FridgeModel>(context)`로 읽고,
/// 버튼을 눌렀을 때는 `listen: false`로 가져와 [upsert]나 [upsertAll]을 부른다.
class FridgeModel with ChangeNotifier {
  FridgeModel([this.store = const IngredientStore()]);

  final IngredientStore store;

  List<Ingredient> _items = const [];
  bool _loading = true;
  bool _loadFailed = false;

  /// 다 먹음·버림 기록까지 포함한 전체 재료.
  List<Ingredient> get items => _items;
  bool get loading => _loading;
  bool get loadFailed => _loadFailed;

  /// 저장된 재료를 다시 읽는다.
  /// 아직 Provider를 쓰지 않는 화면이 저장소를 바꿨을 때도 이 함수로 맞춘다.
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

  /// 재료 하나를 저장한다. 같은 id가 있으면 바꾸고, 없으면 추가한다.
  Future<void> upsert(Ingredient item) => upsertAll([item]);

  /// 여러 재료를 한 번에 저장한다. (요리 완료, 장보기 구매 등)
  /// 같은 id는 바꾸고 새 id는 뒤에 추가한다. 넘기지 않은 재료는 그대로 둔다.
  ///
  /// 다른 화면의 변경을 덮어쓰지 않도록 저장소를 다시 읽은 뒤 합친다.
  /// 저장에 실패하면 예외를 그대로 던지고 목록은 바꾸지 않는다.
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
