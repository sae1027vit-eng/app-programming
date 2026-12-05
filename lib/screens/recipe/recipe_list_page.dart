import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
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
  List<Ingredient> _all = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await widget.store.load();
    if (!mounted) return;
    setState(() {
      _all = items;
      _loading = false;
    });
  }

  List<RecipeMatch> get _recommendations => recommendRecipes(
    recipes: widget.recipes,
    ingredients: _all,
    today: widget.today(),
  );

  Future<void> _openDetail(RecipeMatch match) async {
    final completed = await Navigator.push<bool>(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => RecipeDetailPage(
          recipe: match.recipe,
          store: widget.store,
          today: widget.today,
        ),
      ),
    );
    if (completed != true || !mounted) return;

    await _load();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('요리 완료! 사용한 만큼 재료 수량을 차감했어요.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommendations = _recommendations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('레시피 추천'),
        actions: [
          IconButton(
            tooltip: '재료 다시 불러오기',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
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
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _buildList(recommendations),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<RecipeMatch> recommendations) {
    if (recommendations.isEmpty) {
      final today = widget.today();
      final hasUsableIngredient = _all.any(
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
