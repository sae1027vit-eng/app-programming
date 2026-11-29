import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/screens/shopping/shopping_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ShoppingStore store;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = ShoppingStore();
  });

  test('장보기 목록은 ingredients 와 다른 키에 저장된다', () async {
    await store.save([ShoppingItem(name: '우유', checked: true)]);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(ShoppingStore.shoppingKey), isTrue);
    expect(prefs.containsKey(ShoppingStore.ingredientsKey), isFalse);
    expect(ShoppingStore.shoppingKey, isNot(ShoppingStore.ingredientsKey));

    final loaded = await store.load();
    expect(loaded.single.name, '우유');
    expect(loaded.single.checked, isTrue);
  });

  test('냉장고 이름은 문자열/맵 형식 모두 읽는다', () async {
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([
        '계란',
        {'name': ' 대 파 '},
      ]),
    });
    expect(await store.fridgeNames(), {'계란', '대파'});
  });

  test('addToFridge 는 중복 없이 추가하고 기존 항목을 유지한다', () async {
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([
        {'name': '계란', 'expiry': '2026-12-01'},
      ]),
    });
    await store.addToFridge(['계란', '우유']);
    final prefs = await SharedPreferences.getInstance();
    final list = jsonDecode(prefs.getString('ingredients')!) as List;
    expect(list.length, 2);
    expect(list.first['expiry'], '2026-12-01');
    expect(list.last['name'], '우유');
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
