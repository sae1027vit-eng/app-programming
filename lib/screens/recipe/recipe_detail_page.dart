import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

/// ⑥ 레시피 상세 화면 (담당: B)
class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  bool _saving = false;

  RecipeMatch _matchFor(List<Ingredient> ingredients) => matchRecipe(
    recipe: widget.recipe,
    ingredients: ingredients,
    today: DateTime.now(),
  );

  Future<void> _completeCooking() async {
    if (_saving) return;

    final fridge = Provider.of<FridgeModel>(context, listen: false);
    final match = _matchFor(fridge.items);
    if (!match.hasUsableIngredients) return;

    final hasShortage = match.ingredientMatches.any(
      (item) => item.shortageQuantity > 0,
    );
    final message = hasShortage
        ? '요리에 필요한 양을 차감합니다. 수량이 부족한 재료는 냉장고에 있는 양까지만 기록하고, 나머지 재료는 그대로 둡니다.'
        : '레시피에서 사용한 수량만 다 먹음 기록으로 남깁니다. 일부 남은 재료는 냉장고 목록에 계속 표시됩니다.';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('요리를 완료할까요?'),
        content: Text(message),
        actionsPadding: const EdgeInsets.fromLTRB(
          AppSpacing.m,
          0,
          AppSpacing.m,
          AppSpacing.m,
        ),
        actions: [
          Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('취소'),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Expanded(
                child: SizedBox(
                  height: 48,
                  child: PrimaryButton(
                    label: '완료',
                    onPressed: () => Navigator.of(dialogContext).pop(true),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _saving = true);
    try {
      // 전체 갱신 목록을 넘겨야 기존 기록과 새 eaten 기록이 모두 보존된다.
      final currentFridge = Provider.of<FridgeModel>(context, listen: false);
      final currentMatch = _matchFor(currentFridge.items);
      final updated = consumeRecipeIngredients(
        currentFridge.items,
        currentMatch,
      );
      await currentFridge.upsertAll(updated);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('저장에 실패했어요. 다시 시도해 주세요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final fridge = Provider.of<FridgeModel>(context);
    final match = _matchFor(fridge.items);

    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe.name)),
      body: fridge.loading
          ? const Center(child: CircularProgressIndicator())
          : fridge.loadFailed
          ? const EmptyState(
              message: '재료를 불러오지 못했어요.\n냉장고 탭을 다시 눌러 주세요.',
              icon: Icons.error_outline,
            )
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: AppSpacing.page,
                    children: _buildContent(context, match),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.m),
                    child: PrimaryButton(
                      label: _saving ? '저장 중...' : '요리 완료',
                      onPressed: _saving || !match.hasUsableIngredients
                          ? null
                          : _completeCooking,
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _buildContent(BuildContext context, RecipeMatch match) {
    final available = match.ingredientMatches
        .where((item) => item.hasAvailable)
        .toList();
    final shortages = match.ingredientMatches
        .where((item) => item.shortageQuantity > 0)
        .toList();

    return [
      _RecipeSummary(match: match),
      SectionTitle('냉장고에 있는 재료 (${available.length})'),
      if (available.isEmpty)
        Text(
          '현재 냉장고에서 사용할 수 있는 재료가 없어요.',
          style: Theme.of(context).textTheme.bodyMedium,
        )
      else
        for (final item in available)
          ItemCard(
            title: item.requirement.name,
            subtitle: _availableDescription(item),
            trailing: StatusBadge(
              label: item.shortageQuantity > 0
                  ? '일부 부족'
                  : _isSauce(item)
                  ? '있음'
                  : '사용 ${item.availableQuantity}개',
              tone: item.shortageQuantity > 0 ? BadgeTone.warn : BadgeTone.good,
            ),
          ),
      SectionTitle('부족하거나 없는 재료 (${shortages.length})'),
      if (shortages.isEmpty)
        Text(
          '레시피에 필요한 수량을 모두 가지고 있어요.',
          style: Theme.of(context).textTheme.bodyMedium,
        )
      else
        for (final item in shortages)
          ItemCard(
            title: item.requirement.name,
            subtitle: _shortageDescription(item),
            trailing: StatusBadge(
              label: item.availableQuantity == 0 && item.expiredQuantity > 0
                  ? '만료'
                  : item.availableQuantity == 0
                  ? '없음'
                  : '부족 ${item.shortageQuantity}개',
              tone: item.availableQuantity == 0
                  ? BadgeTone.off
                  : BadgeTone.warn,
            ),
          ),
      SectionTitle('조리 순서'),
      for (var index = 0; index < widget.recipe.steps.length; index++)
        ItemCard(
          title: widget.recipe.steps[index],
          leading: Text(
            '${index + 1}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
    ];
  }

  /// 이번 요리에 쓰는 재료가 모두 소스면 true. 소스는 차감하지 않는다.
  bool _isSauce(RecipeIngredientMatch item) => item.uses.every(
    (use) => use.ingredient.category == IngredientCategory.sauce,
  );

  String _availableDescription(RecipeIngredientMatch item) {
    if (_isSauce(item)) return '소스는 차감하지 않아요';
    return '사용 가능 ${item.stockQuantity}개 · '
        '요리에서 ${item.availableQuantity}개 사용';
  }

  String _shortageDescription(RecipeIngredientMatch item) {
    final description =
        '필요 ${item.requirement.quantity}개 · '
        '사용 가능 ${item.availableQuantity}개 · '
        '부족 ${item.shortageQuantity}개';
    if (item.expiredQuantity == 0) return description;
    return '$description · 만료 ${item.expiredQuantity}개 제외';
  }
}

class _RecipeSummary extends StatelessWidget {
  const _RecipeSummary({required this.match});

  final RecipeMatch match;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '매칭률 ${match.matchPercent}%',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${match.matchedIngredientCount}/${match.totalIngredientCount}종의 재료가 냉장고에 있어요.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (match.usesSoonIngredient) ...[
              const SizedBox(height: AppSpacing.s),
              StatusBadge(
                label: '임박 재료 활용: ${match.soonIngredientNames.join(', ')}',
                tone: BadgeTone.warn,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
