// 냉장고 탭으로 돌아올 때 새로고침 테스트

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/main.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('다른 탭에서 냉장고에 넣은 재료가 냉장고 탭으로 돌아오면 보인다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const NamgimeopsiApp());
    await tester.pumpAndSettle();
    expect(find.text('대파'), findsNothing);

    await tester.tap(find.byIcon(Icons.shopping_cart));
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => const IngredientStore().save([
        Ingredient(
          id: 'p1',
          name: '대파',
          category: IngredientCategory.etc,
          quantity: 1,
          expiry: DateTime.now().add(const Duration(days: 7)),
        ),
      ]),
    );

    await tester.tap(find.byIcon(Icons.kitchen));
    await tester.pumpAndSettle();

    expect(find.text('대파'), findsOneWidget);
  });
}
