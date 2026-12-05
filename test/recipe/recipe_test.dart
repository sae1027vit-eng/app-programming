import 'package:flutter_test/flutter_test.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';

void main() {
  final today = DateTime(2026, 11, 29);

  group('matchRecipe', () {
    test('보유·임박·만료·없는 재료를 구분하고 매칭률을 계산한다', () {
      const recipe = Recipe(
        id: 'test-recipe',
        name: '테스트 요리',
        ingredients: [
          RecipeIngredient(name: '계란'),
          RecipeIngredient(name: '양파'),
          RecipeIngredient(name: '대파'),
          RecipeIngredient(name: '두부'),
        ],
        steps: ['재료를 익힌다.'],
      );
      final fridge = [
        _ingredient('egg', '계란', DateTime(2026, 11, 30)),
        _ingredient('onion', '양파', DateTime(2026, 12, 20)),
        _ingredient('scallion', '대파', DateTime(2026, 11, 28)),
      ];

      final match = matchRecipe(
        recipe: recipe,
        ingredients: fridge,
        today: today,
      );

      expect(match.matchedIngredientCount, 2);
      expect(match.matchPercent, 50);
      expect(match.soonIngredientNames, ['계란']);
      expect(match.ingredientMatches[2].expiredQuantity, 1);
      expect(match.ingredientMatches[2].availableQuantity, 0);
      expect(match.ingredientMatches[3].shortageQuantity, 1);
    });

    test('냉장고 밖 상태의 재료는 매칭에 포함하지 않는다', () {
      const recipe = Recipe(
        id: 'test-recipe',
        name: '테스트 요리',
        ingredients: [RecipeIngredient(name: '계란')],
        steps: ['익힌다.'],
      );
      final eatenEgg = _ingredient(
        'egg',
        '계란',
        DateTime(2026, 12, 20),
        status: IngredientStatus.eaten,
      );

      final match = matchRecipe(
        recipe: recipe,
        ingredients: [eatenEgg],
        today: today,
      );

      expect(match.matchedIngredientCount, 0);
      expect(match.ingredientMatches.single.availableQuantity, 0);
    });

    test('같은 재료가 여러 건이면 수량을 합쳐 필요한 만큼만 배정한다', () {
      const recipe = Recipe(
        id: 'two-eggs',
        name: '계란 요리',
        ingredients: [RecipeIngredient(name: '계란', quantity: 2)],
        steps: ['익힌다.'],
      );
      final firstEgg = _ingredient(
        'egg-soon',
        '계란',
        DateTime(2026, 11, 30),
        quantity: 1,
      );
      final secondEgg = _ingredient(
        'egg-later',
        '계란',
        DateTime(2026, 12, 20),
        quantity: 3,
      );

      final match = matchRecipe(
        recipe: recipe,
        ingredients: [secondEgg, firstEgg],
        today: today,
      );

      expect(match.ingredientMatches.single.stockQuantity, 4);
      expect(match.ingredientMatches.single.availableQuantity, 2);
      expect(match.ingredientMatches.single.isFullyAvailable, isTrue);
      expect(match.ingredientUses.map((use) => use.quantity), [1, 1]);
      expect(
        match.ingredientUses.map((use) => use.ingredient.id),
        ['egg-soon', 'egg-later'],
      );
    });
  });

  group('recommendRecipes', () {
    test('매칭률 높은 순으로 정렬하고 재료가 없는 레시피는 제외한다', () {
      const recipes = [
        Recipe(
          id: 'partial',
          name: '부분 매칭',
          ingredients: [
            RecipeIngredient(name: '계란'),
            RecipeIngredient(name: '양파'),
          ],
          steps: ['익힌다.'],
        ),
        Recipe(
          id: 'none',
          name: '미매칭',
          ingredients: [RecipeIngredient(name: '두부')],
          steps: ['익힌다.'],
        ),
        Recipe(
          id: 'full',
          name: '완전 매칭',
          ingredients: [RecipeIngredient(name: '계란')],
          steps: ['익힌다.'],
        ),
      ];
      final fridge = [_ingredient('egg', '계란', DateTime(2026, 12, 20))];

      final recommendations = recommendRecipes(
        recipes: recipes,
        ingredients: fridge,
        today: today,
      );

      expect(
        recommendations.map((item) => item.recipe.id),
        ['full', 'partial'],
      );
      expect(recommendations.first.matchPercent, 100);
    });
  });

  group('Ingredient.finishedAt', () {
    test('완료 시각을 JSON으로 저장하고 다시 읽는다', () {
      final finishedAt = DateTime(2026, 11, 29, 18, 30);
      final eaten = _ingredient(
        'eaten-egg',
        '계란',
        DateTime(2026, 12, 20),
        quantity: 2,
        status: IngredientStatus.eaten,
        finishedAt: finishedAt,
      );

      expect(Ingredient.fromJson(eaten.toJson()), eaten);
    });

    test('finishedAt이 없는 기존 JSON도 읽는다', () {
      final legacyJson = _ingredient(
        'old-egg',
        '계란',
        DateTime(2026, 12, 20),
      ).toJson()..remove('finishedAt');

      final restored = Ingredient.fromJson(legacyJson);

      expect(restored.finishedAt, isNull);
    });
  });

  group('consumeRecipeIngredients', () {
    test('일부만 사용하면 남은 양과 별도의 다 먹음 기록을 보존한다', () {
      const recipe = Recipe(
        id: 'egg-tofu',
        name: '계란두부 요리',
        ingredients: [
          RecipeIngredient(name: '계란', quantity: 1),
          RecipeIngredient(name: '두부'),
        ],
        steps: ['익힌다.'],
      );
      final egg = _ingredient(
        'egg',
        '계란',
        DateTime(2026, 12, 20),
        quantity: 3,
      );
      final onion = _ingredient('onion', '양파', DateTime(2026, 12, 20));
      final oldRecord = _ingredient(
        'old',
        '우유',
        DateTime(2026, 11, 28),
        status: IngredientStatus.discarded,
      );
      final all = [egg, onion, oldRecord];
      final match = matchRecipe(
        recipe: recipe,
        ingredients: all,
        today: today,
      );
      final finishedAt = DateTime(2026, 11, 29, 18, 30);

      final updated = consumeRecipeIngredients(
        all,
        match,
        finishedAt: finishedAt,
      );

      expect(updated, hasLength(all.length + 1));
      expect(updated[0].id, egg.id);
      expect(updated[0].quantity, 2);
      expect(updated[0].status, IngredientStatus.inFridge);
      expect(updated[0].finishedAt, isNull);
      expect(updated[1].id, isNot(egg.id));
      expect(updated[1].name, egg.name);
      expect(updated[1].quantity, 1);
      expect(updated[1].status, IngredientStatus.eaten);
      expect(updated[1].finishedAt, finishedAt);
      expect(updated[2], onion);
      expect(updated[3], oldRecord);
      expect(egg.quantity, 3);
      expect(egg.status, IngredientStatus.inFridge);
      expect(egg.finishedAt, isNull);
    });

    test('전부 사용하면 0개가 아닌 사용량과 완료 시각을 eaten 기록에 남긴다', () {
      const recipe = Recipe(
        id: 'egg-dish',
        name: '계란 요리',
        ingredients: [RecipeIngredient(name: '계란', quantity: 2)],
        steps: ['익힌다.'],
      );
      final egg = _ingredient(
        'egg',
        '계란',
        DateTime(2026, 12, 20),
        quantity: 2,
      );
      final all = [egg];
      final match = matchRecipe(
        recipe: recipe,
        ingredients: all,
        today: today,
      );
      final finishedAt = DateTime(2026, 11, 29, 19);

      final updated = consumeRecipeIngredients(
        all,
        match,
        finishedAt: finishedAt,
      );

      expect(updated, hasLength(1));
      expect(updated.single.quantity, 2);
      expect(updated.single.status, IngredientStatus.eaten);
      expect(updated.single.finishedAt, finishedAt);
      expect(egg.quantity, 2);
      expect(egg.status, IngredientStatus.inFridge);
      expect(egg.finishedAt, isNull);
    });

    test('필요량보다 적으면 가지고 있는 양만큼 기록하고 부족량을 유지한다', () {
      const recipe = Recipe(
        id: 'two-eggs',
        name: '계란 요리',
        ingredients: [RecipeIngredient(name: '계란', quantity: 2)],
        steps: ['익힌다.'],
      );
      final egg = _ingredient(
        'egg',
        '계란',
        DateTime(2026, 12, 20),
        quantity: 1,
      );
      final all = [egg];
      final match = matchRecipe(
        recipe: recipe,
        ingredients: all,
        today: today,
      );
      final finishedAt = DateTime(2026, 11, 29, 20);

      final updated = consumeRecipeIngredients(
        all,
        match,
        finishedAt: finishedAt,
      );

      expect(updated.single.quantity, 1);
      expect(updated.single.status, IngredientStatus.eaten);
      expect(updated.single.finishedAt, finishedAt);
      expect(match.ingredientMatches.single.shortageQuantity, 1);
    });
  });
}

Ingredient _ingredient(
  String id,
  String name,
  DateTime expiry, {
  int quantity = 1,
  IngredientStatus status = IngredientStatus.inFridge,
  DateTime? finishedAt,
}) {
  return Ingredient(
    id: id,
    name: name,
    category: IngredientCategory.etc,
    quantity: quantity,
    expiry: expiry,
    status: status,
    finishedAt: finishedAt,
  );
}
