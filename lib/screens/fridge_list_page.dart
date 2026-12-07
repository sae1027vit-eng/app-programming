import 'package:flutter/material.dart';
import 'package:namgimeopsi/models/ingredient.dart';
import 'package:namgimeopsi/providers/fridge_model.dart';
import 'package:namgimeopsi/screens/ingredient_form_page.dart';
import 'package:namgimeopsi/theme/app_theme.dart';
import 'package:namgimeopsi/widgets/common_widgets.dart';
import 'package:provider/provider.dart';

/// ③ 냉장고 목록 화면 (담당: A)
/// 유통기한이 가까운 순으로 재료를 보여 주고, 임박·만료 재료를 색으로 강조한다.
class FridgeListPage extends StatefulWidget {
  const FridgeListPage({super.key, this.today = DateTime.now});

  /// 오늘 날짜를 돌려주는 함수. 테스트에서 날짜를 고정할 때 바꿔 넣는다.
  final DateTime Function() today;

  @override
  State<FridgeListPage> createState() => _FridgeListPageState();
}

class _FridgeListPageState extends State<FridgeListPage> {
  IngredientCategory? _filter; // null이면 전체

  /// 냉장고에 있는 재료 중 선택한 카테고리만 유통기한 순으로.
  List<Ingredient> _visible(List<Ingredient> all) => sortByExpiry(
    all
        .where((e) => e.status == IngredientStatus.inFridge)
        .where((e) => _filter == null || e.category == _filter)
        .toList(),
  );

  /// 등록(initial == null) 또는 수정 화면을 열고, 돌려받은 결과를 목록에 반영한다.
  Future<void> _openForm({Ingredient? initial}) async {
    final result = await Navigator.push<Ingredient>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            IngredientFormPage(initial: initial, today: widget.today),
      ),
    );
    if (result == null || !mounted) return;

    final fridge = Provider.of<FridgeModel>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final isNew = !fridge.items.any((e) => e.id == result.id);
    try {
      await fridge.upsert(result);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장에 실패했어요. 다시 시도해 주세요.')),
      );
      return;
    }
    messenger.showSnackBar(
      SnackBar(content: Text(_messageFor(result, isNew: isNew))),
    );
  }

  String _messageFor(Ingredient item, {required bool isNew}) {
    return switch (item.status) {
      IngredientStatus.eaten => '${item.name}을(를) 다 먹었어요',
      IngredientStatus.discarded => '${item.name}을(를) 버렸어요',
      IngredientStatus.inFridge =>
        isNew ? '${item.name}을(를) 등록했어요' : '${item.name} 정보를 수정했어요',
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('내 냉장고')),
      body: Column(
        children: [
          _CategoryFilter(
            selected: _filter,
            onSelected: (c) => setState(() => _filter = c),
          ),
          Expanded(child: _buildList()),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        tooltip: '재료 등록',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildList() {
    // 재료가 바뀌면(notifyListeners) 이 화면이 다시 그려진다.
    final fridge = Provider.of<FridgeModel>(context);
    if (fridge.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (fridge.loadFailed) {
      return const EmptyState(
        message: '재료를 불러오지 못했어요.\n냉장고 탭을 다시 눌러 주세요.',
        icon: Icons.error_outline,
      );
    }
    final items = _visible(fridge.items);
    if (items.isEmpty) {
      return const EmptyState(
        message: '냉장고가 비어 있어요.\n+ 버튼으로 재료를 등록해 보세요.',
        icon: Icons.kitchen_outlined,
      );
    }
    final today = widget.today();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.xs,
        AppSpacing.m,
        88, // + 버튼에 마지막 카드가 가려지지 않게
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return ItemCard(
          title: item.name,
          subtitle: '${item.category.label} · ${item.quantity}개',
          trailing: item.hasExpiry
              ? StatusBadge(
                  label: item.dDayLabel(today),
                  tone: _toneFor(item.freshness(today)),
                )
              : null,
          onTap: () => _openForm(initial: item),
        );
      },
    );
  }
}

/// 전체 / 채소 / 육류 / 유제품 / 소스 / 기타 필터 칩
class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({required this.selected, required this.onSelected});

  final IngredientCategory? selected;
  final ValueChanged<IngredientCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.s,
        AppSpacing.m,
        AppSpacing.xs,
      ),
      child: Wrap(
        spacing: AppSpacing.s,
        children: [
          ChoiceChip(
            label: const Text('전체'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final c in IngredientCategory.values)
            ChoiceChip(
              label: Text(c.label),
              selected: selected == c,
              onSelected: (_) => onSelected(c),
            ),
        ],
      ),
    );
  }
}

/// D-day 배지 색: 임박은 주황, 만료는 회색, 여유는 초록.
BadgeTone _toneFor(Freshness freshness) => switch (freshness) {
  Freshness.soon => BadgeTone.warn,
  Freshness.expired => BadgeTone.off,
  Freshness.fresh => BadgeTone.good,
};
