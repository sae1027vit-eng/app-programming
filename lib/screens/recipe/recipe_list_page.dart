import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/providers/recipe_cooking_provider.dart';
import 'package:namgimeopsi/screens/recipe/recipe_data.dart';
import 'package:namgimeopsi/screens/recipe/recipe_detail_page.dart';
import 'package:namgimeopsi/services/ingredient_store.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';

/// ⑤ 레시피 추천 목록 화면 (담당: B)
class RecipeListPage extends StatefulWidget {
  const RecipeListPage({
    super.key,
    this.store = const IngredientStore(),
    this.today = DateTime.now,
    this.recipes = recipeCatalog,
  });

  final IngredientStore store;
  final DateTime Function() today;
  final List<Recipe> recipes;

  @override
  State<RecipeListPage> createState() => _RecipeListPageState();
}

class _RecipeListPageState extends State<RecipeListPage> {
  List<RecipeMatch> _recommendations(List<Ingredient> ingredients) =>
      recommendRecipes(
        recipes: widget.recipes,
        ingredients: ingredients,
        today: widget.today(),
      );

  Future<void> _openDetail(RecipeMatch match) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => RecipeCookingProvider(store: widget.store),
          child: RecipeDetailPage(
            recipe: match.recipe,
            store: widget.store,
            today: widget.today,
          ),
        ),
      ),
    );
    if (completed != true || !mounted) return;

    // 요리 완료 후 저장된 재료를 다시 읽어 공유 모델을 갱신한다.
    await Provider.of<FridgeModel>(context, listen: false).load();
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('요리 완료! 사용한 만큼 재료 수량을 차감했어요.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 냉장고 화면에서 FridgeModel이 바뀌면 추천 목록도 다시 계산된다.
    final fridge = Provider.of<FridgeModel>(context);
    final recommendations = _recommendations(fridge.items);

    return Scaffold(
      appBar: AppBar(title: const Text('레시피 추천')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: AppSpacing.page,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '냉장고 재료로 만들 수 있는 요리',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '보유 재료와 매칭률이 높은 순서로 추천해요.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          Expanded(
            child: fridge.loading
                ? const Center(child: CircularProgressIndicator())
                : fridge.loadFailed
                ? const EmptyState(
                    message: '재료를 불러오지 못했어요.\n냉장고 탭을 다시 눌러 주세요.',
                    icon: Icons.error_outline,
                  )
                : _buildList(fridge.items, recommendations),
          ),
        ],
      ),
    );
  }

  Widget _buildList(
    List<Ingredient> ingredients,
    List<RecipeMatch> recommendations,
  ) {
    if (recommendations.isEmpty) {
      final today = widget.today();
      final hasUsableIngredient = ingredients.any(
        (item) =>
            item.status == IngredientStatus.inFridge &&
            item.freshness(today) != Freshness.expired,
      );
      return EmptyState(
        message: hasUsableIngredient
            ? '현재 재료 조합으로 추천할 레시피가 없어요.'
            : '냉장고에 재료를 등록하면 만들 수 있는 레시피를 추천해 드려요.',
        icon: Icons.menu_book_outlined,
      );
    }

    return ListView.builder(
      padding: AppSpacing.page,
      itemCount: recommendations.length,
      itemBuilder: (context, index) {
        final match = recommendations[index];
        final soonNames = match.soonIngredientNames;
        final subtitle = soonNames.isEmpty
            ? '매칭 ${match.matchPercent}% · '
                  '${match.matchedIngredientCount}/${match.totalIngredientCount}종 보유'
            : '매칭 ${match.matchPercent}% · '
                  '${match.matchedIngredientCount}/${match.totalIngredientCount}종 보유 · '
                  '임박: ${soonNames.join(', ')}';

        return ItemCard(
          title: match.recipe.name,
          subtitle: subtitle,
          leading: const Icon(Icons.restaurant_menu),
          trailing: StatusBadge(
            label: match.usesSoonIngredient
                ? '임박 활용'
                : '매칭 ${match.matchPercent}%',
            tone: match.usesSoonIngredient
                ? BadgeTone.warn
                : match.matchPercent == 100
                ? BadgeTone.good
                : BadgeTone.warn,
          ),
          onTap: () => _openDetail(match),
        );
      },
    );
  }
}