import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/recipe_cooking_provider.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';

void main() {
  final today = DateTime(2026, 11, 29);
  const recipe = Recipe(
    id: 'egg-dish',
    name: '계란 요리',
    ingredients: [RecipeIngredient(name: '계란')],
    steps: ['익힌다.'],
  );

  group('RecipeCookingProvider', () {
    test('사용량이 반영된 전체 재료 목록을 저장하고 성공을 반환한다', () async {
      final egg = _ingredient('egg', '계란', quantity: 3);
      final match = matchRecipe(
        recipe: recipe,
        ingredients: [egg],
        today: today,
      );
      List<Ingredient>? savedItems;
      final provider = RecipeCookingProvider(
        saveIngredients: (items) async {
          savedItems = items;
        },
      );

      final result = await provider.completeCooking(
        allIngredients: [egg],
        match: match,
      );

      expect(result, isTrue);
      expect(savedItems, isNotNull);
      expect(savedItems!.single.quantity, 2);
      expect(savedItems!.single.status, IngredientStatus.inFridge);
      expect(provider.isSaving, isFalse);
      expect(provider.errorMessage, isNull);
      provider.dispose();
    });

    test('저장 오류를 상태로 제공하고 실패를 반환한다', () async {
      final egg = _ingredient('egg', '계란');
      final match = matchRecipe(
        recipe: recipe,
        ingredients: [egg],
        today: today,
      );
      final provider = RecipeCookingProvider(
        saveIngredients: (_) async {
          throw StateError('저장 실패');
        },
      );

      final result = await provider.completeCooking(
        allIngredients: [egg],
        match: match,
      );

      expect(result, isFalse);
      expect(provider.isSaving, isFalse);
      expect(provider.errorMessage, '저장에 실패했어요. 다시 시도해 주세요.');
      provider.dispose();
    });
  });
}

Ingredient _ingredient(String id, String name, {int quantity = 1}) {
  return Ingredient(
    id: id,
    name: name,
    category: IngredientCategory.etc,
    quantity: quantity,
    expiry: DateTime(2026, 12, 20),
  );
}
