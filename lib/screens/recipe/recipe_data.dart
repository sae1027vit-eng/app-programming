// 레시피 데이터와 냉장고 재료 매칭·차감 계산

import 'package:namgimeopsi/models/ingredient.dart';

class RecipeIngredient {
  const RecipeIngredient({required this.name, this.quantity = 1});

  final String name;
  final int quantity;
}

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
}

const recipeCatalog = <Recipe>[
  Recipe(
    id: 'egg-fried-rice',
    name: '계란볶음밥',
    ingredients: [
      RecipeIngredient(name: '계란', quantity: 2),
      RecipeIngredient(name: '밥'),
      RecipeIngredient(name: '대파'),
    ],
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
    ingredients: [
      RecipeIngredient(name: '양파'),
      RecipeIngredient(name: '밥'),
      RecipeIngredient(name: '계란'),
      RecipeIngredient(name: '간장'),
    ],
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
    ingredients: [
      RecipeIngredient(name: '계란', quantity: 2),
      RecipeIngredient(name: '대파'),
      RecipeIngredient(name: '두부'),
    ],
    steps: [
      '냄비에 물을 끓이고 두부를 한입 크기로 썰어 넣으세요.',
      '계란을 풀어 끓는 국물에 천천히 둘러 넣으세요.',
      '대파를 넣고 소금으로 간을 맞춰 주세요.',
    ],
  ),
  Recipe(
    id: 'tofu-braised',
    name: '두부조림',
    ingredients: [
      RecipeIngredient(name: '두부'),
      RecipeIngredient(name: '양파'),
      RecipeIngredient(name: '대파'),
      RecipeIngredient(name: '간장'),
    ],
    steps: [
      '두부를 먹기 좋은 크기로 자르고 양파와 대파를 썰어 주세요.',
      '팬에 두부를 올리고 양파, 간장, 물을 넣으세요.',
      '양념이 자작해질 때까지 졸인 뒤 대파를 올려 마무리하세요.',
    ],
  ),
  Recipe(
    id: 'potato-stir-fry',
    name: '감자채볶음',
    ingredients: [
      RecipeIngredient(name: '감자', quantity: 2),
      RecipeIngredient(name: '양파'),
      RecipeIngredient(name: '당근'),
    ],
    steps: [
      '감자와 양파, 당근을 가늘게 채 썰어 주세요.',
      '팬에 기름을 두르고 감자와 당근을 먼저 볶으세요.',
      '양파를 넣고 재료가 익을 때까지 볶은 뒤 소금으로 간을 맞추세요.',
    ],
  ),
];

class IngredientUse {
  const IngredientUse({required this.ingredient, required this.quantity});

  final Ingredient ingredient;
  final int quantity;
}

class RecipeIngredientMatch {
  const RecipeIngredientMatch({
    required this.requirement,
    required this.uses,
    required this.stockQuantity,
    required this.expiredQuantity,
  });

  final RecipeIngredient requirement;
  final List<IngredientUse> uses;
  final int stockQuantity;
  final int expiredQuantity;

  int get availableQuantity =>
      uses.fold<int>(0, (total, use) => total + use.quantity);

  int get shortageQuantity {
    final shortage = requirement.quantity - availableQuantity;
    return shortage > 0 ? shortage : 0;
  }

  bool get hasAvailable => availableQuantity > 0;

  bool get isFullyAvailable => shortageQuantity == 0;
}

class RecipeMatch {
  const RecipeMatch({
    required this.recipe,
    required this.today,
    required this.ingredientMatches,
  });

  final Recipe recipe;
  final DateTime today;
  final List<RecipeIngredientMatch> ingredientMatches;

  int get totalIngredientCount => ingredientMatches.length;

  int get matchedIngredientCount =>
      ingredientMatches.where((item) => item.hasAvailable).length;

  int get matchPercent => totalIngredientCount == 0
      ? 0
      : (matchedIngredientCount * 100 / totalIngredientCount).round();

  bool get hasUsableIngredients =>
      ingredientMatches.any((item) => item.hasAvailable);

  List<IngredientUse> get ingredientUses => List<IngredientUse>.unmodifiable([
    for (final item in ingredientMatches) ...item.uses,
  ]);

  List<String> get soonIngredientNames {
    final names = <String>{};
    for (final use in ingredientUses) {
      if (use.ingredient.freshness(today) == Freshness.soon) {
        names.add(use.ingredient.name);
      }
    }
    return List<String>.unmodifiable(names);
  }

  bool get usesSoonIngredient => soonIngredientNames.isNotEmpty;
}

