import 'package:namgimeopsi/models/ingredient.dart';

/// 레시피 한 번을 만들 때 필요한 재료와 수량.
/// 수량 단위는 냉장고 재료에 입력한 quantity 단위(개)와 같다.
class RecipeIngredient {
  const RecipeIngredient({required this.name, this.quantity = 1});

  final String name;
  final int quantity;
}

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

/// 재료 한 항목에서 요리에 실제로 사용할 수량.
class IngredientUse {
  const IngredientUse({required this.ingredient, required this.quantity});

  final Ingredient ingredient;
  final int quantity;
}

/// 레시피 재료 하나의 보유량과 필요한 양을 나타낸다.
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

  /// 이번 요리에서 실제로 차감할 수량. 필요량을 넘지 않는다.
  int get availableQuantity =>
      uses.fold<int>(0, (total, use) => total + use.quantity);

  int get shortageQuantity {
    final shortage = requirement.quantity - availableQuantity;
    return shortage > 0 ? shortage : 0;
  }

  bool get hasAvailable => availableQuantity > 0;

  bool get isFullyAvailable => shortageQuantity == 0;
}

/// 레시피와 냉장고 재료의 매칭 결과.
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

  /// 한 가지라도 냉장고에서 쓸 수 있는 재료의 종류 수.
  int get matchedIngredientCount =>
      ingredientMatches.where((item) => item.hasAvailable).length;

  /// 매칭률은 필요한 재료 종류 중 보유한 재료 종류의 비율이다.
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

/// 한 레시피의 재료별 보유량과 사용할 수량을 계산한다.
/// 유통기한이 지난 재료는 사용할 수 있는 양에서 제외한다.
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

    // 유통기한이 가까운 재료부터 사용하고, 여러 등록 건의 수량도 합산한다.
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

/// 냉장고에 쓸 수 있는 재료가 하나 이상 있는 레시피를 매칭률 순으로 추천한다.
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

/// 사용한 수량만큼 다 먹음 기록을 만들고, 전체 재료 목록을 돌려준다.
/// 일부 사용하면 원본은 남은 수량으로 냉장고에 두고, 별도 eaten 기록을 추가한다.
/// 전부 사용하면 0개로 만들지 않고 사용량 그대로 eaten 기록으로 바꾼다.
/// 원본 목록과 재료 객체는 직접 수정하지 않는다.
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
    // 소스는 조금씩 쓰므로 차감하지 않는다. 다 쓰면 냉장고에서 '다 먹음'을 누른다.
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
      // 전부 사용한 경우, 수량은 0이 아니라 사용한 수량으로 보존한다.
      updated.add(
        item.copyWith(
          quantity: usedQuantity,
          status: IngredientStatus.eaten,
          finishedAt: completedAt,
        ),
      );
      continue;
    }

    // 일부만 사용한 경우 원본 ID는 냉장고의 남은 재료로 유지한다.
    updated.add(
      item.copyWith(
        quantity: remainingQuantity,
        status: IngredientStatus.inFridge,
      ),
    );

    // 사용한 양은 별도 ID를 가진 이력으로 추가한다.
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
