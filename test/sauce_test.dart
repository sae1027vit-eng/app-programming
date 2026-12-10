// 소스 카테고리(유통기한 없음, 차감 안 함) 테스트

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/ingredient_form_page.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';
import 'package:namgimeopsi/screens/shopping/bulk_entry_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';

final today = DateTime(2026, 12, 7);

Ingredient item(
  String id,
  String name,
  IngredientCategory category, {
  DateTime? expiry,
}) => Ingredient(
  id: id,
  name: name,
  category: category,
  quantity: 1,
  expiry: expiry ?? DateTime(2026, 12, 20),
);

void main() {
  final oldSauce = item(
    's',
    '간장',
    IngredientCategory.sauce,
    expiry: DateTime(2026, 1, 1),
  );

  test('소스는 날짜가 지나도 임박·만료가 되지 않는다', () {
    expect(oldSauce.hasExpiry, isFalse);
    expect(oldSauce.freshness(today), Freshness.fresh);
  });

  test('유통기한 순 정렬에서 소스는 맨 아래로 간다', () {
    final egg = item('e', '계란', IngredientCategory.etc);

    expect(sortByExpiry([oldSauce, egg]), [egg, oldSauce]);
  });

  test('요리를 완료해도 소스는 차감하지 않는다', () {
    const recipe = Recipe(
      id: 'r',
      name: '간장계란',
      ingredients: [
        RecipeIngredient(name: '간장'),
        RecipeIngredient(name: '계란'),
      ],
      steps: ['섞는다.'],
    );
    final all = [oldSauce, item('e', '계란', IngredientCategory.etc)];
    final match = matchRecipe(recipe: recipe, ingredients: all, today: today);

    final updated = consumeRecipeIngredients(all, match);

    expect(match.matchPercent, 100);
    expect(updated.first, oldSauce);
    expect(updated.last.status, IngredientStatus.eaten);
  });

  testWidgets('등록 화면에서 소스를 고르면 유통기한 버튼이 사라진다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: buildAppTheme(), home: const IngredientFormPage()),
    );
    expect(find.textContaining('유통기한'), findsOneWidget);

    await tester.tap(find.text('채소'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('소스').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('유통기한'), findsNothing);
  });

  testWidgets('일괄 입력에서 간장은 소스로 고르고 날짜 칸이 없다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const BulkEntryPage(names: ['간장']),
      ),
    );

    expect(find.text('소스'), findsOneWidget);
    expect(find.byIcon(Icons.calendar_month), findsNothing);
  });
}
