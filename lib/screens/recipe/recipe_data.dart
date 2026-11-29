import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

/// 앱에 기본으로 넣어 두는 간단한 자취 요리 레시피.
class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;
  final List<String> ingredients;
  final List<String> steps;
}

const recipeCatalog = <Recipe>[
  Recipe(
    id: 'egg-fried-rice',
    name: '계란볶음밥',
    ingredients: ['계란', '밥', '대파'],
    steps: [
      '대파를 잘게 썰고 계란을 풀어 주세요.',
      '팬에 기름을 두르고 대파를 볶아 향을 내세요.',
      '계란을 넣어 익힌 뒤 밥을 넣고 고루 볶으세요.',
      '소금과 후추로 간을 맞추면 완성입니다.',
    ],
  ),
  Recipe(
    id: 'onion-rice-bowl',
    name: '양파덮밥',
    ingredients: ['양파', '밥', '계란', '간장'],
    steps: [
      '양파를 얇게 썰어 주세요.',
      '팬에 양파와 간장, 물을 넣고 부드러워질 때까지 졸이세요.',
      '계란을 풀어 넣고 반숙으로 익혀 주세요.',
      '따뜻한 밥 위에 올리면 완성입니다.',
    ],
  ),
  Recipe(
    id: 'egg-soup',
    name: '계란국',
    ingredients: ['계란', '대파', '두부'],
    steps: [
      '냄비에 물을 끓이고 두부를 한입 크기로 썰어 넣으세요.',
      '계란을 풀어 끓는 국물에 천천히 둘러 넣으세요.',
      '대파를 넣고 소금으로 간을 맞춰 주세요.',
    ],
  ),
  Recipe(
    id: 'tofu-braised',
    name: '두부조림',
    ingredients: ['두부', '양파', '대파', '간장'],
    steps: [
      '두부를 먹기 좋은 크기로 자르고 양파와 대파를 썰어 주세요.',
      '팬에 두부를 올리고 양파, 간장, 물을 넣으세요.',
      '양념이 자작해질 때까지 졸인 뒤 대파를 올려 마무리하세요.',
    ],
  ),
  Recipe(
    id: 'potato-stir-fry',
    name: '감자채볶음',
    ingredients: ['감자', '양파', '당근'],
    steps: [
      '감자와 양파, 당근을 가늘게 채 썰어 주세요.',
      '팬에 기름을 두르고 감자와 당근을 먼저 볶으세요.',
      '양파를 넣고 재료가 익을 때까지 볶은 뒤 소금으로 간을 맞추세요.',
    ],
  ),
];

/// 레시피에 필요한 재료와 냉장고 재료의 매칭 결과.
class RecipeMatch {
  const RecipeMatch({
    required this.recipe,
    required this.today,
    required this.availableIngredients,
    required this.missingIngredients,
    required this.expiredIngredients,
  });

  final Recipe recipe;
  final DateTime today;
  final List<Ingredient> availableIngredients;
  final List<String> missingIngredients;
  final List<String> expiredIngredients;

  int get totalIngredientCount => recipe.ingredients.length;

  int get matchedIngredientCount => availableIngredients.length;

  /// 재료가 하나도 없는 레시피는 0%로 표시한다.
  int get matchPercent => totalIngredientCount == 0
      ? 0
      : (matchedIngredientCount * 100 / totalIngredientCount).round();

  List<String> get soonIngredientNames => List<String>.unmodifiable(
    availableIngredients
        .where((item) => item.freshness(today) == Freshness.soon)
        .map((item) => item.name),
  );

  bool get usesSoonIngredient => soonIngredientNames.isNotEmpty;
}

/// 한 레시피가 냉장고 재료와 얼마나 맞는지 계산한다.
/// 이미 만료된 재료는 요리에 쓸 수 없으므로 보유 재료로 계산하지 않는다.
RecipeMatch matchRecipe({
  required Recipe recipe,
  required Iterable<Ingredient> ingredients,
  required DateTime today,
}) {
  final inFridge = ingredients
      .where((item) => item.status == IngredientStatus.inFridge)
      .toList();
  final available = <Ingredient>[];
  final missing = <String>[];
  final expired = <String>[];

  for (final recipeIngredient in recipe.ingredients) {
    final normalizedName = _normalizeIngredientName(recipeIngredient);
    final candidates = inFridge
        .where((item) => _normalizeIngredientName(item.name) == normalizedName)
        .toList()
      ..sort((a, b) => a.expiry.compareTo(b.expiry));

    Ingredient? usable;
    for (final candidate in candidates) {
      if (candidate.freshness(today) != Freshness.expired) {
        usable = candidate;
        break;
      }
    }

    if (usable != null) {
      // 같은 재료가 여러 건이면 유통기한이 가장 가까운 사용 가능 항목을 쓴다.
      available.add(usable);
    } else if (candidates.isEmpty) {
      missing.add(recipeIngredient);
    } else {
      expired.add(recipeIngredient);
    }
  }

  return RecipeMatch(
    recipe: recipe,
    today: today,
    availableIngredients: List<Ingredient>.unmodifiable(available),
    missingIngredients: List<String>.unmodifiable(missing),
    expiredIngredients: List<String>.unmodifiable(expired),
  );
}

/// 보유 재료가 하나 이상 있는 레시피만 매칭률 높은 순으로 추천한다.
/// 매칭률이 같으면 임박 재료를 더 많이 활용하는 레시피를 먼저 보여 준다.
List<RecipeMatch> recommendRecipes({
  required Iterable<Recipe> recipes,
  required Iterable<Ingredient> ingredients,
  required DateTime today,
}) {
  final allIngredients = List<Ingredient>.unmodifiable(ingredients);
  final recommendations = recipes
      .map(
        (recipe) => matchRecipe(
          recipe: recipe,
          ingredients: allIngredients,
          today: today,
        ),
      )
      .where((match) => match.matchedIngredientCount > 0)
      .toList();

  recommendations.sort((a, b) {
    final matchComparison = b.matchPercent.compareTo(a.matchPercent);
    if (matchComparison != 0) return matchComparison;

    final soonComparison = b.soonIngredientNames.length.compareTo(
      a.soonIngredientNames.length,
    );
    if (soonComparison != 0) return soonComparison;

    return a.recipe.name.compareTo(b.recipe.name);
  });

  return List<RecipeMatch>.unmodifiable(recommendations);
}

/// 레시피에서 사용한 냉장고 재료를 eaten으로 바꾼 전체 목록을 반환한다.
/// 원본 목록과 재료 객체는 직접 수정하지 않는다.
List<Ingredient> consumeRecipeIngredients(
  List<Ingredient> allIngredients,
  RecipeMatch match,
) {
  final usedIds = match.availableIngredients.map((item) => item.id).toSet();
  return List<Ingredient>.unmodifiable(
    allIngredients.map((item) {
      if (usedIds.contains(item.id) &&
          item.status == IngredientStatus.inFridge) {
        return item.copyWith(status: IngredientStatus.eaten);
      }
      return item;
    }),
  );
}

String _normalizeIngredientName(String name) => name
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'\s+'), '');