RecipeMatch matchRecipe({
  required Recipe recipe,
  required Iterable<Ingredient> ingredients,
  required DateTime today,
}) {
  final inFridge = ingredients
      .where((item) => item.status == IngredientStatus.inFridge)
      .toList();
  final remainingQuantityById = <String, int>{
    for (final item in inFridge) item.id: item.quantity,
  };
  final matches = <RecipeIngredientMatch>[];

  for (final requirement in recipe.ingredients) {
    final normalizedName = _normalizeIngredientName(requirement.name);
    final candidates =
        inFridge
            .where(
              (item) => _normalizeIngredientName(item.name) == normalizedName,
            )
            .toList()
          ..sort((a, b) => a.expiry.compareTo(b.expiry));

    final uses = <IngredientUse>[];
    var quantityStillNeeded = requirement.quantity;

    for (final candidate in candidates) {
      if (quantityStillNeeded <= 0) break;
      if (candidate.freshness(today) == Freshness.expired) continue;

      final remaining = remainingQuantityById[candidate.id] ?? 0;
      if (remaining <= 0) continue;

      final quantityToUse = remaining < quantityStillNeeded
          ? remaining
          : quantityStillNeeded;
      uses.add(IngredientUse(ingredient: candidate, quantity: quantityToUse));
      remainingQuantityById[candidate.id] = remaining - quantityToUse;
      quantityStillNeeded -= quantityToUse;
    }

    final stockQuantity = candidates
        .where((item) => item.freshness(today) != Freshness.expired)
        .fold<int>(0, (total, item) => total + item.quantity);
    final expiredQuantity = candidates
        .where((item) => item.freshness(today) == Freshness.expired)
        .fold<int>(0, (total, item) => total + item.quantity);

    matches.add(
      RecipeIngredientMatch(
        requirement: requirement,
        uses: List<IngredientUse>.unmodifiable(uses),
        stockQuantity: stockQuantity,
        expiredQuantity: expiredQuantity,
      ),
    );
  }

  return RecipeMatch(
    recipe: recipe,
    today: today,
    ingredientMatches: List<RecipeIngredientMatch>.unmodifiable(matches),
  );
}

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
      .where((match) => match.hasUsableIngredients)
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

List<Ingredient> consumeRecipeIngredients(
  List<Ingredient> allIngredients,
  RecipeMatch match, {
  DateTime? finishedAt,
}) {
  final completedAt = finishedAt ?? DateTime.now();
  final usedQuantityById = <String, int>{};
  for (final use in match.ingredientUses) {
    usedQuantityById.update(
      use.ingredient.id,
      (quantity) => quantity + use.quantity,
      ifAbsent: () => use.quantity,
    );
  }

  final existingIds = allIngredients.map((item) => item.id).toSet();
  final updated = <Ingredient>[];

  for (final item in allIngredients) {
    final requestedQuantity = usedQuantityById[item.id] ?? 0;
    if (requestedQuantity <= 0 ||
        item.status != IngredientStatus.inFridge ||
        item.category == IngredientCategory.sauce) {
      updated.add(item);
      continue;
    }

    final usedQuantity = requestedQuantity > item.quantity
        ? item.quantity
        : requestedQuantity;
    if (usedQuantity <= 0) {
      updated.add(item);
      continue;
    }

    final remainingQuantity = item.quantity - usedQuantity;
    if (remainingQuantity == 0) {
      updated.add(
        item.copyWith(
          quantity: usedQuantity,
          status: IngredientStatus.eaten,
          finishedAt: completedAt,
        ),
      );
      continue;
    }

    updated.add(
      item.copyWith(
        quantity: remainingQuantity,
        status: IngredientStatus.inFridge,
      ),
    );

    final consumedId = _newConsumedRecordId(item.id, completedAt, existingIds);
    updated.add(
      Ingredient(
        id: consumedId,
        name: item.name,
        category: item.category,
        quantity: usedQuantity,
        expiry: item.expiry,
        status: IngredientStatus.eaten,
        finishedAt: completedAt,
      ),
    );
  }

  return List<Ingredient>.unmodifiable(updated);
}

String _newConsumedRecordId(
  String sourceId,
  DateTime finishedAt,
  Set<String> existingIds,
) {
  final baseId = '${sourceId}_eaten_${finishedAt.microsecondsSinceEpoch}';
  var candidateId = baseId;
  var suffix = 1;

  while (existingIds.contains(candidateId)) {
    candidateId = '$baseId-$suffix';
    suffix++;
  }

  existingIds.add(candidateId);
  return candidateId;
}

String _normalizeIngredientName(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '');
