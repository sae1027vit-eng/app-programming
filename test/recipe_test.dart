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
        ingredients: ['계란', '양파', '대파', '두부'],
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
      expect(match.expiredIngredients, ['대파']);
      expect(match.missingIngredients, ['두부']);
    });

    test('냉장고 밖 상태의 재료는 매칭에 포함하지 않는다', () {
      const recipe = Recipe(
        id: 'test-recipe',
        name: '테스트 요리',
        ingredients: ['계란'],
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
      expect(match.missingIngredients, ['계란']);
    });
  });

  group('recommendRecipes', () {
    test('매칭률 높은 순으로 정렬하고 0% 레시피는 제외한다', () {
      const recipes = [
        Recipe(
          id: 'partial',
          name: '부분 매칭',
          ingredients: ['계란', '양파'],
          steps: ['익힌다.'],
        ),
        Recipe(
          id: 'none',
          name: '미매칭',
          ingredients: ['두부'],
          steps: ['익힌다.'],
        ),
        Recipe(
          id: 'full',
          name: '완전 매칭',
          ingredients: ['계란'],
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

  group('consumeRecipeIngredients', () {
    test('사용한 항목만 eaten 처리하고 전체 기록과 원본은 보존한다', () {
      const recipe = Recipe(
        id: 'egg-tofu',
        name: '계란두부 요리',
        ingredients: ['계란', '두부'],
        steps: ['익힌다.'],
      );
      final egg = _ingredient(
        'egg',
        '계란',
        DateTime(2026, 12, 20),
        quantity: 2,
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

      final updated = consumeRecipeIngredients(all, match);

      expect(updated, hasLength(all.length));
      expect(updated[0].status, IngredientStatus.eaten);
      expect(updated[0].quantity, 2);
      expect(updated[1].status, IngredientStatus.inFridge);
      expect(updated[2].status, IngredientStatus.discarded);
      expect(egg.status, IngredientStatus.inFridge);
    });
  });
}

Ingredient _ingredient(
  String id,
  String name,
  DateTime expiry, {
  int quantity = 1,
  IngredientStatus status = IngredientStatus.inFridge,
}) {
  return Ingredient(
    id: id,
    name: name,
    category: IngredientCategory.etc,
    quantity: quantity,
    expiry: expiry,
    status: status,
  );
}
