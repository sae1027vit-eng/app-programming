import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/fridge_list_page.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 저장이 항상 실패하는 저장소.
class FailingStore extends IngredientStore {
  const FailingStore();

  @override
  Future<void> save(List<Ingredient> items) async {
    throw Exception('저장 실패');
  }
}

Ingredient item(String id, String name) => Ingredient(
  id: id,
  name: name,
  category: IngredientCategory.etc,
  quantity: 1,
  expiry: DateTime(2026, 12, 20),
);

void main() {
  test('다른 화면이 저장소에 넣은 재료를 지우지 않고 추가한다', () async {
    SharedPreferences.setMockInitialValues({});
    final model = FridgeModel();
    await model.load();
    // 모델이 읽은 뒤에 장보기 화면 등이 저장소를 직접 바꾼 상황
    await const IngredientStore().save([item('1', '대파')]);

    await model.upsert(item('2', '우유'));

    final saved = await const IngredientStore().load();
    expect(saved.map((e) => e.name), ['대파', '우유']);
    expect(model.items.map((e) => e.name), ['대파', '우유']);
  });

  test('같은 id는 새 값으로 바꾼다', () async {
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([item('1', '대파').toJson()]),
    });
    final model = FridgeModel();

    await model.upsert(item('1', '쪽파'));

    expect(model.items.map((e) => e.name), ['쪽파']);
  });

  test('여러 재료를 한 번에 바꾸고 추가하며, 알림은 한 번만 보낸다', () async {
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([
        item('1', '대파').toJson(),
        item('2', '계란').toJson(),
      ]),
    });
    final model = FridgeModel();
    var notified = 0;
    model.addListener(() => notified++);

    await model.upsertAll([
      item('2', '계란').copyWith(status: IngredientStatus.eaten),
      item('3', '우유'),
    ]);

    final saved = await const IngredientStore().load();
    expect(saved.map((e) => e.name), ['대파', '계란', '우유']);
    expect(saved[1].status, IngredientStatus.eaten);
    expect(notified, 1);
  });

  testWidgets('저장에 실패하면 알려 주고 목록에 넣지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => FridgeModel(const FailingStore())..load(),
        child: const MaterialApp(home: FridgeListPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('재료 등록'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nameField')), '계란');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('저장에 실패했어요. 다시 시도해 주세요.'), findsOneWidget);
    expect(find.text('계란'), findsNothing);
  });
}
