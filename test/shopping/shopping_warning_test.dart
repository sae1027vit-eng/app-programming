// 냉장고에 이미 있는 재료 표시·중복 경고 테스트

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/shopping/shopping_list.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget shoppingApp(ThemeData theme) => ChangeNotifierProvider(
  create: (_) => FridgeModel()..load(),
  child: MaterialApp(theme: theme, home: const ShoppingListPage()),
);

void main() {
  testWidgets('냉장고에 이미 있다는 문구는 빨간색으로 보인다', (tester) async {
    final milk = Ingredient(
      id: '1',
      name: '우유',
      category: IngredientCategory.etc,
      quantity: 1,
      expiry: DateTime(2026, 12, 10),
    );
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([milk.toJson()]),
      'shopping_items': jsonEncode([
        {'name': '우유', 'checked': false, 'addedAt': '2026-11-29T10:00:00.000'},
      ]),
    });
    final theme = buildAppTheme();
    await tester.pumpWidget(shoppingApp(theme));
    await tester.pumpAndSettle();

    final warning = tester.widget<Text>(find.text('냉장고에 이미 있음'));
    expect(warning.style?.color, theme.colorScheme.error);
  });

  testWidgets('다 먹은 재료는 냉장고에 있다고 표시하지 않는다', (tester) async {
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([
        Ingredient(
          id: '1',
          name: '우유',
          category: IngredientCategory.dairy,
          quantity: 1,
          expiry: DateTime(2026, 12, 10),
          status: IngredientStatus.eaten,
        ).toJson(),
      ]),
      'shopping_items': jsonEncode([
        {'name': '우유', 'checked': false, 'addedAt': '2026-11-29T10:00:00.000'},
      ]),
    });
    await tester.pumpWidget(shoppingApp(buildAppTheme()));
    await tester.pumpAndSettle();

    expect(find.text('우유'), findsOneWidget);
    expect(find.text('냉장고에 이미 있음'), findsNothing);
  });

  testWidgets('중복 경고 창의 두 버튼은 같은 크기로 나란히 보인다', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      'ingredients': jsonEncode([
        Ingredient(
          id: '1',
          name: '우유',
          category: IngredientCategory.dairy,
          quantity: 1,
          expiry: DateTime(2026, 12, 10),
        ).toJson(),
      ]),
    });
    await tester.pumpWidget(shoppingApp(buildAppTheme()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('shopping_input')), '우유');
    await tester.tap(find.byKey(const Key('shopping_add')));
    await tester.pumpAndSettle();

    final no = tester.getRect(find.widgetWithText(OutlinedButton, '취소'));
    final yes = tester.getRect(find.widgetWithText(FilledButton, '그래도 추가'));
    expect(yes.width, moreOrLessEquals(no.width, epsilon: 0.5));
    expect(yes.center.dy, moreOrLessEquals(no.center.dy, epsilon: 0.5));
  });
}
