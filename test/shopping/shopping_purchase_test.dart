// 장보기 구매 후 냉장고 등록·저장 실패 테스트

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/shopping/shopping_list.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FailingStore extends IngredientStore {
  const FailingStore();

  @override
  Future<void> save(List<Ingredient> items) async => throw Exception('저장 실패');
}

Future<void> openWithChecked(
  WidgetTester tester,
  String name, {
  IngredientStore store = const IngredientStore(),
}) async {
  SharedPreferences.setMockInitialValues({
    'shopping_items': jsonEncode([
      {'name': name, 'checked': true, 'addedAt': '2026-11-29T10:00:00.000'},
    ]),
  });
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => FridgeModel(store)..load(),
      child: const MaterialApp(home: ShoppingListPage()),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('냉장고 저장에 실패하면 장보기 목록에 남고 알려 준다', (tester) async {
    await openWithChecked(tester, '대파', store: const FailingStore());

    await tester.tap(find.byKey(const Key('shopping_purchase')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('대파'), findsOneWidget);
    expect(find.text('저장에 실패했어요. 다시 시도해 주세요.'), findsOneWidget);
  });

  testWidgets('구매하기를 누르면 이름이 채워진 등록 화면이 열리고, 저장하면 냉장고로 간다', (tester) async {
    await openWithChecked(tester, '대파');

    await tester.tap(find.byKey(const Key('shopping_purchase')));
    await tester.pumpAndSettle();

    final nameField = tester.widget<TextField>(
      find.byKey(const Key('nameField')),
    );
    expect(nameField.controller?.text, '대파');

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('장보기 목록이 비어 있어요'), findsOneWidget);
    final fridge = await tester.runAsync(() => const IngredientStore().load());
    expect(fridge?.single.name, '대파');
  });

  testWidgets('등록 화면에서 뒤로 가면 장보기 목록에 그대로 남는다', (tester) async {
    await openWithChecked(tester, '우유');

    await tester.tap(find.byKey(const Key('shopping_purchase')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('우유'), findsOneWidget);
    final fridge = await tester.runAsync(() => const IngredientStore().load());
    expect(fridge, isEmpty);
  });
}
