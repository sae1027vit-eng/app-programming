// 장보기 저장소 테스트

import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/screens/shopping/shopping_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  test('깨진 데이터는 빈 목록으로 처리', () async {
    SharedPreferences.setMockInitialValues({'shopping_items': 'not json'});
    expect(await store.load(), isEmpty);
  });
}
