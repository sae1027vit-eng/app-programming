import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/shopping/shopping_store.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Ingredient fridgeItem(
  String name, {
  IngredientStatus status = IngredientStatus.inFridge,
}) => Ingredient(
  id: name,
  name: name,
  category: IngredientCategory.dairy,
  quantity: 2,
  expiry: DateTime(2026, 12, 20),
  status: status,
);

void setFridge(List<Ingredient> items) {
  SharedPreferences.setMockInitialValues({
    'ingredients': jsonEncode(items.map((e) => e.toJson()).toList()),
  });
}

void main() {
  late ShoppingStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = ShoppingStore();
  });

  test('장보기 목록은 냉장고(ingredients)와 다른 키에 저장된다', () async {
    await store.save([ShoppingItem(name: '우유', checked: true)]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(ShoppingStore.shoppingKey), isTrue);
    expect(prefs.containsKey('ingredients'), isFalse);
    final loaded = await store.load();
    expect(loaded.single.name, '우유');
    expect(loaded.single.checked, isTrue);
  });

  test('냉장고 이름은 냉장고에 있는 재료만 센다', () async {
    setFridge([
      fridgeItem('계란'),
      fridgeItem(' 대 파 '),
      fridgeItem('우유', status: IngredientStatus.eaten),
    ]);
    expect(await store.fridgeNames(), {'계란', '대파'});
  });

  test('구매한 재료는 냉장고 화면이 읽을 수 있는 형태로 저장된다', () async {
    setFridge([fridgeItem('계란')]);
    await store.addToFridge(['계란', '대파']);
    final fridge = await const IngredientStore().load();
    expect(fridge.map((e) => e.name), ['계란', '대파']);
    expect(fridge.last.category, IngredientCategory.etc);
    expect(fridge.last.quantity, 1);
    expect(fridge.last.status, IngredientStatus.inFridge);
    expect(fridge.first.quantity, 2);
  });

  test('다 먹은 재료와 이름이 같아도 새로 산 건 냉장고에 넣는다', () async {
    setFridge([fridgeItem('우유', status: IngredientStatus.eaten)]);
    await store.addToFridge(['우유']);
    final fridge = await const IngredientStore().load();
    expect(fridge.length, 2);
  });

  test('깨진 데이터는 빈 목록으로 처리', () async {
    SharedPreferences.setMockInitialValues({
      'shopping_items': 'not json',
      'ingredients': '{oops',
    });
    expect(await store.load(), isEmpty);
    expect(await store.fridgeNames(), isEmpty);
  });
}
