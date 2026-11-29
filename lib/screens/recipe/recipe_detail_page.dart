import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

/// ⑥ 레시피 상세 화면 (담당: B)
class RecipeDetailPage extends StatefulWidget {
  const RecipeDetailPage({
    super.key,
    required this.recipe,
    this.store = const IngredientStore(),
    this.today = DateTime.now,
  });

  final Recipe recipe;
  final IngredientStore store;
  final DateTime Function() today;

  @override
  State<RecipeDetailPage> createState() => _RecipeDetailPageState();
}

class _RecipeDetailPageState extends State<RecipeDetailPage> {
  // 🔵 [Provider ①/③] _all, _loading 대신 FridgeModel에서 읽기
  List<Ingredient> _all = const [];
  bool _loading = true;
  bool _saving = false;

  RecipeMatch get _match => matchRecipe(
    recipe: widget.recipe,
    ingredients: _all,
    today: widget.today(),
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  // 🔵 [Provider ②/③] 모델을 읽으면 이 _load 함수는 필요 없음
  Future<void> _load() async {
    final items = await widget.store.load();
    if (!mounted) return;
    setState(() {
      _all = items;
      _loading = false;
    });
  }

  Future<void> _completeCooking() async {
    final match = _match;
    if (_saving || match.matchedIngredientCount == 0) return;

    final hasUnavailableIngredients =
        match.missingIngredients.isNotEmpty ||
        match.expiredIngredients.isNotEmpty;
    final message = hasUnavailableIngredients
        ? '냉장고에 있는 재료만 다 먹음 처리합니다. 없는 재료와 유통기한이 지난 재료는 변경하지 않아요.'
        : '이 레시피에 사용한 재료를 냉장고에서 다 먹음 처리할까요?';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('요리를 완료할까요?'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('완료'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _saving = true);
    final updated = consumeRecipeIngredients(_all, match);
    try {
      // 🔵 [Provider ③/③] 모델의 upsertAll로 저장 (try/catch는 지금처럼 유지)
      //    await 전에 모델을 변수에 담고 listen: false 쓰기
      await widget.store.save(updated);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('저장에 실패했어요. 다시 시도해 주세요.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.recipe.name)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: AppSpacing.page,
                    children: _buildContent(context, _match),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Padding(
                    padding: AppSpacing.page,
                    child: PrimaryButton(
                      label: _saving ? '저장 중...' : '요리 완료',
                      onPressed:
                          _saving || _match.matchedIngredientCount == 0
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
    final today = widget.today();
    final unavailableCount =
        match.missingIngredients.length + match.expiredIngredients.length;

    return [
      _RecipeSummary(match: match),
      SectionTitle('냉장고에 있는 재료 (${match.availableIngredients.length})'),
      if (match.availableIngredients.isEmpty)
        Text(
          '현재 냉장고에서 사용할 수 있는 재료가 없어요.',
          style: Theme.of(context).textTheme.bodyMedium,
        )
      else
        for (final item in match.availableIngredients)
          ItemCard(
            title: item.name,
            subtitle: '${item.category.label} · ${item.quantity}개',
            trailing: StatusBadge(
              label: item.dDayLabel(today),
              tone: _toneFor(item.freshness(today)),
            ),
          ),
      SectionTitle('없는 재료 ($unavailableCount)'),
      if (unavailableCount == 0)
        Text(
          '필요한 재료를 모두 냉장고에서 찾았어요.',
          style: Theme.of(context).textTheme.bodyMedium,
        )
      else ...[
        for (final name in match.missingIngredients)
          ItemCard(
            title: name,
            subtitle: '냉장고에 등록된 재료가 없어요',
            trailing: const StatusBadge(label: '없음', tone: BadgeTone.off),
          ),
        for (final name in match.expiredIngredients)
          ItemCard(
            title: name,
            subtitle: '유통기한이 지난 재료는 사용하지 않아요',
            trailing: const StatusBadge(label: '만료', tone: BadgeTone.off),
          ),
      ],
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
              '${match.matchedIngredientCount}/${match.totalIngredientCount}개 재료를 보유하고 있어요.',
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

BadgeTone _toneFor(Freshness freshness) => switch (freshness) {
  Freshness.soon => BadgeTone.warn,
  Freshness.expired => BadgeTone.off,
  Freshness.fresh => BadgeTone.good,
};
