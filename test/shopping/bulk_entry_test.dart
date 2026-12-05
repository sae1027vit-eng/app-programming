import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/shopping/bulk_entry_page.dart';
import 'package:namgimeopsi/screens/shopping/shopping_list.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> openBulk(WidgetTester tester, List<String> names) async {
  // 좁은 휴대폰 화면에서도 넘치지 않는지 함께 확인한다.
  tester.view.physicalSize = const Size(360, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'shopping_items': jsonEncode([
      for (final name in names)
        {'name': name, 'checked': true, 'addedAt': '2026-11-29T10:00:00.000'},
    ]),
  });
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => FridgeModel()..load(),
      child: const MaterialApp(home: ShoppingListPage()),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('shopping_purchase')));
  await tester.pumpAndSettle();
}

void main() {
  test('이름으로 카테고리를 추측하고, 모르는 이름은 기타로 둔다', () {
    expect(guessCategory('대파'), IngredientCategory.vegetable);
    expect(guessCategory('돼지 고기'), IngredientCategory.meat);
    expect(guessCategory('우유'), IngredientCategory.dairy);
    expect(guessCategory('라면'), IngredientCategory.etc);
  });

  testWidgets('2개 이상 구매하면 한 화면에서 입력하고 한 번에 냉장고로 간다', (tester) async {
    await openBulk(tester, ['대파', '우유']);
    expect(find.byType(BulkEntryPage), findsOneWidget);

    await tester.tap(find.byKey(const Key('bulk_plus_1')));
    await tester.pump();
    await tester.tap(find.text('저장 (2개)'));
    await tester.pumpAndSettle();

    expect(find.text('장보기 목록이 비어 있어요'), findsOneWidget);
    final fridge = (await tester.runAsync(
      () => const IngredientStore().load(),
    ))!;
    expect(fridge.map((e) => e.name), ['대파', '우유']);
    expect(fridge.map((e) => e.category), [
      IngredientCategory.vegetable,
      IngredientCategory.dairy,
    ]);
    expect(fridge.map((e) => e.quantity), [1, 2]);
    expect(fridge[1].dDay(DateTime.now()), 10);
    expect(fridge.map((e) => e.id).toSet(), hasLength(2));
  });

  testWidgets('카테고리를 바꾸면 기본 유통기한도 따라 바뀐다', (tester) async {
    await openBulk(tester, ['라면', '우유']);

    await tester.tap(find.byKey(const Key('bulk_category_0')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('육류').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장 (2개)'));
    await tester.pumpAndSettle();

    final fridge = (await tester.runAsync(
      () => const IngredientStore().load(),
    ))!;
    expect(fridge.first.category, IngredientCategory.meat);
    expect(fridge.first.dDay(DateTime.now()), 3);
  });

  testWidgets('일괄 입력에서 뒤로 가면 장보기에 모두 남는다', (tester) async {
    await openBulk(tester, ['대파', '우유']);

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('대파'), findsOneWidget);
    expect(find.text('우유'), findsOneWidget);
    final fridge = await tester.runAsync(() => const IngredientStore().load());
    expect(fridge, isEmpty);
  });
}
